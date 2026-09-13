import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';

export const DEFAULT_PROPERTY_TYPES = [
  'apartment',
  'house',
  'building',
  'farm',
  'shop',
  'land',
  'villa',
];

export const DEFAULT_TEMPLATES: Record<
  string,
  { key: string; stages: { nameKey: string; order: number }[] }
> = {
  residential_apartment: {
    key: 'residential_apartment',
    stages: [
      { nameKey: 'construction', order: 1 },
      { nameKey: 'plumbing', order: 2 },
      { nameKey: 'electrical', order: 3 },
      { nameKey: 'painting', order: 4 },
      { nameKey: 'flooring', order: 5 },
      { nameKey: 'finishing', order: 6 },
    ],
  },
  villa: {
    key: 'villa',
    stages: [
      { nameKey: 'construction', order: 1 },
      { nameKey: 'preparation', order: 2 },
      { nameKey: 'plumbing', order: 3 },
      { nameKey: 'electrical', order: 4 },
      { nameKey: 'hvac', order: 5 },
      { nameKey: 'painting', order: 6 },
      { nameKey: 'flooring', order: 7 },
      { nameKey: 'furniture', order: 8 },
      { nameKey: 'finishing', order: 9 },
    ],
  },
  shop: {
    key: 'shop',
    stages: [
      { nameKey: 'preparation', order: 1 },
      { nameKey: 'electrical', order: 2 },
      { nameKey: 'painting', order: 3 },
      { nameKey: 'finishing', order: 4 },
    ],
  },
};

@Injectable()
export class OrganizationsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(userId: string, name: string, logoUrl?: string) {
    const existing = await this.prisma.organization.findFirst({
      where: { ownerId: userId },
    });
    if (existing) {
      throw new BadRequestException({
        code: ErrorCodes.CONFLICT,
        message: 'You already own an organization',
      });
    }

    return this.prisma.$transaction(async (tx) => {
      const org = await tx.organization.create({
        data: { name, logoUrl, ownerId: userId },
      });
      await tx.organizationMember.create({
        data: {
          organizationId: org.id,
          userId,
          role: Role.OWNER,
          status: 'active',
        },
      });
      await tx.propertyType.createMany({
        data: DEFAULT_PROPERTY_TYPES.map((key) => ({
          organizationId: org.id,
          key,
        })),
      });
      await tx.stageTemplate.createMany({
        data: Object.values(DEFAULT_TEMPLATES).map((tpl) => ({
          organizationId: org.id,
          key: tpl.key,
          stages: tpl.stages,
        })),
      });
      return org;
    });
  }

  async getMine(userId: string) {
    const membership = await this.prisma.organizationMember.findFirst({
      where: { userId, status: 'active' },
      include: {
        organization: {
          include: {
            owner: {
              select: { id: true, fullName: true, email: true, avatarUrl: true },
            },
            propertyTypes: true,
            templates: true,
          },
        },
      },
    });
    if (!membership) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'No organization found',
      });
    }
    return { ...membership.organization, myRole: membership.role };
  }

  async update(
    userId: string,
    id: string,
    data: { name?: string; logoUrl?: string },
  ) {
    const org = await this.prisma.organization.findUnique({ where: { id } });
    if (!org || org.ownerId !== userId) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Organization not found',
      });
    }
    return this.prisma.organization.update({ where: { id }, data });
  }

  async addPropertyType(userId: string, organizationId: string, key: string) {
    const org = await this.prisma.organization.findUnique({
      where: { id: organizationId },
    });
    if (!org || org.ownerId !== userId) {
      throw new NotFoundException({
        code: ErrorCodes.NOT_FOUND,
        message: 'Organization not found',
      });
    }
    return this.prisma.propertyType.create({
      data: { organizationId, key: key.trim().toLowerCase() },
    });
  }

  async listMembers(organizationId: string) {
    return this.prisma.organizationMember.findMany({
      where: { organizationId, status: { not: 'removed' } },
      include: {
        user: {
          select: {
            id: true,
            fullName: true,
            email: true,
            phone: true,
            avatarUrl: true,
          },
        },
      },
      orderBy: { invitedAt: 'asc' },
    });
  }
}
