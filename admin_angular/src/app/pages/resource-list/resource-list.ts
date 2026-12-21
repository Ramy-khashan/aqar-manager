import { DatePipe, DecimalPipe } from '@angular/common';
import { Component, computed, effect, inject, input, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { RESOURCES } from '../../config/resources';
import { ApiService } from '../../core/api.service';
import { FieldDef, keyOf } from '../../core/models';

type Row = Record<string, unknown> & { id: string };

@Component({
  selector: 'app-resource-list',
  imports: [RouterLink, FormsModule, DatePipe, DecimalPipe],
  templateUrl: './resource-list.html',
  styleUrl: './resource-list.scss',
})
export class ResourceList {
  private readonly api = inject(ApiService);

  /** Route param bound through withComponentInputBinding. */
  readonly key = input.required<string>();

  protected readonly resource = computed(() => RESOURCES.find((r) => r.key === this.key()));
  protected readonly columns = computed(() => this.resource()?.fields.filter((f) => f.list) ?? []);
  protected readonly rows = signal<Row[]>([]);
  protected readonly total = signal(0);
  protected readonly page = signal(1);
  protected readonly limit = 20;
  protected readonly loading = signal(false);
  protected readonly error = signal('');
  protected search = '';
  protected readonly pages = computed(() => Math.max(1, Math.ceil(this.total() / this.limit)));

  constructor() {
    effect(() => {
      this.key();
      this.page.set(1);
      this.search = '';
      this.load();
    });
  }

  load(): void {
    const r = this.resource();
    if (!r) return;
    this.loading.set(true);
    this.error.set('');
    this.api.list(r.route, this.page(), this.limit, this.search).subscribe({
      next: (res) => {
        this.rows.set(res.data);
        this.total.set(res.total);
        this.loading.set(false);
      },
      error: (e) => {
        this.error.set(e?.error?.message ?? 'Could not load data');
        this.loading.set(false);
      },
    });
  }

  goTo(page: number): void {
    this.page.set(page);
    this.load();
  }

  remove(row: Row): void {
    const r = this.resource();
    if (!r || !confirm('Delete this record?')) return;
    this.api.remove(r.route, row.id).subscribe(() => this.load());
  }

  /** Value shown in a table cell. */
  cell(row: Row, f: FieldDef): unknown {
    if (f.type === 'relation') {
      const rel = row[f.name] as Record<string, unknown> | undefined;
      return rel?.[f.display ?? 'id'] ?? row[keyOf(f)] ?? '';
    }
    const v = row[f.name];
    if (f.type === 'json' || f.type === 'jsonArray') return v ? JSON.stringify(v).slice(0, 40) : '';
    return v;
  }
}
