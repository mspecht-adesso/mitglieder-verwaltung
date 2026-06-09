---
name: angular-state-management
description: Erklärt und implementiert State-Management-Muster in Angular 22 mit Signals für lokalen und globalem Zustand, RxJS für asynchrone Datenströme und die klare Entscheidungshilfe wann was verwendet wird. Verwenden wenn Zustand zwischen Komponenten geteilt werden soll, entschieden werden muss ob Signals oder RxJS genutzt werden, ein globaler Applikationszustand aufgebaut wird oder reaktive Datenpipelines implementiert werden.
disable-model-invocation: true
---

# Angular State Management

## Entscheidungshilfe: Signals vs. RxJS

| Situation | Mittel |
|---|---|
| Lokaler Komponentenzustand (sichtbar/geladen/etc.) | `signal()` |
| Berechneter Wert aus einem oder mehreren Signals | `computed()` |
| Globaler geteilter Zustand (Auth, ausgewähltes Mitglied) | Service mit `signal()` |
| HTTP-Request (einmalig, nicht geteilt) | `HttpClient` → `toSignal()` |
| Laufende Datenströme (WebSocket, Polling, Event-Chains) | RxJS Observable |
| Komplexe asynchrone Transformationen (debounce, switchMap) | RxJS → ggf. `toSignal()` am Ende |

**Faustregel**: Signals sind der Standard. RxJS nur wenn Streams oder komplexe Async-Logik nötig.

## Lokaler Zustand mit Signals

```typescript
export class MemberListComponent {
  protected readonly isLoading = signal(false);
  protected readonly error = signal<string | null>(null);
  protected readonly searchTerm = signal('');

  protected readonly filteredCount = computed(() =>
    this.members().filter(m => m.lastName.includes(this.searchTerm())).length
  );

  onSearch(term: string) {
    this.searchTerm.set(term);
  }
}
```

## Globaler Zustand: Service mit Signals

```typescript
// src/app/core/services/member-store.service.ts
@Injectable({ providedIn: 'root' })
export class MemberStoreService {
  private readonly _members = signal<Member[]>([]);
  private readonly _selectedId = signal<string | null>(null);
  private readonly _isLoading = signal(false);

  // Öffentliche, schreibgeschützte Signale
  readonly members = this._members.asReadonly();
  readonly isLoading = this._isLoading.asReadonly();
  readonly selectedMember = computed(() =>
    this._members().find(m => m.id === this._selectedId())
  );

  constructor(private http: HttpClient) {}

  loadMembers() {
    this._isLoading.set(true);
    this.http.get<Member[]>(`${environment.apiUrl}/members`).subscribe({
      next: members => { this._members.set(members); this._isLoading.set(false); },
      error: () => this._isLoading.set(false),
    });
  }

  selectMember(id: string) { this._selectedId.set(id); }

  addMember(member: Member) {
    this._members.update(list => [...list, member]);
  }

  updateMember(updated: Member) {
    this._members.update(list => list.map(m => m.id === updated.id ? updated : m));
  }

  removeMember(id: string) {
    this._members.update(list => list.filter(m => m.id !== id));
  }
}
```

In Komponenten verwenden:
```typescript
export class MemberListComponent {
  protected readonly store = inject(MemberStoreService);
  // Template: store.members(), store.isLoading(), store.selectedMember()
}
```

## HTTP-Daten als Signal laden

```typescript
// Einmalig laden, kein komplexer Stream
readonly members = toSignal(
  this.http.get<Member[]>(`${environment.apiUrl}/members`),
  { initialValue: [] }
);
```

## RxJS für komplexe Streams

```typescript
// Suchfeld mit Debounce — hier ist RxJS sinnvoll
readonly searchTerm$ = new Subject<string>();

readonly results$ = this.searchTerm$.pipe(
  debounceTime(300),
  distinctUntilChanged(),
  switchMap(term => this.memberService.search(term)),
  catchError(() => of([]))
);

// Am Ende als Signal, wenn im Template benötigt
readonly results = toSignal(this.results$, { initialValue: [] });
```

## Muster: Optimistisches Update

```typescript
addMember(dto: CreateMemberDto) {
  const tempId = crypto.randomUUID();
  const optimistic = { ...dto, id: tempId };

  // Sofort im UI anzeigen
  this._members.update(list => [...list, optimistic]);

  this.http.post<Member>(`${environment.apiUrl}/members`, dto).subscribe({
    next: saved => {
      // Temporäres durch echtes Objekt ersetzen
      this._members.update(list => list.map(m => m.id === tempId ? saved : m));
    },
    error: () => {
      // Rückgängig machen
      this._members.update(list => list.filter(m => m.id !== tempId));
    },
  });
}
```

## Anti-Patterns

```typescript
// ❌ Signal in ngOnChanges manuell synchronisieren
ngOnChanges() { this.localCopy.set(this.data()); } // unnötig

// ✅ computed() verwenden
readonly processed = computed(() => transform(this.data()));

// ❌ BehaviorSubject für einfachen Zustand
private subject = new BehaviorSubject<Member[]>([]);

// ✅ signal() verwenden
private readonly _members = signal<Member[]>([]);
```
