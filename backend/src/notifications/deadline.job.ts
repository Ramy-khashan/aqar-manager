import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { PrismaService } from '../prisma/prisma.service.js';
import { NotificationsService } from './notifications.service.js';

@Injectable()
export class DeadlineJob {
  private readonly logger = new Logger(DeadlineJob.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
  ) {}

  @Cron('0 8 * * *')
  async checkDeadlines() {
    const now = new Date();
    const inThreeDays = new Date(now.getTime() + 3 * 24 * 60 * 60 * 1000);
    const inOneDay = new Date(now.getTime() + 24 * 60 * 60 * 1000);

    const stages = await this.prisma.stage.findMany({
      where: {
        deadline: { not: null },
        status: { not: 'completed' },
        property: { isArchived: false },
      },
      include: { property: true },
    });

    for (const stage of stages) {
      const deadline = stage.deadline as Date;
      const watchers = [
        stage.assignedToUserId,
        stage.property.organizationId,
      ].filter(Boolean);

      if (deadline < now) {
        await this.notifications.notifyPropertyWatchers(stage.propertyId, {
          title: 'Overdue stage',
          body: `${stage.name} is overdue`,
          type: 'overdue',
          relatedEntityId: stage.id,
        });
      } else if (deadline <= inOneDay || deadline <= inThreeDays) {
        await this.notifications.notifyPropertyWatchers(stage.propertyId, {
          title: 'Upcoming deadline',
          body: `${stage.name} deadline is approaching`,
          type: 'deadline_reminder',
          relatedEntityId: stage.id,
        });
      }
      void watchers;
    }

    const tasks = await this.prisma.task.findMany({
      where: {
        deadline: { not: null },
        status: { not: 'done' },
      },
    });
    for (const task of tasks) {
      const deadline = task.deadline as Date;
      const userId = task.assignedToUserId;
      if (!userId) continue;
      if (deadline < now) {
        await this.notifications.notify({
          userId,
          title: 'Overdue task',
          body: task.title,
          type: 'overdue',
          relatedEntityId: task.id,
        });
      } else if (deadline <= inOneDay || deadline <= inThreeDays) {
        await this.notifications.notify({
          userId,
          title: 'Upcoming task deadline',
          body: task.title,
          type: 'deadline_reminder',
          relatedEntityId: task.id,
        });
      }
    }

    this.logger.log('Deadline check completed');
  }
}
