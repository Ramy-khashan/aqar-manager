import { Body, Controller, Get, Param, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { IsDateString, IsOptional, IsString, IsUUID } from 'class-validator';
import { TasksService } from './tasks.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';

class CreateTaskDto {
  @IsString()
  title!: string;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsDateString()
  deadline?: string;

  @IsOptional()
  @IsString()
  assignedToUserId?: string;

  @IsOptional()
  @IsUUID()
  clientId?: string;
}

class TaskStatusDto {
  @IsString()
  status!: string;
}

@ApiTags('tasks')
@ApiBearerAuth()
@Controller()
export class TasksController {
  constructor(private readonly tasks: TasksService) {}

  @Get('stages/:stageId/tasks')
  list(@CurrentUser() user: AuthUser, @Param('stageId') stageId: string) {
    return this.tasks.list(user.id, stageId);
  }

  @Post('stages/:stageId/tasks')
  create(
    @CurrentUser() user: AuthUser,
    @Param('stageId') stageId: string,
    @Body() dto: CreateTaskDto,
  ) {
    return this.tasks.create(user.id, stageId, dto);
  }

  @Patch('tasks/:id/status')
  status(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: TaskStatusDto,
  ) {
    return this.tasks.updateStatus(user.id, id, dto.status);
  }
}
