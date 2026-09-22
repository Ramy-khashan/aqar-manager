# Aqar Manager

تطبيق Flutter + **Supabase** لإدارة العقارات أثناء البناء والتشطيب: المراحل، الميزانية، الفريق، ومتابعة المالك.

**مصدر الحقيقة:** الموبايل يتكلم مع Supabase مباشرة (Auth + Postgres RLS + RPCs + Storage). الـ NestJS في مجلد `backend/` مسار قديم وغير مستخدم من التطبيق الحالي.

دليل العميل: [`docs/CLIENT_GUIDE.md`](docs/CLIENT_GUIDE.md)

إعدادات عن بُعد (تحديث إجباري / صيانة / أعلام ميزات): شغّل `supabase/migrations/20260922000000_phase1_app_config.sql` في SQL Editor.


## المتطلبات

- Node.js 20+
- Flutter 3.9+
- PostgreSQL 15+

Docker اختياري (`docker-compose.yml`).

## التشغيل المحلي

### 1) قاعدة البيانات

```bash
# لو Docker متاح:
docker compose up -d postgres

# أو PostgreSQL محلي بنفس بيانات .env:
# postgresql://aqar:aqar@localhost:5432/property_db
```

### 2) الباك إند

```bash
cd backend
cp .env.example .env
npm install
npx prisma migrate dev --name init
npx prisma db seed
npm run start:dev
```

- API: `http://localhost:3000/api`
- Swagger: `http://localhost:3000/api/docs`
- حساب تجريبي بعد الـ seed: `owner@aqar.test` / `Password1`

### 3) الموبايل

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api
```

على محاكي Android استخدم `http://10.0.2.2:3000/api`.

## الهيكل

```
backend/   NestJS + Prisma + PostgreSQL
mobile/     Flutter (Riverpod, go_router, Hive offline sync)
```

## أوفلاين

أي مصروف أو مهمة تُحفظ محليًا في Hive وتدخل قائمة `sync_queue`، ثم تُرفع تلقائيًا عند عودة الاتصال مع `clientId` لمنع التكرار.

## الاختبار

```bash
cd backend && npm test
cd mobile && flutter test
```
