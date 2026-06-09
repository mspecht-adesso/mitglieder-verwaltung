---
name: angular-routing
description: Konfiguriert Angular Routing mit Lazy Loading, Route Resolvers, Guards, verschachtelten Routen und Route-Parametern. Verwenden wenn eine neue Route angelegt werden soll, Daten vor der Navigation vorgeladen werden müssen, Routen abgesichert werden sollen oder programmatische Navigation implementiert wird.
disable-model-invocation: true
---

# Angular Routing

## Routen-Grundstruktur

```typescript
// src/app/app.routes.ts
import { Routes } from '@angular/router';
import { authGuard } from './core/guards/auth.guard';

export const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },

  // Öffentliche Routen
  {
    path: 'login',
    loadComponent: () => import('./features/auth/login/login.component')
      .then(m => m.LoginComponent),
  },

  // Geschützte Routen (Auth Guard)
  {
    path: '',
    canActivate: [authGuard],
    loadComponent: () => import('./shared/components/layout/app-layout.component')
      .then(m => m.AppLayoutComponent),
    children: [
      { path: 'dashboard', loadComponent: () => import('./features/dashboard/dashboard.component').then(m => m.DashboardComponent) },
      {
        path: 'members',
        loadChildren: () => import('./features/members/members.routes').then(m => m.MEMBERS_ROUTES),
      },
    ],
  },

  { path: '**', loadComponent: () => import('./shared/components/not-found/not-found.component').then(m => m.NotFoundComponent) },
];
```

## Feature-Routen (Lazy Loading)

```typescript
// src/app/features/members/members.routes.ts
import { Routes } from '@angular/router';
import { memberResolver } from './resolvers/member.resolver';

export const MEMBERS_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/member-list/member-list.component')
      .then(m => m.MemberListComponent),
  },
  {
    path: 'new',
    loadComponent: () => import('./pages/member-form/member-form.component')
      .then(m => m.MemberFormComponent),
  },
  {
    path: ':id',
    resolve: { member: memberResolver },  // Daten vorladen
    loadComponent: () => import('./pages/member-detail/member-detail.component')
      .then(m => m.MemberDetailComponent),
  },
  {
    path: ':id/edit',
    resolve: { member: memberResolver },
    loadComponent: () => import('./pages/member-form/member-form.component')
      .then(m => m.MemberFormComponent),
  },
];
```

## Resolver (Daten vorladen)

```typescript
// src/app/features/members/resolvers/member.resolver.ts
import { inject } from '@angular/core';
import { ResolveFn, Router } from '@angular/router';
import { catchError, EMPTY } from 'rxjs';
import { MemberService } from '../services/member.service';

export const memberResolver: ResolveFn<Member> = (route) => {
  const service = inject(MemberService);
  const router = inject(Router);

  return service.getById(route.paramMap.get('id')!).pipe(
    catchError(() => {
      router.navigate(['/members']);
      return EMPTY;
    })
  );
};
```

In der Zielkomponente:
```typescript
import { ActivatedRoute } from '@angular/router';
import { toSignal } from '@angular/core/rxjs-interop';

export class MemberDetailComponent {
  private route = inject(ActivatedRoute);

  readonly member = toSignal(
    this.route.data.pipe(map(data => data['member'] as Member))
  );
}
```

## Route-Parameter lesen

```typescript
// Signal-basiert (Angular 22)
import { injectRouteData, injectParams, injectQueryParams } from '@angular/router';

export class MemberDetailComponent {
  readonly id = injectParams('id');                  // :id aus URL
  readonly tab = injectQueryParams('tab');           // ?tab=...
  readonly member = injectRouteData<Member>('member'); // Resolver-Daten
}
```

## Programmatische Navigation

```typescript
private router = inject(Router);

// Einfach
this.router.navigate(['/members']);

// Mit Parametern
this.router.navigate(['/members', memberId]);

// Mit Query-Parametern
this.router.navigate(['/members'], { queryParams: { search: 'Muster' } });

// Nach Speichern: zurück zur vorherigen Seite
this.router.navigate(['..'], { relativeTo: this.route });
```

## Guards

```typescript
// Rollen-Guard
export const roleGuard = (requiredRole: string) =>
  inject(AuthService).currentUser()?.role === requiredRole
    ? true
    : inject(Router).createUrlTree(['/unauthorized']);

// In Routen:
{ path: 'admin', canActivate: [() => roleGuard('admin')], ... }
```

## RouterLink im Template

```html
<!-- Einfach -->
<a routerLink="/members">Mitglieder</a>

<!-- Mit Parameter -->
<a [routerLink]="['/members', member.id]">Details</a>

<!-- Aktiven Link hervorheben -->
<a routerLink="/members" routerLinkActive="nav__link--active" ariaCurrentWhenActive="page">
  Mitglieder
</a>
```

## Checkliste für neue Route

```
- [ ] Route in feature.routes.ts als Lazy Load definiert
- [ ] Auth Guard gesetzt (falls Authentifizierung erforderlich)
- [ ] Resolver für nötige Daten erstellt
- [ ] 404-Fallback in app.routes.ts vorhanden
- [ ] RouterLink mit routerLinkActive in Navigation ergänzt
- [ ] docs/technical/architektur.html aktualisiert
```
