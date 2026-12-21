import { Injectable } from '@angular/core';
import { from, map, Observable } from 'rxjs';
import { RESOURCES } from '../config/resources';
import { Paginated } from './models';
import { supabase } from './supabase';

type Row = Record<string, unknown> & { id: string };

/**
 * Same interface as the REST ApiService, backed by Supabase tables.
 * `route` is the table name. Row Level Security decides what each user can see.
 */
@Injectable({ providedIn: 'root' })
export class ApiService {
  /** `*, property:properties(name)` style select for a table, built from the resource config. */
  private select(table: string): string {
    const res = RESOURCES.find((r) => r.route === table);
    const rels = (res?.fields ?? [])
      .filter((f) => f.type === 'relation' && f.relationRoute && f.column)
      .map((f) => `${f.name}:${f.relationRoute}!${f.column}(${f.display ?? 'id'})`);
    return ['*', ...rels].join(', ');
  }

  private searchColumn(table: string): string | undefined {
    const res = RESOURCES.find((r) => r.route === table);
    return res?.fields.find((f) => f.type === 'string' || f.type === 'text')?.name;
  }

  list(table: string, page = 1, limit = 20, search = ''): Observable<Paginated<Row>> {
    let q = supabase
      .from(table)
      .select(this.select(table), { count: 'exact' })
      .order('created_at', { ascending: false })
      .range((page - 1) * limit, page * limit - 1);
    const col = this.searchColumn(table);
    if (search && col) q = q.ilike(col, `%${search}%`);
    return from(q).pipe(
      map(({ data, count, error }) => {
        if (error) throw { error: { message: error.message } };
        return { data: (data ?? []) as unknown as Row[], total: count ?? 0, page, limit };
      }),
    );
  }

  get(table: string, id: string): Observable<Row> {
    return from(supabase.from(table).select(this.select(table)).eq('id', id).single()).pipe(
      map(({ data, error }) => {
        if (error) throw { error: { message: error.message } };
        return data as unknown as Row;
      }),
    );
  }

  create(table: string, body: unknown): Observable<Row> {
    return from(supabase.from(table).insert(body as object).select().single()).pipe(
      map(({ data, error }) => {
        if (error) throw { error: { message: error.message } };
        return data as Row;
      }),
    );
  }

  update(table: string, id: string, body: unknown): Observable<Row> {
    return from(supabase.from(table).update(body as object).eq('id', id).select().single()).pipe(
      map(({ data, error }) => {
        if (error) throw { error: { message: error.message } };
        return data as Row;
      }),
    );
  }

  remove(table: string, id: string): Observable<void> {
    return from(supabase.from(table).delete().eq('id', id)).pipe(
      map(({ error }) => {
        if (error) throw { error: { message: error.message } };
      }),
    );
  }
}
