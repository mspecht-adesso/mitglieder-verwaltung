---
name: angular-components
description: Erstellt Angular 22 Standalone Components nach Projektkonventionen mit OnPush Change Detection, Signals, korrekter Input/Output-Deklaration und barrierefreien Templates. Verwenden wenn eine neue Angular-Komponente erstellt werden soll, Inputs/Outputs definiert werden, eine Komponente refaktoriert wird oder Template-Muster gefragt sind.
disable-model-invocation: true
---

# Angular Components

## Pflicht-Vorlage

Jede Komponente folgt diesem Grundgerüst:

```typescript
import { ChangeDetectionStrategy, Component, input, output, signal } from '@angular/core';

@Component({
  selector: 'app-member-card',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [],
  templateUrl: './member-card.component.html',
  styleUrl: './member-card.component.scss',
})
export class MemberCardComponent {
  // Inputs (Angular 22: signal-based inputs)
  readonly member = input.required<Member>();
  readonly isSelected = input(false);

  // Outputs
  readonly selected = output<Member>();
  readonly deleted = output<string>(); // ID

  // Lokaler Zustand
  readonly isExpanded = signal(false);

  // Berechnete Werte
  readonly fullName = computed(() => `${this.member().firstName} ${this.member().lastName}`);

  onSelect() {
    this.selected.emit(this.member());
  }
}
```

## Inputs & Outputs (Angular 22)

```typescript
// Pflicht-Input (wirft Fehler wenn nicht übergeben)
readonly id = input.required<string>();

// Optionaler Input mit Default
readonly label = input('Mitglied');

// Transformierter Input
readonly count = input(0, { transform: numberAttribute });

// Output
readonly save = output<FormValue>();
readonly cancel = output<void>();
```

> Kein `@Input()`/`@Output()` mehr verwenden — signal-based inputs sind Standard in Angular 22.

## Komponenten-Typen

| Typ | Beschreibung | Beispiel |
|---|---|---|
| **Smart/Container** | Holt Daten, kennt Services, hat Routing-Logik | `MemberListPageComponent` |
| **Presentational** | Nur Inputs/Outputs, keine Services | `MemberCardComponent` |
| **Layout** | Strukturiert die Seite | `PageLayoutComponent` |

Smart Components in `features/`, Presentational in `shared/components/`.

## Template-Muster

### Bedingtes Rendering

```html
@if (members().length > 0) {
  <ul>
    @for (member of members(); track member.id) {
      <li><app-member-card [member]="member" /></li>
    }
  </ul>
} @else {
  <p>Keine Mitglieder gefunden.</p>
}
```

### Defer (Lazy Template Loading)

```html
@defer (on viewport) {
  <app-member-details [member]="selectedMember()" />
} @placeholder {
  <div class="skeleton" aria-hidden="true"></div>
}
```

### Async-Daten mit AsyncPipe

```html
@if (members$ | async; as members) {
  <!-- members ist hier definiert -->
}
```

## Accessibility-Pflichtpunkte im Template

- Semantische Elemente: `<section>`, `<article>`, `<button>` statt `<div>`
- `role` und `aria-label` bei Icons ohne Text
- `id` + `for` bei Formularfeldern (siehe `angular-forms`)
- Fokus-Management bei Dialogen: `cdkTrapFocus` aus `@angular/cdk`

## Datei-Konvention

```
member-card/
├── member-card.component.ts
├── member-card.component.html
├── member-card.component.scss
└── member-card.component.spec.ts
```

Selector-Präfix: immer `app-`.

## Lifecycle

Bevorzugte Hooks in Reihenfolge:
1. `ngOnInit` — initiale Datenladelogik (nicht für Signals nötig)
2. `ngOnChanges` — bei Input-Änderungen (Signals bevorzugen)
3. `ngOnDestroy` — Subscriptions beenden (`takeUntilDestroyed()` bevorzugen)

```typescript
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

// Automatisch unsubscriben beim Zerstören der Komponente
this.service.data$.pipe(takeUntilDestroyed()).subscribe(...);
```
