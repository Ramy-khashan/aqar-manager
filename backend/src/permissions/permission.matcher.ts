import type { PermissionContext } from './permission.types.js';

export type PermissionRow = {
  userId: string;
  propertyId: string | null;
  stageId: string | null;
  canView: boolean;
  canEdit: boolean;
  canAddExpense: boolean;
  canMarkTaskDone: boolean;
  canInviteOthers: boolean;
  canViewStatistics: boolean;
};

export function pickBestPermission(
  rows: PermissionRow[],
  ctx: PermissionContext,
): PermissionRow | null {
  if (ctx.stageId) {
    const stageExact = rows.find((p) => p.stageId === ctx.stageId);
    if (stageExact) return stageExact;
  }
  if (ctx.propertyId) {
    const propertyWide = rows.find(
      (p) => p.propertyId === ctx.propertyId && p.stageId == null,
    );
    if (propertyWide) return propertyWide;
  }
  return rows.find((p) => p.propertyId == null && p.stageId == null) ?? null;
}

export const OWNER_FLAGS = {
  canView: true,
  canEdit: true,
  canAddExpense: true,
  canMarkTaskDone: true,
  canInviteOthers: true,
  canViewStatistics: true,
} as const;

export const DENIED_FLAGS = {
  canView: false,
  canEdit: false,
  canAddExpense: false,
  canMarkTaskDone: false,
  canInviteOthers: false,
  canViewStatistics: false,
} as const;
