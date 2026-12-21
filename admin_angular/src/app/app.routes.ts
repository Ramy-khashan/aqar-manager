import { Routes } from '@angular/router';
import { authGuard } from './core/auth.guard';
import { Shell } from './layout/shell';

export const routes: Routes = [
  { path: 'login', loadComponent: () => import('./pages/login/login').then((m) => m.Login) },
  {
    path: '',
    component: Shell,
    canActivate: [authGuard],
    children: [
      { path: '', loadComponent: () => import('./pages/dashboard/dashboard').then((m) => m.Dashboard) },
      { path: 'r/:key', loadComponent: () => import('./pages/resource-list/resource-list').then((m) => m.ResourceList) },
      { path: 'r/:key/new', loadComponent: () => import('./pages/resource-form/resource-form').then((m) => m.ResourceForm) },
      { path: 'r/:key/:id', loadComponent: () => import('./pages/resource-form/resource-form').then((m) => m.ResourceForm) },
    ],
  },
  { path: '**', redirectTo: '' },
];
