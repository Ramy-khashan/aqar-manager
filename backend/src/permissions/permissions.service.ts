import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  PermissionAction,
  PermissionContext,
  PermissionFlags,
} from './permission.types.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import { pickBestPermission } from './permission.matcher.js';

@Injectable()
export class PermissionsService {
  constructor(private readonly prisma: PrismaService) {}

  async isOrgOwner(userId: string, organizationId: string): Promise<boolean> {
    const org = await this.prisma.organization.findUnique({
      where: { id: organizationId },
      select: { ownerId: true },
    });
    return org?.ownerId === userId;
  }

  async resolveOrganizationId(ctx: PermissionContext): Promise<string | null> {
    if (ctx.organizationId) return ctx.organizationId;
    if (ctx.stageId) {
      const stage = await this.prisma.stage.findUnique({
        where: { id: ctx.stageId },
        select: { property: { select: { organizationId: true } } },
      });
      return stage?.property.organizationId ?? null;
    }
    if (ctx.propertyId) {
      const property = await this.prisma.property.findUnique({
        where: { id: ctx.propertyId },
        select: { organizationId: true },
      });
      return property?.organizationId ?? null;
    }
    return null;
  }

  async canPerform(
    userId: string,
    action: PermissionAction,
    ctx: PermissionContext,
  ): Promise<boolean> {
    const flags = await this.resolveFlags(userId, ctx);
    return flags[action];
  }

  async assert(
    userId: string,
    action: PermissionAction,
    ctx: PermissionContext,
  ): Promise<void> {
    const allowed = await this.canPerform(userId, action, ctx);
    if (!allowed) {
      throw new ForbiddenException({
        code: ErrorCodes.PERMISSION_DENIED,
        message: 'You do not have permission to perform this action.',
      });
    }
  }

  async resolveFlags(
    userId: string,
    ctx: PermissionContext,
  ): Promise<PermissionFlags> {
    const denied: PermissionFlags = {
      canView: false,
      canEdit: false,
      canAddExpense: false,
      canMarkTaskDone: false,
      canInviteOthers: false,
      canViewStatistics: false,
    };

    const organizationId =
      (await this.resolveOrganizationId(ctx)) ??
      (
        await this.prisma.organizationMember.findFirst({
          where: { userId, status: 'active' },
          select: { organizationId: true },
        })
      )?.organizationId;
    if (!organizationId) return denied;

    if (await this.isOrgOwner(userId, organizationId)) {
      return {
        canView: true,
        canEdit: true,
        canAddExpense: true,
        canMarkTaskDone: true,
        canInviteOthers: true,
        canViewStatistics: true,
      };
    }

    const permission = await this.findBestPermission(userId, ctx);
    if (!permission) return denied;

    return {
      canView: permission.canView,
      canEdit: permission.canEdit,
      canAddExpense: permission.canAddExpense,
      canMarkTaskDone: permission.canMarkTaskDone,
      canInviteOthers: permission.canInviteOthers,
      canViewStatistics: permission.canViewStatistics,
    };
  }

  /**
   * Specificity order:
   * 1. user + property + stage
   * 2. user + property + stage=null
   * 3. user + property=null + stage=null (org-wide)
   */
  async findBestPermission(userId: string, ctx: PermissionContext) {
    const rows = await this.prisma.permission.findMany({
      where: { userId },
    });
    return pickBestPermission(rows, ctx);
  }

  async getAccessiblePropertyIds(
    userId: string,
    organizationId: string,
  ): Promise<string[] | 'all'> {
    if (await this.isOrgOwner(userId, organizationId)) return 'all';

    const permissions = await this.prisma.permission.findMany({
      where: { userId, canView: true },
      select: { propertyId: true, stageId: true },
    });

    const orgWide = permissions.some((p) => p.propertyId == null);
    if (orgWide) return 'all';

    const ids = new Set<string>();
    for (const p of permissions) {
      if (p.propertyId) ids.add(p.propertyId);
    }

    const stageIds = permissions
      .filter((p) => p.stageId)
      .map((p) => p.stageId) as string[];
    if (stageIds.length) {
      const stages = await this.prisma.stage.findMany({
        where: { id: { in: stageIds } },
        select: { propertyId: true },
      });
      stages.forEach((s) => ids.add(s.propertyId));
    }

    return [...ids];
  }

  async getAccessibleStageIds(
    userId: string,
    propertyId: string,
  ): Promise<string[] | 'all'> {
    const orgId = await this.resolveOrganizationId({ propertyId });
    if (orgId && (await this.isOrgOwner(userId, orgId))) return 'all';

    const rows = await this.prisma.permission.findMany({
      where: { userId },
    });

    const propertyWide = rows.some(
      (p) =>
        p.canView &&
        (p.propertyId == null ||
          (p.propertyId === propertyId && p.stageId == null)),
    );
    if (propertyWide) return 'all';

    return rows
      .filter((p) => p.canView && p.propertyId === propertyId && p.stageId)
      .map((p) => p.stageId as string);
  }

  async requireProperty(propertyId: string) {
    const property = await this.prisma.property.findUnique({
      where: { id: propertyId },
    });
    if (!property) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Property not found',
      });
    }
    return property;
  }
}
