import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { REQUIRE_PERMISSION_KEY } from '../decorators/require-permission.decorator.js';
import { PermissionsService } from '../../permissions/permissions.service.js';
import type { PermissionAction } from '../../permissions/permission.types.js';
import type { AuthUser } from '../../auth/auth.types.js';
import { ErrorCodes } from '../constants/error-codes.js';

@Injectable()
export class PermissionGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly permissions: PermissionsService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const action = this.reflector.getAllAndOverride<PermissionAction | undefined>(
      REQUIRE_PERMISSION_KEY,
      [context.getHandler(), context.getClass()],
    );
    if (!action) return true;

    const request = context.switchToHttp().getRequest<{
      user: AuthUser;
      params: Record<string, string>;
      query: Record<string, string>;
      body: Record<string, string>;
    }>();

    const q = request.query ?? {};
    const allowed = await this.permissions.canPerform(request.user.id, action, {
      organizationId:
        request.params.organizationId ??
        request.params.orgId ??
        request.body?.organizationId ??
        q.organizationId,
      propertyId:
        request.params.propertyId ?? request.body?.propertyId ?? q.propertyId,
      stageId: request.params.stageId ?? request.body?.stageId ?? q.stageId,
    });

    if (!allowed) {
      throw new ForbiddenException({
        code: ErrorCodes.PERMISSION_DENIED,
        message: 'You do not have permission to perform this action.',
      });
    }
    return true;
  }
}
