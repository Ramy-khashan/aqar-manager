import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import { paginationMeta } from '../common/dto/pagination.dto.js';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async notify(input: {
    userId: string;
    title: string;
    body: string;
    type: string;
    relatedEntityId?: string;
  }) {
    return this.prisma.notification.create({ data: input });
  }

  async notifyMany(
    userIds: string[],
    payload: {
      title: string;
      body: string;
      type: string;
      relatedEntityId?: string;
    },
  ) {
    if (!userIds.length) return;
    await this.prisma.notification.createMany({
      data: [...new Set(userIds)].map((userId) => ({ userId, ...payload })),
    });
  }

  async notifyPropertyWatchers(
    propertyId: string,
    payload: {
      title: string;
      body: string;
      type: string;
      relatedEntityId?: string;
      excludeUserId?: string;
    },
  ) {
    const property = await this.prisma.property.findUnique({
      where: { id: propertyId },
      select: { organizationId: true, organization: { select: { ownerId: true } } },
    });
    if (!property) return;

    const permissionUsers = await this.prisma.permission.findMany({
      where: {
        OR: [{ propertyId }, { propertyId: null }],
        canView: true,
      },
      select: { userId: true },
    });

    const ids = [
      property.organization.ownerId,
      ...permissionUsers.map((p) => p.userId),
    ].filter((id) => id !== payload.excludeUserId);

    await this.notifyMany(ids, payload);
  }

  async list(userId: string, unreadOnly: boolean, page = 1, limit = 20) {
    const where = { userId, ...(unreadOnly ? { isRead: false } : {}) };
    const [items, total, unreadCount] = await this.prisma.$transaction([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.notification.count({ where }),
      this.prisma.notification.count({ where: { userId, isRead: false } }),
    ]);
    return { items, unreadCount, ...paginationMeta(page, limit, total) };
  }

  async markRead(userId: string, id: string) {
    return this.prisma.notification.updateMany({
      where: { id, userId },
      data: { isRead: true },
    });
  }

  async markAllRead(userId: string) {
    return this.prisma.notification.updateMany({
      where: { userId, isRead: false },
      data: { isRead: true },
    });
  }
}
