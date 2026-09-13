export type PermissionAction =
  | 'canView'
  | 'canEdit'
  | 'canAddExpense'
  | 'canMarkTaskDone'
  | 'canInviteOthers'
  | 'canViewStatistics';

export interface PermissionContext {
  organizationId?: string;
  propertyId?: string;
  stageId?: string;
}

export interface PermissionFlags {
  canView: boolean;
  canEdit: boolean;
  canAddExpense: boolean;
  canMarkTaskDone: boolean;
  canInviteOthers: boolean;
  canViewStatistics: boolean;
}
