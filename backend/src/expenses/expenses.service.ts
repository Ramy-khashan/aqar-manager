import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { ActivityLogService } from '../activity-log/activity-log.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import { toNumber } from '../common/utils/serialize.js';

@Injectable()
export class ExpensesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly activityLog: ActivityLogService,
    private readonly notifications: NotificationsService,
  ) {}

  async list(
    userId: string,
    propertyId: string,
    query: { stageId?: string; from?: string; to?: string },
  ) {
    await this.permissions.assert(userId, 'canView', {
      propertyId,
      stageId: query.stageId,
    });
    const where: Prisma.ExpenseWhereInput = {
      propertyId,
      ...(query.stageId ? { stageId: query.stageId } : {}),
      ...(query.from || query.to
        ? {
            date: {
              ...(query.from ? { gte: new Date(query.from) } : {}),
              ...(query.to ? { lte: new Date(query.to) } : {}),
            },
          }
        : {}),
    };
    const items = await this.prisma.expense.findMany({
      where,
      include: {
        addedBy: { select: { id: true, fullName: true } },
        stage: { select: { id: true, name: true } },
      },
      orderBy: { date: 'desc' },
    });
    return items.map((e) => ({ ...e, amount: toNumber(e.amount) }));
  }

  async create(
    userId: string,
    stageId: string,
    dto: {
      title: string;
      amount: number;
      currency?: string;
      date: string;
      receiptImageUrl?: string;
      notes?: string;
      clientId?: string;
    },
  ) {
    if (dto.amount <= 0) {
      throw new BadRequestException({
        code: ErrorCodes.INVALID_AMOUNT,
        message: 'Amount must be greater than zero',
      });
    }
    const stage = await this.prisma.stage.findUnique({ where: { id: stageId } });
    if (!stage) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Stage not found',
      });
    }
    await this.permissions.assert(userId, 'canAddExpense', {
      propertyId: stage.propertyId,
      stageId,
    });

    if (dto.clientId) {
      const existing = await this.prisma.expense.findUnique({
        where: { clientId: dto.clientId },
      });
      if (existing) return { ...existing, amount: toNumber(existing.amount) };
    }

    const expense = await this.prisma.expense.create({
      data: {
        propertyId: stage.propertyId,
        stageId,
        title: dto.title,
        amount: dto.amount,
        currency: dto.currency ?? 'EGP',
        date: new Date(dto.date),
        receiptImageUrl: dto.receiptImageUrl,
        notes: dto.notes,
        addedByUserId: userId,
        clientId: dto.clientId,
      },
    });

    await this.activityLog.log({
      propertyId: stage.propertyId,
      userId,
      action: 'added_expense',
      metadata: {
        expenseId: expense.id,
        amount: dto.amount,
        title: dto.title,
        stageId,
      },
    });

    await this.notifications.notifyPropertyWatchers(stage.propertyId, {
      title: 'New expense',
      body: `${dto.title} — ${dto.amount} ${dto.currency ?? 'EGP'}`,
      type: 'status_update',
      relatedEntityId: expense.id,
      excludeUserId: userId,
    });

    return { ...expense, amount: toNumber(expense.amount) };
  }
}
