import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { ScheduleModule } from '@nestjs/schedule';
import { PrismaModule } from './prisma/prisma.module.js';
import { MailModule } from './mail/mail.module.js';
import { AuthModule } from './auth/auth.module.js';
import { UsersModule } from './users/users.module.js';
import { OrganizationsModule } from './organizations/organizations.module.js';
import { PermissionsModule } from './permissions/permissions.module.js';
import { ActivityLogModule } from './activity-log/activity-log.module.js';
import { NotificationsModule } from './notifications/notifications.module.js';
import { PropertiesModule } from './properties/properties.module.js';
import { StagesModule } from './stages/stages.module.js';
import { TasksModule } from './tasks/tasks.module.js';
import { ExpensesModule } from './expenses/expenses.module.js';
import { InvitationsModule } from './invitations/invitations.module.js';
import { StatisticsModule } from './statistics/statistics.module.js';
import { UploadsModule } from './uploads/uploads.module.js';
import { JwtAuthGuard } from './common/guards/jwt-auth.guard.js';
import { PermissionGuard } from './common/guards/permission.guard.js';
import { AppController } from './app.controller.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    ScheduleModule.forRoot(),
    PrismaModule,
    MailModule,
    AuthModule,
    UsersModule,
    OrganizationsModule,
    PermissionsModule,
    ActivityLogModule,
    NotificationsModule,
    PropertiesModule,
    StagesModule,
    TasksModule,
    ExpensesModule,
    InvitationsModule,
    StatisticsModule,
    UploadsModule,
  ],
  controllers: [AppController],
  providers: [
    { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_GUARD, useClass: PermissionGuard },
  ],
})
export class AppModule {}
