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

  /// Used as `emailRedirectTo`. Must be listed exactly in
  /// Authentication → URL Configuration → Redirect URLs, otherwise Supabase
  /// silently falls back to the Site URL. Matches the deep link declared in
  /// AndroidManifest.xml / Info.plist, so supabase_flutter picks it up.
  static const authRedirect = 'aqarmanager://login-callback';
}
