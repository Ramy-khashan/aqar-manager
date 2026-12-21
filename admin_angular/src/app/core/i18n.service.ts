import { DOCUMENT } from '@angular/common';
import { inject, Injectable, signal } from '@angular/core';

/** Switches the layout direction between LTR (English) and RTL (Arabic). */
@Injectable({ providedIn: 'root' })
export class I18nService {
  private readonly doc = inject(DOCUMENT);
  readonly dir = signal<'ltr' | 'rtl'>('ltr');

  toggleDir(): void {
    const next = this.dir() === 'ltr' ? 'rtl' : 'ltr';
    this.dir.set(next);
    this.doc.documentElement.dir = next;
    this.doc.documentElement.lang = next === 'rtl' ? 'ar' : 'en';
  }
}
