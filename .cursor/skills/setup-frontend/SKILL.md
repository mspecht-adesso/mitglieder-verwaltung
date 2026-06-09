---
name: setup-frontend
description: Erstellt das vollständige Frontend-Gerüst für die Mitgliederverwaltung mit Angular 22, Vite, SCSS, Standalone Components, Lazy-Loading-Routing und Jasmine/Karma. Verwenden wenn das Frontend zum ersten Mal aufgesetzt wird, die Frontend-Grundstruktur fehlt oder ein frisches Angular-Projekt initialisiert werden soll.
disable-model-invocation: true
---

# Frontend aufsetzen (Angular 22 + Vite)

## Checkliste

```
- [ ] 1. Angular-Projekt mit @angular/build:application (Vite) erstellen
- [ ] 2. SCSS-Architektur einrichten
- [ ] 3. Core- und Shared-Module anlegen
- [ ] 4. App-Routing mit Lazy Loading konfigurieren
- [ ] 5. HTTP-Client einrichten
- [ ] 6. ESLint konfigurieren
- [ ] 7. Globale SCSS-Variablen und Reset
- [ ] 8. Environments konfigurieren
- [ ] 9. Smoke-Test: App startet ohne Fehler
```

## Schritt 1: Projekt erstellen

```bash
ng new frontend \
  --routing \
  --style=scss \
  --standalone \
  --skip-git \
  --skip-tests=false

cd frontend
```

Angular 22 nutzt standardmäßig `@angular/build:application` (Vite-basiert). Prüfen in `angular.json`:
```json
"builder": "@angular/build:application"
```

## Schritt 2: Abhängigkeiten

```bash
# Bereits enthalten durch ng new – keine zusätzlichen Kern-Pakete nötig
# Optionale Ergänzungen:
npm install @angular/cdk   # für Accessibility-Hilfsmittel
```

## Schritt 3: Ordnerstruktur

```
src/app/
├── core/
│   ├── services/      # Singleton-Services (z.B. AuthService)
│   ├── guards/        # Route Guards
│   ├── interceptors/  # HTTP-Interceptors
│   └── core.providers.ts
├── shared/
│   ├── components/    # Wiederverwendbare Komponenten
│   ├── pipes/
│   └── directives/
└── features/
    └── members/       # Erstes Feature-Modul
```

```bash
mkdir -p src/app/{core/{services,guards,interceptors},shared/{components,pipes,directives},features/members}
```

## Schritt 4: App-Routing mit Lazy Loading

`src/app/app.routes.ts`:
```typescript
import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'members',
    pathMatch: 'full',
  },
  {
    path: 'members',
    loadChildren: () =>
      import('./features/members/members.routes').then(m => m.MEMBERS_ROUTES),
  },
  {
    path: '**',
    loadComponent: () =>
      import('./shared/components/not-found/not-found.component').then(m => m.NotFoundComponent),
  },
];
```

## Schritt 5: HTTP-Client

`src/app/app.config.ts`:
```typescript
import { ApplicationConfig } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';

export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(routes),
    provideHttpClient(withInterceptors([])), // Auth-Interceptor kommt später
  ],
};
```

## Schritt 6: ESLint

```bash
ng add @angular-eslint/schematics
```

Ergänze in `eslint.config.mjs` die Regeln:
- `@angular-eslint/prefer-standalone`: error
- `@angular-eslint/use-lifecycle-interface`: error
- `@typescript-eslint/no-explicit-any`: error

## Schritt 7: SCSS-Architektur

`src/styles/` anlegen:

```scss
/* _variables.scss */
:root {
  --color-primary: #1a56db;
  --color-text: #111827;
  --spacing-md: 1rem;
  /* ... */
}

/* _reset.scss */
*, *::before, *::after { box-sizing: border-box; }
body { margin: 0; font-family: system-ui, sans-serif; }

/* _mixins.scss */
@mixin respond-to($breakpoint) {
  @if $breakpoint == tablet { @media (min-width: 768px) { @content; } }
  @else if $breakpoint == desktop { @media (min-width: 1280px) { @content; } }
}
```

`src/styles.scss`:
```scss
@use 'styles/reset';
@use 'styles/variables';
```

## Schritt 8: Environments

`src/environments/environment.ts`:
```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:3000/api/v1',
};
```

`src/environments/environment.prod.ts`:
```typescript
export const environment = {
  production: true,
  apiUrl: '/api/v1',
};
```

## Schritt 9: Smoke-Test

```bash
npm start
# Erwartet: Kompilierung erfolgreich, App unter http://localhost:4200

npm test
# Erwartet: Alle Tests grün

npm run lint
# Erwartet: Keine Fehler
```

## Komponenten-Grundstruktur (Vorlage)

```typescript
import { ChangeDetectionStrategy, Component } from '@angular/core';

@Component({
  selector: 'app-example',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [],
  templateUrl: './example.component.html',
  styleUrl: './example.component.scss',
})
export class ExampleComponent {}
```
