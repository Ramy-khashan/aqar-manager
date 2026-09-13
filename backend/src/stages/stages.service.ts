import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { ActivityLogService } from '../activity-log/activity-log.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import { decimalToNumber } from '../common/utils/serialize.js';
import { NotificationsService } from '../notifications/notifications.service.js';

function budgetStatus(actual: number, min?: number | null, max?: number | null) {
  if (min == null && max == null) return 'unknown';
  if (min != null && actual <= min) return 'green';
  if (max != null && actual > max) return 'red';
  return 'yellow';
}

@Injectable()
export class StagesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly activityLog: ActivityLogService,
    private readonly notifications: NotificationsService,
  ) {}

  async list(userId: string, propertyId: string) {
    await this.permissions.assert(userId, 'canView', { propertyId });
    const access = await this.permissions.getAccessibleStageIds(
      userId,
      propertyId,
    );
    const stages = await this.prisma.stage.findMany({
      where: {
        propertyId,
        ...(access === 'all' ? {} : { id: { in: access } }),
      },
      include: { tasks: true, expenses: true },
      orderBy: { order: 'asc' },
    });
    return stages.map((s) => this.serialize(s));
  }

  async create(
    userId: string,
    propertyId: string,
    dto: {
      name: string;
      order?: number;
      startDate?: string;
      deadline?: string;
      budgetMin?: number;
      budgetMax?: number;
      assignedToUserId?: string;
    },
  ) {
    await this.permissions.assert(userId, 'canEdit', { propertyId });
    this.assertDates(dto.startDate, dto.deadline);
    const count = await this.prisma.stage.count({ where: { propertyId } });
    const stage = await this.prisma.stage.create({
      data: {
        propertyId,
        name: dto.name,
        order: dto.order ?? count + 1,
        startDate: dto.startDate ? new Date(dto.startDate) : undefined,
        deadline: dto.deadline ? new Date(dto.deadline) : undefined,
        budgetMin: dto.budgetMin,
        budgetMax: dto.budgetMax,
        assignedToUserId: dto.assignedToUserId,
      },
    });
    await this.activityLog.log({
      propertyId,
      userId,
      action: 'created_stage',
      metadata: { stageId: stage.id, name: stage.name },
    });
    if (dto.assignedToUserId) {
      await this.notifications.notify({
        userId: dto.assignedToUserId,
        title: 'Stage assigned',
        body: stage.name,
        type: 'task_assigned',
        relatedEntityId: stage.id,
      });
    }
    return this.serialize(stage);
  }

  async update(
    userId: string,
    id: string,
    dto: {
      name?: string;
      order?: number;
      startDate?: string;
      deadline?: string;
      budgetMin?: number;
      budgetMax?: number;
      assignedToUserId?: string;
    },
  ) {
    const stage = await this.requireStage(id);
    await this.permissions.assert(userId, 'canEdit', {
      propertyId: stage.propertyId,
      stageId: id,
    });
    this.assertDates(
      dto.startDate ?? stage.startDate?.toISOString(),
      dto.deadline ?? stage.deadline?.toISOString(),
    );
    const updated = await this.prisma.stage.update({
      where: { id },
      data: {
        ...dto,
        startDate: dto.startDate ? new Date(dto.startDate) : undefined,
        deadline: dto.deadline ? new Date(dto.deadline) : undefined,
      },
    });
    await this.activityLog.log({
      propertyId: stage.propertyId,
      userId,
      action: 'updated_stage',
      metadata: { stageId: id, changes: dto },
    });
    return this.serialize(updated);
  }

  async updateStatus(userId: string, id: string, status: string) {
    const stage = await this.requireStage(id);
    await this.permissions.assert(userId, 'canEdit', {
      propertyId: stage.propertyId,
      stageId: id,
    });
    const updated = await this.prisma.stage.update({
      where: { id },
      data: { status },
    });
    await this.activityLog.log({
      propertyId: stage.propertyId,
      userId,
      action: 'changed_stage_status',
      metadata: { stageId: id, from: stage.status, to: status },
    });
    await this.notifications.notifyPropertyWatchers(stage.propertyId, {
      title: 'Stage status updated',
      body: `${stage.name} → ${status}`,
      type: 'status_update',
      relatedEntityId: id,
      excludeUserId: userId,
    });
    return this.serialize(updated);
  }

  async remove(userId: string, id: string) {
    const stage = await this.requireStage(id);
    await this.permissions.assert(userId, 'canEdit', {
      propertyId: stage.propertyId,
      stageId: id,
    });
    await this.prisma.stage.delete({ where: { id } });
    await this.activityLog.log({
      propertyId: stage.propertyId,
      userId,
      action: 'deleted_stage',
      metadata: { stageId: id, name: stage.name },
    });
    return { deleted: true };
  }

  serialize(
    stage: {
      budgetMin?: unknown;
      budgetMax?: unknown;
      expenses?: { amount: unknown }[];
      tasks?: { status: string }[];
      [key: string]: unknown;
    } & { id: string },
  ) {
    const actual = (stage.expenses ?? []).reduce(
      (sum, e) => sum + Number(e.amount ?? 0),
      0,
    );
    const min = decimalToNumber(stage.budgetMin as never);
    const max = decimalToNumber(stage.budgetMax as never);
    const tasks = stage.tasks ?? [];
    const done = tasks.filter((t) => t.status === 'done').length;
    return {
      ...stage,
      budgetMin: min,
      budgetMax: max,
      actualExpense: actual,
      budgetStatus: budgetStatus(actual, min, max),
      completionPercentage: tasks.length
        ? Math.round((done / tasks.length) * 100)
        : stage.status === 'completed'
          ? 100
          : 0,
    };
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

  private assertDates(start?: string | null, deadline?: string | null) {
    if (start && deadline && new Date(deadline) < new Date(start)) {
      throw new BadRequestException({
        code: ErrorCodes.INVALID_DATE_RANGE,
        message: 'Deadline cannot be before start date',
      });
    }
  }
}
