import { Component, inject, signal } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { environment } from '../../environments/environment';
import { RESOURCES } from '../config/resources';
import { AuthService } from '../core/auth.service';
import { I18nService } from '../core/i18n.service';

@Component({
  selector: 'app-shell',
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  template: `
    <div class="shell" [class.collapsed]="collapsed()">
      <aside class="sidebar">
        <div class="brand">
          <span class="logo">{{ appName.charAt(0) }}</span>
          <span class="name">{{ appName }}</span>
        </div>
        <nav>
          <a routerLink="/" routerLinkActive="active" [routerLinkActiveOptions]="{ exact: true }">
            <span class="material-symbols-rounded">space_dashboard</span><span class="label">Dashboard</span>
          </a>
          @for (r of resources; track r.key) {
            <a [routerLink]="['/r', r.key]" routerLinkActive="active">
              <span class="material-symbols-rounded">{{ r.icon }}</span><span class="label">{{ r.label }}</span>
            </a>
          }
        </nav>
      </aside>
      <div class="main">
        <header class="topbar">
          <button class="icon-btn" (click)="collapsed.set(!collapsed())" aria-label="Toggle menu">
            <span class="material-symbols-rounded">menu</span>
          </button>
          <div class="spacer"></div>
          <button class="btn ghost" (click)="i18n.toggleDir()">{{ i18n.dir() === 'ltr' ? 'العربية' : 'English' }}</button>
          <div class="user">
            <span class="avatar">{{ (auth.user()?.fullName ?? '?').charAt(0) }}</span>
            <div>
              <div class="uname">{{ auth.user()?.fullName }}</div>
              <div class="urole">{{ auth.user()?.role }}</div>
            </div>
          </div>
          <button class="icon-btn" (click)="auth.logout()" aria-label="Log out">
            <span class="material-symbols-rounded">logout</span>
          </button>
        </header>
        <main class="content"><router-outlet /></main>
      </div>
    </div>
  `,
  styleUrl: './shell.scss',
})
export class Shell {
  protected readonly auth = inject(AuthService);
  protected readonly i18n = inject(I18nService);
  protected readonly resources = RESOURCES;
  protected readonly appName = environment.appName;
  protected readonly collapsed = signal(false);
}
