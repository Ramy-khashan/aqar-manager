import { computed, inject, Injectable, signal } from '@angular/core';
import { Router } from '@angular/router';
import { from, map, Observable, switchMap } from 'rxjs';
import { AuthUser } from './models';
import { supabase } from './supabase';

const USER_KEY = 'admin.user';

function read(key: string): string | null {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}

/** Supabase email/password sign-in. Supabase keeps the session itself. */
@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly router = inject(Router);

  readonly user = signal<AuthUser | null>(JSON.parse(read(USER_KEY) ?? 'null'));
  readonly token = signal<string | null>(this.user() ? 'supabase' : null);
  readonly isLoggedIn = computed(() => !!this.user());

  login(email: string, password: string): Observable<{ accessToken: string; user: AuthUser }> {
    return from(supabase.auth.signInWithPassword({ email, password })).pipe(
      switchMap(({ data, error }) => {
        if (error || !data.user) throw { error: { message: error?.message ?? 'Could not sign in' } };
        return from(supabase.from('profiles').select('id, full_name, email').eq('id', data.user.id).single()).pipe(
          map(({ data: p }) => {
            const user: AuthUser = {
              id: data.user.id,
              fullName: (p?.full_name as string) || email,
              email,
              role: 'owner',
            };
            this.user.set(user);
            this.token.set(data.session?.access_token ?? 'supabase');
            try {
              localStorage.setItem(USER_KEY, JSON.stringify(user));
            } catch {
              /* ignore */
            }
            return { accessToken: this.token()!, user };
          }),
        );
      }),
    );
  }

  logout(): void {
    void supabase.auth.signOut();
    this.user.set(null);
    this.token.set(null);
    try {
      localStorage.removeItem(USER_KEY);
    } catch {
      /* ignore */
    }
    this.router.navigateByUrl('/login');
  }
}
