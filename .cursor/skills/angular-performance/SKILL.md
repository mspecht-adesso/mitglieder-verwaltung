---
name: angular-performance
description: Optimiert Angular-Anwendungen durch OnPush Change Detection, Signals, trackBy, Lazy Loading, Deferrable Views und Bundle-Analyse. Verwenden wenn die Anwendung träge reagiert, zu viele Change-Detection-Zyklen ausgelöst werden, der Bundle zu groß ist oder eine Komponente mit großen Listen optimiert werden soll.
disable-model-invocation: true
---

# Angular Performance

## Change Detection: OnPush + Signals

Alle Komponenten mit `ChangeDetectionStrategy.OnPush`. Angular prüft dann nur noch bei:
- Neuer Input-Referenz
- Signal-Änderung
- Event in der Komponente
- Explizitem `markForCheck()`

```typescript
// ✅ Signals lösen automatisch minimale Change Detection aus
readonly count = signal(0);
increment() { this.count.update(n => n + 1); } // Nur diese Komponente aktualisiert

// ❌ Direktes Mutieren funktioniert nicht mit OnPush
this.members.push(newMember); // Template aktualisiert sich nicht!

// ✅ Immer neue Referenz erzeugen
this.members.update(list => [...list, newMember]);
```

## trackBy in @for

Ohne `track` rendert Angular bei Array-Änderungen alle DOM-Elemente neu.

```html
<!-- ✅ Angular 22: @for mit track -->
@for (member of members(); track member.id) {
  <app-member-card [member]="member" />
}

<!-- Für Primitive -->
@for (item of items; track $index) { ... }
```

## Deferrable Views (@defer)

Große oder selten sichtbare Teile der UI verzögert laden:

```html
<!-- Laden wenn Element in den Viewport kommt -->
@defer (on viewport) {
  <app-member-statistics [memberId]="id()" />
} @placeholder (minimum 200ms) {
  <div class="skeleton-card" aria-hidden="true"></div>
} @loading {
  <app-spinner />
} @error {
  <p>Statistiken konnten nicht geladen werden.</p>
}

<!-- Laden nach Idle -->
@defer (on idle) {
  <app-help-tooltip />
}

<!-- Laden bei Interaktion -->
@defer (on interaction(triggerEl)) {
  <app-member-details />
}
```

## Pure Pipes statt Methoden im Template

```typescript
// ❌ Methode im Template — wird bei jedem Change-Detection-Lauf aufgerufen
{{ formatDate(member.memberSince) }}

// ✅ Pure Pipe — wird nur bei neuen Werten berechnet
{{ member.memberSince | memberDate }}
```

```typescript
@Pipe({ name: 'memberDate', standalone: true, pure: true })
export class MemberDatePipe implements PipeTransform {
  transform(date: Date): string {
    return new Intl.DateTimeFormat('de-DE').format(date);
  }
}
```

## Bundle-Analyse

```bash
# Bundle-Statistiken generieren
ng build --stats-json

# Visualisierung mit webpack-bundle-analyzer
npx webpack-bundle-analyzer dist/frontend/browser/stats.json
```

Warnschwellen in `angular.json` konfigurieren:
```json
"budgets": [
  { "type": "initial", "maximumWarning": "500kb", "maximumError": "1mb" },
  { "type": "anyComponentStyle", "maximumWarning": "4kb" }
]
```

## Bilder optimieren

```html
<!-- NgOptimizedImage für automatische Optimierung -->
<img ngSrc="/assets/logo.png" width="120" height="40" priority alt="Vereinslogo" />

<!-- Responsive mit srcset -->
<img ngSrc="/assets/photo.jpg" width="800" height="600"
     sizes="(max-width: 768px) 100vw, 50vw" alt="..." />
```

```typescript
import { NgOptimizedImage } from '@angular/common';
// In Component imports hinzufügen
```

## Virtual Scrolling (große Listen)

Bei Listen mit > 100 Einträgen:

```bash
npm install @angular/cdk
```

```html
<cdk-virtual-scroll-viewport itemSize="72" class="member-list-viewport">
  @for (member of members(); track member.id) {
    <app-member-row *cdkVirtualFor="let member of members()" [member]="member" />
  }
</cdk-virtual-scroll-viewport>
```

```scss
.member-list-viewport { height: 600px; }
```

## Performance-Checkliste

```
- [ ] Alle Komponenten mit OnPush
- [ ] Signals statt BehaviorSubjects für Zustand
- [ ] @for mit track member.id
- [ ] Methoden im Template durch Pipes ersetzt
- [ ] Große Sub-Trees mit @defer deferred
- [ ] Bundle-Budget in angular.json konfiguriert
- [ ] Listen > 100 Einträge: virtual scrolling prüfen
- [ ] Bilder mit NgOptimizedImage eingebunden
```
