import { SetMetadata } from '@nestjs/common';
import type { PermissionAction } from '../../permissions/permission.types.js';

export const REQUIRE_PERMISSION_KEY = 'requirePermission';

export const RequirePermission = (action: PermissionAction) =>
  SetMetadata(REQUIRE_PERMISSION_KEY, action);
