import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { environment } from '../../../environments/environment';
import { AuthService } from '../../core/auth.service';

@Component({
  selector: 'app-login',
  imports: [FormsModule],
  template: `
    <div class="wrap">
      <form class="card" (ngSubmit)="submit()">
        <div class="logo">{{ appName.charAt(0) }}</div>
        <h1>{{ appName }}</h1>
        <p class="muted">Sign in to the admin dashboard</p>
        <label>Email<input type="email" name="email" [(ngModel)]="email" required autocomplete="username" /></label>
        <label>Password<input type="password" name="password" [(ngModel)]="password" required autocomplete="current-password" /></label>
        @if (error()) { <div class="error">{{ error() }}</div> }
        <button class="btn primary" type="submit" [disabled]="loading()">{{ loading() ? 'Signing in…' : 'Sign in' }}</button>
      </form>
    </div>
  `,
  styles: `
    .wrap { min-height: 100vh; display: grid; place-items: center; background: radial-gradient(circle at 20% 20%, var(--primary-soft), transparent 50%), var(--bg); padding: 24px; }
    .card { width: min(400px, 100%); display: flex; flex-direction: column; gap: 14px; padding: 32px; }
    .logo { width: 48px; height: 48px; border-radius: 14px; background: var(--primary); color: #fff; display: grid; place-items: center; font-weight: 700; font-size: 22px; }
    h1 { margin: 4px 0 0; font-size: 24px; }
    label { display: flex; flex-direction: column; gap: 6px; font-size: 14px; font-weight: 600; }
    .error { color: var(--danger); font-size: 14px; }
  `,
})
export class Login {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);
  protected readonly appName = environment.appName;
  protected email = '';
  protected password = '';
  protected readonly loading = signal(false);
  protected readonly error = signal('');

  submit(): void {
    this.loading.set(true);
    this.error.set('');
    this.auth.login(this.email, this.password).subscribe({
      next: () => this.router.navigateByUrl('/'),
      error: (e) => {
        this.error.set(e?.error?.message ?? 'Could not sign in');
        this.loading.set(false);
      },
    });
  }
}
