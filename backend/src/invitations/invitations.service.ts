import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Role } from '@prisma/client';
import { randomBytes } from 'crypto';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { MailService } from '../mail/mail.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import type { AuthUser } from '../auth/auth.types.js';

@Injectable()
export class InvitationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly mail: MailService,
    private readonly notifications: NotificationsService,
  ) {}

  async create(
    actor: AuthUser,
    organizationId: string,
    dto: {
      invitedEmail?: string;
      invitedPhone?: string;
      role: Role;
      specialty?: string;
      propertyId?: string;
      stageId?: string;
      permissions?: {
        canView?: boolean;
        canEdit?: boolean;
        canAddExpense?: boolean;
        canMarkTaskDone?: boolean;
        canInviteOthers?: boolean;
        canViewStatistics?: boolean;
      };
    },
  ) {
    await this.permissions.assert(actor.id, 'canInviteOthers', {
      organizationId,
      propertyId: dto.propertyId,
      stageId: dto.stageId,
    });
    if (dto.role === Role.OWNER) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'Cannot invite another owner',
      });
    }
    if (!dto.invitedEmail && !dto.invitedPhone) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'Email or phone is required',
      });
    }

    const duplicate = await this.prisma.invitation.findFirst({
      where: {
        organizationId,
        status: 'pending',
        propertyId: dto.propertyId ?? null,
        OR: [
          ...(dto.invitedEmail
            ? [{ invitedEmail: dto.invitedEmail.toLowerCase() }]
            : []),
          ...(dto.invitedPhone ? [{ invitedPhone: dto.invitedPhone }] : []),
        ],
      },
    });
    if (duplicate) {
      throw new BadRequestException({
        code: ErrorCodes.DUPLICATE_INVITATION,
        message: 'An invitation was already sent to this person',
      });
    }

    const flags = {
      canView: dto.permissions?.canView ?? true,
      canEdit: dto.permissions?.canEdit ?? dto.role === Role.SUPERVISOR,
      canAddExpense:
        dto.permissions?.canAddExpense ?? dto.role === Role.SPECIALIST,
      canMarkTaskDone: dto.permissions?.canMarkTaskDone ?? true,
      canInviteOthers:
        dto.permissions?.canInviteOthers ?? dto.role === Role.SUPERVISOR,
      canViewStatistics: dto.permissions?.canViewStatistics ?? false,
    };

    const invitation = await this.prisma.invitation.create({
      data: {
        organizationId,
        propertyId: dto.propertyId,
        stageId: dto.stageId,
        invitedEmail: dto.invitedEmail?.toLowerCase(),
        invitedPhone: dto.invitedPhone,
        role: dto.role,
        specialty: dto.specialty,
        token: randomBytes(24).toString('hex'),
        expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
        createdById: actor.id,
        ...flags,
      },
    });

    const target = dto.invitedEmail ?? dto.invitedPhone ?? '';
    if (dto.invitedEmail) {
      await this.mail.sendInvitation(dto.invitedEmail, invitation.token);
      const existingUser = await this.prisma.user.findUnique({
        where: { email: dto.invitedEmail.toLowerCase() },
      });
      if (existingUser) {
        await this.notifications.notify({
          userId: existingUser.id,
          title: 'New invitation',
          body: 'You have been invited to a property team',
          type: 'invitation',
          relatedEntityId: invitation.id,
        });
      }
    }
    void target;
    return invitation;
  }

  async accept(user: AuthUser, token: string) {
    const invitation = await this.prisma.invitation.findUnique({
      where: { token },
    });
    if (!invitation) {
      throw new NotFoundException({
        code: ErrorCodes.INVITATION_INVALID,
        message: 'Invitation not found',
      });
    }
    if (invitation.status !== 'pending') {
      throw new BadRequestException({
        code: ErrorCodes.INVITATION_INVALID,
        message: 'Invitation is no longer pending',
      });
    }
    if (invitation.expiresAt < new Date()) {
      await this.prisma.invitation.update({
        where: { id: invitation.id },
        data: { status: 'expired' },
      });
      throw new BadRequestException({
        code: ErrorCodes.INVITATION_EXPIRED,
        message: 'Invitation has expired. Ask the owner to send a new one.',
      });
    }

    const emailOk =
      !invitation.invitedEmail ||
      invitation.invitedEmail === user.email.toLowerCase();
    const phoneOk =
      !invitation.invitedPhone || invitation.invitedPhone === user.phone;
    if (!emailOk && !phoneOk) {
      throw new BadRequestException({
        code: ErrorCodes.INVITATION_INVALID,
        message: 'This invitation was sent to a different account',
      });
    }

    await this.prisma.$transaction(async (tx) => {
      await tx.organizationMember.upsert({
        where: {
          organizationId_userId: {
            organizationId: invitation.organizationId,
            userId: user.id,
          },
        },
        update: {
          role: invitation.role,
          specialty: invitation.specialty,
          status: 'active',
        },
        create: {
          organizationId: invitation.organizationId,
          userId: user.id,
          role: invitation.role,
          specialty: invitation.specialty,
          status: 'active',
        },
      });
      await tx.permission.create({
        data: {
          userId: user.id,
          propertyId: invitation.propertyId,
          stageId: invitation.stageId,
          canView: invitation.canView,
          canEdit: invitation.canEdit,
          canAddExpense: invitation.canAddExpense,
          canMarkTaskDone: invitation.canMarkTaskDone,
          canInviteOthers: invitation.canInviteOthers,
          canViewStatistics: invitation.canViewStatistics,
        },
      });
      await tx.invitation.update({
        where: { id: invitation.id },
        data: { status: 'accepted' },
      });
    });

    return { accepted: true, organizationId: invitation.organizationId };
  }

  async removeMember(actorId: string, orgId: string, userId: string) {
    const org = await this.prisma.organization.findUnique({
      where: { id: orgId },
    });
    if (!org || org.ownerId !== actorId) {
      await this.permissions.assert(actorId, 'canInviteOthers', {
        organizationId: orgId,
      });
    }
    if (org?.ownerId === userId) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'Cannot remove the owner',
      });
    }

    const openTasks = await this.prisma.task.count({
      where: {
        assignedToUserId: userId,
        status: { not: 'done' },
        stage: { property: { organizationId: orgId } },
      },
    });

    await this.prisma.$transaction([
      this.prisma.organizationMember.updateMany({
        where: { organizationId: orgId, userId },
        data: { status: 'removed' },
      }),
      this.prisma.permission.deleteMany({ where: { userId } }),
    ]);

    return { removed: true, openTasks };
  }
}
