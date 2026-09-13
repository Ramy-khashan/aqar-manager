import { Body, Controller, Get, Param, Post, Put } from '@nestjs/common';
import { ApiBearerAuth, ApiProperty, ApiPropertyOptional, ApiTags } from '@nestjs/swagger';
import { IsOptional, IsString, MinLength } from 'class-validator';
import { OrganizationsService } from './organizations.service.js';
import { CurrentUser } from '../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';

class CreateOrganizationDto {
  @ApiProperty()
  @IsString()
  @MinLength(2)
  name!: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  logoUrl?: string;
}

class UpdateOrganizationDto {
  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MinLength(2)
  name?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  logoUrl?: string;
}

class AddPropertyTypeDto {
  @ApiProperty()
  @IsString()
  @MinLength(2)
  key!: string;
}

@ApiTags('organizations')
@ApiBearerAuth()
@Controller('organizations')
export class OrganizationsController {
  constructor(private readonly organizations: OrganizationsService) {}

  @Post()
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateOrganizationDto) {
    return this.organizations.create(user.id, dto.name, dto.logoUrl);
  }

  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.organizations.getMine(user.id);
  }

  @Put(':id')
  update(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdateOrganizationDto,
  ) {
    return this.organizations.update(user.id, id, dto);
  }

  @Post(':id/property-types')
  addType(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: AddPropertyTypeDto,
  ) {
    return this.organizations.addPropertyType(user.id, id, dto.key);
  }

  @Get(':id/members')
  members(@Param('id') id: string) {
    return this.organizations.listMembers(id);
  }
}
