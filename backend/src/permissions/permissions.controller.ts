import { Body, Controller, Param, Put } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import {
  IsBoolean,
  IsOptional,
} from 'class-validator';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from './permissions.service.js';
import { ActivityLogService } from '../activity-log/activity-log.service.js';

class UpdatePermissionDto {
  @IsOptional()
  @IsBoolean()
  canView?: boolean;

  @IsOptional()
  @IsBoolean()
  canEdit?: boolean;

  @IsOptional()
  @IsBoolean()
  canAddExpense?: boolean;

  @IsOptional()
  @IsBoolean()
  canMarkTaskDone?: boolean;

  @IsOptional()
  @IsBoolean()
  canInviteOthers?: boolean;

  @IsOptional()
  @IsBoolean()
  canViewStatistics?: boolean;
}

@ApiTags('permissions')
@ApiBearerAuth()
@Controller('permissions')
export class PermissionsController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly activityLog: ActivityLogService,
  ) {}

  @Put(':id')
  async update(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdatePermissionDto,
  ) {
    const existing = await this.prisma.permission.findUnique({ where: { id } });
    if (!existing) return null;

    const orgId = await this.permissions.resolveOrganizationId({
      propertyId: existing.propertyId ?? undefined,
      stageId: existing.stageId ?? undefined,
    });
    if (!orgId || !(await this.permissions.isOrgOwner(user.id, orgId))) {
      await this.permissions.assert(user.id, 'canInviteOthers', {
        organizationId: orgId ?? undefined,
        propertyId: existing.propertyId ?? undefined,
      });
    }

    const updated = await this.prisma.permission.update({
      where: { id },
      data: dto,
    });

    if (existing.propertyId) {
      await this.activityLog.log({
        propertyId: existing.propertyId,
        userId: user.id,
        action: 'updated_permissions',
        metadata: {
          permissionId: id,
          changes: JSON.parse(JSON.stringify(dto)),
        },
      });
    }

    return updated;
  }
}
