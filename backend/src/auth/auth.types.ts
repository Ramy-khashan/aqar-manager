export type AuthUser = {
  id: string;
  fullName: string;
  email: string;
  phone: string | null;
  avatarUrl: string | null;
  preferredLang: string;
  themeMode: string;
  isActive: boolean;
};
