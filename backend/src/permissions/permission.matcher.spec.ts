import { describe, expect, it } from 'vitest';
import {
  DENIED_FLAGS,
  OWNER_FLAGS,
  pickBestPermission,
  type PermissionRow,
} from './permission.matcher.js';

const flags = (
  overrides: Partial<PermissionRow> &
    Pick<PermissionRow, 'userId' | 'propertyId' | 'stageId'>,
): PermissionRow => ({
  canView: false,
  canEdit: false,
  canAddExpense: false,
  canMarkTaskDone: false,
  canInviteOthers: false,
  canViewStatistics: false,
  ...overrides,
});

describe('pickBestPermission', () => {
  it('denies when no rows exist', () => {
    expect(pickBestPermission([], { propertyId: 'p1' })).toBeNull();
  });

  it('prefers stage-specific over property-wide', () => {
    const rows = [
      flags({
        userId: 'u1',
        propertyId: 'p1',
        stageId: null,
        canView: true,
        canEdit: true,
      }),
      flags({
        userId: 'u1',
        propertyId: 'p1',
        stageId: 's1',
        canView: true,
        canAddExpense: true,
      }),
    ];
    const match = pickBestPermission(rows, { propertyId: 'p1', stageId: 's1' });
    expect(match?.canAddExpense).toBe(true);
    expect(match?.canEdit).toBe(false);
  });

  it('falls back to property-wide when stage has no row', () => {
    const rows = [
      flags({
        userId: 'u1',
        propertyId: 'p1',
        stageId: null,
        canView: true,
        canMarkTaskDone: true,
      }),
    ];
    const match = pickBestPermission(rows, { propertyId: 'p1', stageId: 's9' });
    expect(match?.canMarkTaskDone).toBe(true);
  });

  it('uses org-wide permission when property is missing', () => {
    const rows = [
      flags({
        userId: 'u1',
        propertyId: null,
        stageId: null,
        canView: true,
        canInviteOthers: true,
      }),
    ];
    const match = pickBestPermission(rows, { propertyId: 'p1' });
    expect(match?.canInviteOthers).toBe(true);
  });

  it('does not leak another property permission', () => {
    const rows = [
      flags({
        userId: 'u1',
        propertyId: 'p2',
        stageId: null,
        canView: true,
        canEdit: true,
      }),
    ];
    expect(pickBestPermission(rows, { propertyId: 'p1' })).toBeNull();
  });

  it('specialist cannot view statistics unless explicitly granted', () => {
    const rows = [
      flags({
        userId: 'u1',
        propertyId: 'p1',
        stageId: 's1',
        canView: true,
        canAddExpense: true,
      }),
    ];
    const match = pickBestPermission(rows, { propertyId: 'p1', stageId: 's1' });
    expect(match?.canViewStatistics).toBe(false);
  });
});

describe('flag constants', () => {
  it('owner has every action', () => {
    expect(OWNER_FLAGS.canViewStatistics).toBe(true);
    expect(DENIED_FLAGS.canView).toBe(false);
  });
});
