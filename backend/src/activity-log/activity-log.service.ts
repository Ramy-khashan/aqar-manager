import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service.js';

@Injectable()
export class ActivityLogService {
  constructor(private readonly prisma: PrismaService) {}

  async log(input: {
    propertyId: string;
    userId: string;
    action: string;
    metadata?: Prisma.InputJsonValue;
  }) {
    return this.prisma.activityLog.create({ data: input });
  }

  async list(propertyId: string, page = 1, limit = 20) {
    const [items, total] = await this.prisma.$transaction([
      this.prisma.activityLog.findMany({
        where: { propertyId },
        include: {
          user: { select: { id: true, fullName: true, avatarUrl: true } },
        },
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.activityLog.count({ where: { propertyId } }),
    ]);
    return { items, page, limit, total };
  }
}
