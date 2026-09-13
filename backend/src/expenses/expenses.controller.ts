import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import {
  IsDateString,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ExpensesService } from './expenses.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';

class CreateExpenseDto {
  @IsString()
  title!: string;

  @Type(() => Number)
  @IsNumber()
  @Min(0.01)
  amount!: number;

  @IsOptional()
  @IsString()
  currency?: string;

  @IsDateString()
  date!: string;

  @IsOptional()
  @IsString()
  receiptImageUrl?: string;

  @IsOptional()
  @IsString()
  notes?: string;

  @IsOptional()
  @IsUUID()
  clientId?: string;
}

@ApiTags('expenses')
@ApiBearerAuth()
@Controller()
export class ExpensesController {
  constructor(private readonly expenses: ExpensesService) {}

  @Get('properties/:propertyId/expenses')
  list(
    @CurrentUser() user: AuthUser,
    @Param('propertyId') propertyId: string,
    @Query('stageId') stageId?: string,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    return this.expenses.list(user.id, propertyId, { stageId, from, to });
  }

  @Post('stages/:stageId/expenses')
  create(
    @CurrentUser() user: AuthUser,
    @Param('stageId') stageId: string,
    @Body() dto: CreateExpenseDto,
  ) {
    return this.expenses.create(user.id, stageId, dto);
  }
}
