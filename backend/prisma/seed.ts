import { PrismaClient, Role } from '@prisma/client';
import { hash } from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const email = 'owner@aqar.test';
  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) {
    console.log('Seed already applied');
    return;
  }

  const owner = await prisma.user.create({
    data: {
      fullName: 'Owner Demo',
      email,
      phone: '01000000000',
      passwordHash: await hash('Password1', 12),
    },
  });

  const org = await prisma.organization.create({
    data: {
      name: 'إدارة العقارات',
      ownerId: owner.id,
      members: {
        create: { userId: owner.id, role: Role.OWNER, status: 'active' },
      },
      propertyTypes: {
        create: [
          'apartment',
          'house',
          'building',
          'farm',
          'shop',
          'land',
          'villa',
        ].map((key) => ({ key })),
      },
    },
  });

  console.log(`Seeded owner ${owner.email} / Password1 (org ${org.name})`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
