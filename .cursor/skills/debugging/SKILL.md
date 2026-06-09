---
name: debugging
description: Systematische Debugging-Strategien für das Node.js/ExpressJS-Backend und das Angular-Frontend der Mitgliederverwaltung. Verwenden wenn ein Fehler untersucht werden soll, Tests unerwartet fehlschlagen, HTTP-Fehler auftreten, Angular-Komponenten sich seltsam verhalten oder Datenbankabfragen falsche Ergebnisse liefern.
disable-model-invocation: true
---

# Debugging

## Backend (Node.js + Express)

### Laufzeitfehler finden

```bash
# Server im Debug-Modus starten (Node Inspector)
node --inspect src/server.ts
# Dann in Chrome: chrome://inspect

# Mit ts-node-dev (dev-Modus hat bereits --inspect-Unterstützung):
ts-node-dev --inspect --respawn src/server.ts
```

### HTTP-Fehler diagnosieren

1. **Status-Code prüfen**: Ist es 4xx (Client-Fehler) oder 5xx (Server-Fehler)?
2. **Response-Body lesen**: Enthält `error`-Feld eine aussagekräftige Meldung?
3. **Server-Logs** (`morgan` + Logger): Welche Route wurde aufgerufen? Wie lange dauerte sie?
4. **Error-Handler**: Stack-Trace in der Konsole?

```typescript
// Temporärer Debug-Log in Controller (vor Commit entfernen!)
console.log('Request body:', JSON.stringify(req.body, null, 2));
console.log('Request user:', req.user);
```

### Datenbankabfragen debuggen

```bash
# Prisma Query-Logging aktivieren (.env):
DATABASE_URL="...?schema=public"
# In prisma.ts: log: ['query', 'error', 'warn']
```

```bash
# Datenbankzustand prüfen
npx prisma studio
```

### Jest-Tests debuggen

```bash
# Einzelnen Test isoliert ausführen
npx jest --testNamePattern="should return member"

# Mit Verbose-Ausgabe
npx jest --verbose

# Ohne Parallelisierung (hilft bei Race Conditions)
npx jest --runInBand

# Watch-Modus
npx jest --watch
```

## Frontend (Angular)

### Angular DevTools

1. Chrome-Extension "Angular DevTools" installieren
2. F12 → Tab "Angular" öffnen
3. Komponentenbaum, Inputs/Outputs und Change-Detection-Zyklen inspizieren

### Häufige Angular-Fehler

| Fehler | Ursache | Lösung |
|---|---|---|
| `ExpressionChangedAfterItHasBeenCheckedError` | Zustandsänderung nach Change Detection | Signal verwenden oder `ChangeDetectorRef.detectChanges()` |
| `NullInjectorError` | Service nicht provided | `providedIn: 'root'` oder in `app.config.ts` eintragen |
| HTTP 401 bei API-Aufruf | Token fehlt im Header | `AuthInterceptor` korrekt registriert? |
| Template rendert nicht | `OnPush` + kein Signal/Observable | `signal()` für reaktive Werte nutzen |
| Route lädt nicht | Lazy-Loading-Fehler | Browser-Konsole auf Chunk-Ladefehler prüfen |

### HTTP-Anfragen debuggen

```typescript
// In DevTools → Network → Fetch/XHR
// Request-Header prüfen: Authorization: Bearer <token>?
// Response-Status und Body lesen
```

Alternativ Interceptor mit Logging:
```typescript
export const loggingInterceptor: HttpInterceptorFn = (req, next) => {
  console.log(`→ ${req.method} ${req.url}`);
  return next(req).pipe(
    tap(event => { if (event.type === 4) console.log(`← ${event.status}`); })
  );
};
```

### Karma/Jasmine-Tests debuggen

```bash
# Tests im Browser öffnen (mit Debugging-Unterstützung)
npm test -- --include="**/member*.spec.ts"
```

In Chrome DevTools → Sources: Breakpoints in Spec-Dateien setzen.

### Playwright E2E-Tests debuggen

```bash
# Visueller Modus (Browser öffnet sich)
npx playwright test --headed

# Step-by-step mit Inspector
npx playwright test --debug

# Nur fehlgeschlagene Tests erneut ausführen
npx playwright test --last-failed
```

## Allgemeine Debugging-Strategie

1. **Eingrenzen**: Wo genau tritt der Fehler auf? Backend, Frontend, Datenbank?
2. **Reproduzieren**: Minimaler Testfall, der den Fehler zeigt
3. **Hypothese**: Was könnte die Ursache sein?
4. **Prüfen**: Log, Breakpoint oder Test hinzufügen
5. **Beheben**: Kleinste mögliche Änderung
6. **Verifizieren**: Test schreiben, der den Fix absichert
