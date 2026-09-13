import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { ActivityLogService } from '../activity-log/activity-log.service.js';
import { OrganizationsService } from '../organizations/organizations.service.js';
import { DEFAULT_TEMPLATES } from '../organizations/organizations.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import { paginationMeta } from '../common/dto/pagination.dto.js';

@Injectable()
export class PropertiesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly activityLog: ActivityLogService,
    private readonly organizations: OrganizationsService,
  ) {}

  async list(
    userId: string,
    query: {
      status?: string;
      type?: string;
      search?: string;
      page?: number;
      limit?: number;
    },
  ) {
    const org = await this.organizations.getMine(userId);
    const access = await this.permissions.getAccessiblePropertyIds(
      userId,
      org.id,
    );
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;

    const where: Prisma.PropertyWhereInput = {
      organizationId: org.id,
      isArchived: false,
      ...(query.status ? { status: query.status } : {}),
      ...(query.type ? { type: query.type } : {}),
      ...(query.search
        ? {
            OR: [
              { name: { contains: query.search, mode: 'insensitive' } },
              { address: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
      ...(access === 'all' ? {} : { id: { in: access } }),
    };

    const [items, total] = await this.prisma.$transaction([
      this.prisma.property.findMany({
        where,
        include: {
          stages: { orderBy: { order: 'asc' } },
          _count: { select: { expenses: true, stages: true } },
        },
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.property.count({ where }),
    ]);

    return { items: items.map((p) => this.withProgress(p)), ...paginationMeta(page, limit, total) };
  }

  async get(userId: string, id: string) {
    const property = await this.prisma.property.findUnique({
      where: { id },
      include: {
        stages: { orderBy: { order: 'asc' } },
        expenses: true,
      },
    });
    if (!property) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Property not found',
      });
    }
    await this.permissions.assert(userId, 'canView', { propertyId: id });
    const stageAccess = await this.permissions.getAccessibleStageIds(
      userId,
      id,
    );
    const stages =
      stageAccess === 'all'
        ? property.stages
        : property.stages.filter((s) => stageAccess.includes(s.id));
    return this.withProgress({ ...property, stages });
  }

  async create(
    userId: string,
    dto: {
      name: string;
      type: string;
      address?: string;
      areaSqm?: number;
      images?: string[];
      templateKey?: string;
    },
  ) {
    const org = await this.organizations.getMine(userId);
    if (org.ownerId !== userId) {
      throw new BadRequestException({
        code: ErrorCodes.PERMISSION_DENIED,
        message: 'Only the owner can create properties',
      });
    }

    const property = await this.prisma.property.create({
      data: {
        organizationId: org.id,
        name: dto.name,
        type: dto.type,
        address: dto.address,
        areaSqm: dto.areaSqm,
        images: dto.images ?? [],
        coverImageUrl: dto.images?.[0],
      },
    });

    const template =
      dto.templateKey &&
      (DEFAULT_TEMPLATES[dto.templateKey] ??
        (await this.prisma.stageTemplate.findUnique({
          where: {
            organizationId_key: { organizationId: org.id, key: dto.templateKey },
          },
        })));

    if (template) {
      const stages = (
        'stages' in template ? template.stages : []
      ) as { nameKey: string; order: number }[];
      if (Array.isArray(stages) && stages.length) {
        await this.prisma.stage.createMany({
          data: stages.map((s) => ({
            propertyId: property.id,
            name: s.nameKey,
            order: s.order,
          })),
        });
      }
    }

    await this.activityLog.log({
      propertyId: property.id,
      userId,
      action: 'created_property',
      metadata: { name: property.name, type: property.type },
    });

    return this.get(userId, property.id);
  }

  async update(
    userId: string,
    id: string,
    dto: {
      name?: string;
      type?: string;
      address?: string;
      areaSqm?: number;
      images?: string[];
      status?: string;
    },
  ) {
    await this.permissions.assert(userId, 'canEdit', { propertyId: id });
    const updated = await this.prisma.property.update({
      where: { id },
      data: {
        ...dto,
        coverImageUrl: dto.images?.[0],
      },
    });
    await this.activityLog.log({
      propertyId: id,
      userId,
      action: 'updated_property',
      metadata: dto,
    });
    return updated;
  }

  async archive(userId: string, id: string) {
    const property = await this.permissions.requireProperty(id);
    const org = await this.organizations.getMine(userId);
    if (org.ownerId !== userId || property.organizationId !== org.id) {
      throw new BadRequestException({
        code: ErrorCodes.PERMISSION_DENIED,
        message: 'Only the owner can archive a property',
      });
    }
    await this.activityLog.log({
      propertyId: id,
      userId,
      action: 'archived_property',
    });
    return this.prisma.property.update({
      where: { id },
      data: { isArchived: true, status: 'archived' },
    });
  }

  private withProgress<
    T extends {
      stages: { status: string; budgetMin: unknown; budgetMax: unknown }[];
      expenses?: { amount: unknown }[];
    },
  >(property: T) {
    const stages = property.stages ?? [];
    const done = stages.filter((s) => s.status === 'completed').length;
    const completionPercentage = stages.length
      ? Math.round((done / stages.length) * 100)
      : 0;
    const budgetMin = stages.reduce(
      (sum, s) => sum + Number(s.budgetMin ?? 0),
      0,
    );
    const budgetMax = stages.reduce(
      (sum, s) => sum + Number(s.budgetMax ?? 0),
      0,
    );
    const actual = (property.expenses ?? []).reduce(
      (sum, e) => sum + Number(e.amount ?? 0),
      0,
    );
    return {
      ...property,
      completionPercentage,
      budgetMin,
      budgetMax,
      actualExpense: actual,
    };
  }
}
