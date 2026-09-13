import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ActivityLogService } from './activity-log.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';
import { PaginationQueryDto } from '../common/dto/pagination.dto.js';

@ApiTags('activity-log')
@ApiBearerAuth()
@Controller('properties/:propertyId/activity-log')
export class ActivityLogController {
  constructor(
    private readonly activityLog: ActivityLogService,
    private readonly permissions: PermissionsService,
  ) {}

  @Get()
  async list(
    @CurrentUser() user: AuthUser,
    @Param('propertyId') propertyId: string,
    @Query() query: PaginationQueryDto,
  ) {
    await this.permissions.assert(user.id, 'canView', { propertyId });
    return this.activityLog.list(propertyId, query.page, query.limit);
  }
}
