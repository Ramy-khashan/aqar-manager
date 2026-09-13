import { ForbiddenException, Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import { PermissionsService } from '../permissions/permissions.service.js';
import { OrganizationsService } from '../organizations/organizations.service.js';
import { ErrorCodes } from '../common/constants/error-codes.js';
import { toNumber } from '../common/utils/serialize.js';

@Injectable()
export class StatisticsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly permissions: PermissionsService,
    private readonly organizations: OrganizationsService,
  ) {}

  async overview(
    userId: string,
    query: { propertyId?: string; from?: string; to?: string },
  ) {
    const org = await this.organizations.getMine(userId);
    const allowed = await this.permissions.canPerform(
      userId,
      'canViewStatistics',
      {
        organizationId: org.id,
        propertyId: query.propertyId,
      },
    );
    if (!allowed) {
      throw new ForbiddenException({
        code: ErrorCodes.PERMISSION_DENIED,
        message: 'Only the owner can view statistics',
      });
    }

    const propertyFilter = query.propertyId
      ? { id: query.propertyId, organizationId: org.id, isArchived: false }
      : { organizationId: org.id, isArchived: false };

    const properties = await this.prisma.property.findMany({
      where: propertyFilter,
      include: {
        stages: { include: { expenses: true, tasks: true } },
        expenses: query.from || query.to
          ? {
              where: {
                date: {
                  ...(query.from ? { gte: new Date(query.from) } : {}),
                  ...(query.to ? { lte: new Date(query.to) } : {}),
                },
              },
            }
          : true,
      },
    });

    let totalPlannedMin = 0;
    let totalPlannedMax = 0;
    let totalActualExpense = 0;
    let totalStages = 0;
    let completedStages = 0;
    const expensesByStageType: Record<string, number> = {};
    const delayedProperties: {
      id: string;
      name: string;
      delayedStages: string[];
    }[] = [];

    for (const property of properties) {
      const delayed: string[] = [];
      for (const stage of property.stages) {
        totalStages += 1;
        if (stage.status === 'completed') completedStages += 1;
        totalPlannedMin += Number(stage.budgetMin ?? 0);
        totalPlannedMax += Number(stage.budgetMax ?? 0);
        if (
          stage.deadline &&
          stage.deadline < new Date() &&
          stage.status !== 'completed'
        ) {
          delayed.push(stage.name);
        }
        const stageActual = stage.expenses.reduce(
          (sum, e) => sum + toNumber(e.amount),
          0,
        );
        expensesByStageType[stage.name] =
          (expensesByStageType[stage.name] ?? 0) + stageActual;
      }
      const actual = property.expenses.reduce(
        (sum, e) => sum + toNumber(e.amount),
        0,
      );
      totalActualExpense += actual;
      if (delayed.length) {
        delayedProperties.push({
          id: property.id,
          name: property.name,
          delayedStages: delayed,
        });
      }
    }

    const budgetVsActual = properties.map((p) => {
      const plannedMin = p.stages.reduce(
        (s, st) => s + Number(st.budgetMin ?? 0),
        0,
      );
      const plannedMax = p.stages.reduce(
        (s, st) => s + Number(st.budgetMax ?? 0),
        0,
      );
      const actual = p.expenses.reduce((s, e) => s + toNumber(e.amount), 0);
      return {
        propertyId: p.id,
        name: p.name,
        plannedMin,
        plannedMax,
        actual,
        variance: actual - plannedMax,
      };
    });

    return {
      totalPlannedBudget: { min: totalPlannedMin, max: totalPlannedMax },
      totalActualExpense,
      completionPercentage: totalStages
        ? Math.round((completedStages / totalStages) * 100)
        : 0,
      expensesByStageType: Object.entries(expensesByStageType).map(
        ([name, total]) => ({ name, total }),
      ),
      delayedProperties,
      budgetVsActual,
    };
  }
}
