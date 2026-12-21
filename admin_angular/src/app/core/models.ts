export type FieldType =
  | 'string' | 'text' | 'int' | 'decimal' | 'bool' | 'date' | 'json' | 'jsonArray' | 'enum' | 'relation';

export interface FieldDef {
  name: string;
  label: string;
  type: FieldType;
  required?: boolean;
  /** Shown as a column in the list table. */
  list?: boolean;
  /** Not editable from the form. */
  readOnly?: boolean;
  /** Enum options. */
  options?: string[];
  /** Relation: API route of the related resource and the property to display. */
  relationRoute?: string;
  display?: string;
  /** Column holding the related id. Defaults to `<name>Id`. */
  column?: string;
}

/** Request/response key that stores a field's value. */
export function keyOf(f: FieldDef): string {
  return f.type === 'relation' ? (f.column ?? f.name + 'Id') : f.name;
}

export interface ResourceDef {
  key: string;
  label: string;
  /** Singular name used in form titles. */
  singular?: string;
  icon: string;
  route: string;
  fields: FieldDef[];
  /** Admin-only resources may be hidden for other roles. */
  canCreate?: boolean;
}

export interface Paginated<T> {
  data: T[];
  total: number;
  page: number;
  limit: number;
}

export interface AuthUser {
  id: string;
  fullName: string;
  email: string;
  role: string;
}
