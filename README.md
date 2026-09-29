# Aqar Manager

تطبيق Flutter + **Supabase** لإدارة العقارات أثناء البناء والتشطيب: المراحل، الميزانية، الفريق، ومتابعة المالك.

**مصدر الحقيقة:** الموبايل يتكلم مع Supabase مباشرة (Auth + Postgres RLS + RPCs + Storage).

- دليل العميل: [`docs/CLIENT_GUIDE.md`](docs/CLIENT_GUIDE.md)
- توثيق الباك إند (الجداول، الصلاحيات، الإشعارات): [`docs/BACKEND.md`](docs/BACKEND.md)

## المتطلبات

- Flutter 3.9+
- حساب Supabase (المشروع الحالي: `ohoptzzebxcfrdxzdfdu`)
- مشروع Firebase للإشعارات والإعدادات عن بُعد (`aqar-manager-8bbb4`)

## التشغيل

```bash
cd mobile
flutter pub get
flutter run
```

بيانات Supabase لها قيم افتراضية في `mobile/lib/core/utils/constants/app_config.dart`، وينفع تتجاوزها وقت البناء:

```bash
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## قاعدة البيانات

شغّل ملفات `supabase/migrations/` بالترتيب في SQL Editor:

| الملف | الغرض |
|---|---|
| `20260315000000_init.sql` | الجداول، الـ RLS، الـ RPCs |
| `20260315200000_property_owner_follow_up.sql` | متابعة المالك والملاحظات |
| `20260316120000_fix_signup_profile_trigger.sql` | إصلاح إنشاء البروفايل عند التسجيل |
| `20260922000000_phase1_app_config.sql` | تحديث إجباري / صيانة / أعلام ميزات |
| `20260922010000_notifications_push_webhook.sql` | استدعاء `notify-push` عند إدخال إشعار |

## الإشعارات

```bash
supabase link --project-ref ohoptzzebxcfrdxzdfdu
supabase functions deploy notify-push --use-api
```

الفانكشن محتاجة secret اسمه `FIREBASE_SERVICE_ACCOUNT` (محتوى ملف الـ service account من Firebase).

## الهيكل

```
mobile/     Flutter (Bloc, GetIt, go_router, Hive offline sync)
supabase/   migrations + edge functions
docs/       دليل العميل
```

## أوفلاين

أي مصروف أو مهمة تُحفظ محليًا في Hive وتدخل قائمة `sync_queue`، ثم تُرفع تلقائيًا عند عودة الاتصال مع `clientId` لمنع التكرار.

## الاختبار

```bash
cd mobile && flutter analyze && flutter test
```
