class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ohoptzzebxcfrdxzdfdu.supabase.co',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9ob3B0enplYnhjZnJkeHpkZmR1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk0ODY5ODAsImV4cCI6MjEwNTA2Mjk4MH0.-GsnoHxYO6sU00sFii_lHiyHQkzVJlyUyvPAdoPsO4Y',
  );
  static const appName = 'Aqar Manager';

  /// Used as `emailRedirectTo`. Must be in Authentication → Redirect URLs.
  /// HTTPS is required: Gmail's in-app browser cannot open custom schemes,
  /// and the previous Site URL (`http://localhost:3000`) fails on a phone.
  static String get authRedirect => supabaseUrl;
}
