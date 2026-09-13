import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Put,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import {
  IsDateString,
  IsNumber,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { StagesService } from './stages.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';

class CreateStageDto {
  @IsString()
  name!: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  order?: number;

  @IsOptional()
  @IsDateString()
  startDate?: string;

  @IsOptional()
  @IsDateString()
  deadline?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(0)
  budgetMin?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(0)
  budgetMax?: number;

  @IsOptional()
  @IsString()
  assignedToUserId?: string;
}

class StatusDto {
  @IsString()
  status!: string;
}

@ApiTags('stages')
@ApiBearerAuth()
@Controller()
export class StagesController {
  constructor(private readonly stages: StagesService) {}

  @Get('properties/:propertyId/stages')
  list(
    @CurrentUser() user: AuthUser,
    @Param('propertyId') propertyId: string,
  ) {
    return this.stages.list(user.id, propertyId);
  }

  @Post('properties/:propertyId/stages')
  create(
    @CurrentUser() user: AuthUser,
    @Param('propertyId') propertyId: string,
    @Body() dto: CreateStageDto,
  ) {
    return this.stages.create(user.id, propertyId, dto);
  }

  @Put('stages/:id')
  update(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: CreateStageDto,
  ) {
    return this.stages.update(user.id, id, dto);
  }

  @Patch('stages/:id/status')
  status(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: StatusDto,
  ) {
    return this.stages.updateStatus(user.id, id, dto.status);
  }

  @Delete('stages/:id')
  remove(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.stages.remove(user.id, id);
  }
}
