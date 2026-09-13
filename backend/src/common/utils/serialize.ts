import { Prisma } from '@prisma/client';

export function decimalToNumber(
  value: Prisma.Decimal | number | string | null | undefined,
): number | null {
  if (value == null) return null;
  return Number(value);
}

export function toNumber(value: Prisma.Decimal | number | string): number {
  return Number(value);
}

export function sanitizeUser<T extends { passwordHash?: string }>(user: T) {
  const { passwordHash: _passwordHash, ...rest } = user;
  return rest;
}
