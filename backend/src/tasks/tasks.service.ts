import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { ActivityLogService } from '../activity-log/activity-log.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';

@Injectable()
export class TasksService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly activityLog: ActivityLogService,
    private readonly notifications: NotificationsService,
  ) {}

  async list(userId: string, stageId: string) {
    const stage = await this.requireStage(stageId);
    await this.permissions.assert(userId, 'canView', {
      propertyId: stage.propertyId,
      stageId,
    });
    return this.prisma.task.findMany({
      where: { stageId },
      orderBy: { createdAt: 'asc' },
    });
  }

  async create(
    userId: string,
    stageId: string,
    dto: {
      title: string;
      description?: string;
      deadline?: string;
      assignedToUserId?: string;
      clientId?: string;
    },
  ) {
    const stage = await this.requireStage(stageId);
    await this.permissions.assert(userId, 'canEdit', {
      propertyId: stage.propertyId,
      stageId,
    });

    if (dto.clientId) {
      const existing = await this.prisma.task.findUnique({
        where: { clientId: dto.clientId },
      });
      if (existing) return existing;
    }

    const task = await this.prisma.task.create({
      data: {
        stageId,
        title: dto.title,
        description: dto.description,
        deadline: dto.deadline ? new Date(dto.deadline) : undefined,
        assignedToUserId: dto.assignedToUserId,
        clientId: dto.clientId,
      },
    });
    await this.activityLog.log({
      propertyId: stage.propertyId,
      userId,
      action: 'created_task',
      metadata: { taskId: task.id, title: task.title },
    });
    if (dto.assignedToUserId) {
      await this.notifications.notify({
        userId: dto.assignedToUserId,
        title: 'Task assigned',
        body: task.title,
        type: 'task_assigned',
        relatedEntityId: task.id,
      });
    }
    return task;
  }

  async updateStatus(userId: string, id: string, status: string) {
    const task = await this.prisma.task.findUnique({
      where: { id },
      include: { stage: true },
    });
    if (!task) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Task not found',
      });
    }
    await this.permissions.assert(userId, 'canMarkTaskDone', {
      propertyId: task.stage.propertyId,
      stageId: task.stageId,
    });
    const updated = await this.prisma.task.update({
      where: { id },
      data: {
        status,
        completedAt: status === 'done' ? new Date() : null,
      },
    });
    await this.activityLog.log({
      propertyId: task.stage.propertyId,
      userId,
      action: 'completed_task',
      metadata: { taskId: id, status },
    });
    return updated;
  }

  private async requireStage(id: string) {
    const stage = await this.prisma.stage.findUnique({ where: { id } });
    if (!stage) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Stage not found',
      });
    }
    return stage;
  }
}
