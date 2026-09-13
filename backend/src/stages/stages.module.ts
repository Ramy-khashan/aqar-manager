import { Module } from '@nestjs/common';
import { StagesService } from './stages.service.js';
import { StagesController } from './stages.controller.js';
import { NotificationsModule } from '../notifications/notifications.module.js';

@Module({
  imports: [NotificationsModule],
  providers: [StagesService],
  controllers: [StagesController],
  exports: [StagesService],
})
export class StagesModule {}
