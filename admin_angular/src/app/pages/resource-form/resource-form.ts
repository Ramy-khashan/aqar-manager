import { Component, computed, effect, inject, input, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { RESOURCES } from '../../config/resources';
import { ApiService } from '../../core/api.service';
import { FieldDef, keyOf } from '../../core/models';

type Row = Record<string, unknown> & { id: string };

@Component({
  selector: 'app-resource-form',
  imports: [FormsModule, RouterLink],
  templateUrl: './resource-form.html',
  styleUrl: './resource-form.scss',
})
export class ResourceForm {
  private readonly api = inject(ApiService);
  private readonly router = inject(Router);

  readonly key = input.required<string>();
  readonly id = input<string>();

  protected readonly resource = computed(() => RESOURCES.find((r) => r.key === this.key()));
  protected readonly fields = computed(() => this.resource()?.fields.filter((f) => !f.readOnly) ?? []);
  protected readonly isEdit = computed(() => !!this.id());
  protected model: Record<string, unknown> = {};
  /** JSON fields are edited as text. */
  protected jsonText: Record<string, string> = {};
  protected readonly options = signal<Record<string, Row[]>>({});
  protected readonly saving = signal(false);
  protected readonly error = signal('');

  constructor() {
    effect(() => {
      const r = this.resource();
      const id = this.id();
      if (!r) return;
      this.model = {};
      this.jsonText = {};
      this.loadRelations(r.fields);
      if (id) {
        this.api.get(r.route, id).subscribe((row) => {
          for (const f of r.fields) {
            const k = keyOf(f);
            this.model[k] = f.type === 'date' && row[k] ? String(row[k]).slice(0, 16) : row[k];
            if (f.type === 'json' || f.type === 'jsonArray') this.jsonText[f.name] = JSON.stringify(row[k] ?? (f.type === 'json' ? {} : []), null, 2);
          }
        });
      }
    });
  }

  private loadRelations(fields: FieldDef[]): void {
    for (const f of fields.filter((x) => x.type === 'relation' && x.relationRoute)) {
      this.api.list(f.relationRoute!, 1, 100).subscribe({
        next: (res) => this.options.update((o) => ({ ...o, [f.name]: res.data })),
        error: () => this.options.update((o) => ({ ...o, [f.name]: [] })),
      });
    }
  }

  protected readonly keyOf = keyOf;

  protected label(row: Row, f: FieldDef): string {
    return String(row[f.display ?? 'id'] ?? row.id);
  }

  save(): void {
    const r = this.resource();
    if (!r) return;
    const body: Record<string, unknown> = {};
    try {
      for (const f of this.fields()) {
        const k = keyOf(f);
        let v = f.type === 'json' || f.type === 'jsonArray' ? this.jsonText[f.name] : this.model[k];
        if (v === undefined || v === '' || v === null) continue;
        if (f.type === 'int' || f.type === 'decimal') v = Number(v);
        if (f.type === 'json' || f.type === 'jsonArray') v = JSON.parse(String(v));
        if (f.type === 'date') v = new Date(String(v)).toISOString();
        body[k] = v;
      }
    } catch {
      this.error.set('One of the JSON fields is not valid JSON.');
      return;
    }
    this.saving.set(true);
    this.error.set('');
    const req = this.isEdit() ? this.api.update(r.route, this.id()!, body) : this.api.create(r.route, body);
    req.subscribe({
      next: () => this.router.navigate(['/r', r.key]),
      error: (e) => {
        const m = e?.error?.message;
        this.error.set(Array.isArray(m) ? m.join(', ') : (m ?? 'Could not save'));
        this.saving.set(false);
      },
    });
  }
}
