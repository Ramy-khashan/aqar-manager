import { Global, Module } from '@nestjs/common';
import { NotificationsService } from './notifications.service.js';
import { NotificationsController } from './notifications.controller.js';
import { DeadlineJob } from './deadline.job.js';

@Global()
@Module({
  providers: [NotificationsService, DeadlineJob],
  controllers: [NotificationsController],
  exports: [NotificationsService],
})
export class NotificationsModule {}
