import {
  Body,
  Controller,
  Delete,
  Param,
  Post,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEmail,
  IsEnum,
  IsOptional,
  IsString,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { Role } from '@prisma/client';
import { InvitationsService } from './invitations.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';

class PermissionFlagsDto {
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

class CreateInvitationDto {
  @IsOptional()
  @IsEmail()
  invitedEmail?: string;

  @IsOptional()
  @IsString()
  invitedPhone?: string;

  @IsEnum(Role)
  role!: Role;

  @IsOptional()
  @IsString()
  specialty?: string;

  @IsOptional()
  @IsString()
  propertyId?: string;

  @IsOptional()
  @IsString()
  stageId?: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => PermissionFlagsDto)
  permissions?: PermissionFlagsDto;
}

@ApiTags('invitations')
@ApiBearerAuth()
@Controller()
export class InvitationsController {
  constructor(private readonly invitations: InvitationsService) {}

  @Post('organizations/:id/invitations')
  create(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: CreateInvitationDto,
  ) {
    return this.invitations.create(user, id, dto);
  }

  @Post('invitations/:token/accept')
  accept(@CurrentUser() user: AuthUser, @Param('token') token: string) {
    return this.invitations.accept(user, token);
  }

  @Delete('organizations/:orgId/members/:userId')
  removeMember(
    @CurrentUser() user: AuthUser,
    @Param('orgId') orgId: string,
    @Param('userId') userId: string,
  ) {
    return this.invitations.removeMember(user.id, orgId, userId);
  }
}
