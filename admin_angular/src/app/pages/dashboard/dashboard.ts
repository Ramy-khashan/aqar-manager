import { Component, inject, OnInit, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { catchError, forkJoin, map, of } from 'rxjs';
import { RESOURCES } from '../../config/resources';
import { ApiService } from '../../core/api.service';
import { AuthService } from '../../core/auth.service';

interface Stat { key: string; label: string; icon: string; total: number | null; }

@Component({
  selector: 'app-dashboard',
  imports: [RouterLink],
  template: `
    <h1 class="page-title">Welcome back, {{ auth.user()?.fullName }}</h1>
    <p class="muted">Here's an overview of your data.</p>
    <div class="grid">
      @for (s of stats(); track s.key) {
        <a class="card stat" [routerLink]="['/r', s.key]">
          <span class="material-symbols-rounded icon">{{ s.icon }}</span>
          <div>
            <div class="value">{{ s.total ?? '—' }}</div>
            <div class="muted">{{ s.label }}</div>
          </div>
        </a>
      }
    </div>
  `,
  styles: `
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 16px; margin-top: 20px; }
    .stat { display: flex; align-items: center; gap: 16px; text-decoration: none; color: inherit; transition: transform .15s; }
    .stat:hover { transform: translateY(-2px); }
    .icon { width: 48px; height: 48px; border-radius: 12px; background: var(--primary-soft); color: var(--primary); display: grid; place-items: center; }
    .value { font-size: 28px; font-weight: 700; line-height: 1.1; }
  `,
})
export class Dashboard implements OnInit {
  private readonly api = inject(ApiService);
  protected readonly auth = inject(AuthService);
  protected readonly stats = signal<Stat[]>(RESOURCES.map((r) => ({ ...r, total: null })));

  ngOnInit(): void {
    forkJoin(
      RESOURCES.map((r) =>
        this.api.list(r.route, 1, 1).pipe(
          map((res) => res.total),
          catchError(() => of(null)),
        ),
      ),
    ).subscribe((totals) => this.stats.set(RESOURCES.map((r, i) => ({ ...r, total: totals[i] }))));
  }
}
