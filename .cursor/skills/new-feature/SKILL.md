---
name: new-feature
description: Geführter Workflow für die Implementierung eines neuen Features in der Mitgliederverwaltung. Deckt Backend (Route/Controller/Service/Test) und Frontend (Angular-Komponente inkl. Accessibility und Responsive Design) vollständig ab. Verwenden wenn ein neues Feature implementiert werden soll, eine neue API-Route benötigt wird oder eine neue Angular-Komponente bzw. Seite erstellt werden soll.
disable-model-invocation: true
---

# Neues Feature implementieren

## Checkliste (in dieser Reihenfolge abarbeiten)

```
- [ ] 1. Backend: Route definieren
- [ ] 2. Backend: Controller erstellen
- [ ] 3. Backend: Service-Logik implementieren
- [ ] 4. Backend: Unit-Tests schreiben
- [ ] 5. Frontend: Angular-Komponente erstellen
- [ ] 6. Frontend: Template (HTML) mit Accessibility
- [ ] 7. Frontend: SCSS (responsiv)
- [ ] 8. Frontend: Unit-Tests schreiben
- [ ] 9. CHANGELOG.md aktualisieren
- [ ] 10. Dokumentation aktualisieren
```

## Schritt 1–4: Backend

**Route** (`backend/src/routes/<feature>.routes.ts`):
```typescript
import { Router } from 'express';
import { FeatureController } from '../controllers/feature.controller';

const router = Router();
router.get('/', FeatureController.findAll);
router.post('/', FeatureController.create);
export default router;
```

**Controller** (`backend/src/controllers/<feature>.controller.ts`):
- Input validieren (zod/class-validator)
- Service aufrufen
- Korrekte HTTP-Statuscodes zurückgeben
- Fehler mit `next(err)` weiterleiten

**Service** (`backend/src/services/<feature>.service.ts`):
- Reine Business-Logik, kein Express-Kontext
- Alle Methoden explizit typisiert
- Fehlertypen definieren und werfen

**Tests** (`backend/src/<feature>.service.spec.ts`):
- AAA-Pattern (Arrange/Act/Assert)
- Alle Happy Paths und Fehlerfälle abdecken
- Mocks für externe Abhängigkeiten

## Schritt 5–8: Frontend

**Komponente erstellen**:
```bash
# In frontend/src/app/features/<feature>/
# Dateien: <feature>.component.ts, .html, .scss, .spec.ts
```

**Template-Pflichtpunkte** (Accessibility):
- Semantische HTML-Elemente (`<main>`, `<section>`, `<h1>`)
- Alle Formularfelder mit `<label for="...">` verknüpft
- Fehlermeldungen mit `aria-describedby` + `role="alert"`
- Buttons mit aussagekräftigem Text oder `aria-label`
- Fokus-Reihenfolge logisch

**SCSS-Pflichtpunkte** (Responsives Design):
```scss
// Mobile First: Basis-Styles für 360px
// Breakpoints:
@media (min-width: 768px) { /* Tablet */ }
@media (min-width: 1280px) { /* Desktop */ }
```

## Schritt 9: CHANGELOG.md

Eintrag unter `[Unreleased]` hinzufügen:
```markdown
### Added
- [Kurzbeschreibung des Features]
```
Für neue Features Minor-Version bumpen (0.x.0).

## Schritt 10: Dokumentation aktualisieren

Skill `update-docs` verwenden oder manuell:
- `docs/user/` → Schritt-für-Schritt-Anleitung für Benutzer
- `docs/technical/` → API-Endpunkt, Datenmodell, Komponentenbeschreibung

## Weitere Ressourcen

- DoD-Checkliste: `.cursor/rules/definition-of-done.mdc`
- Accessibility-Details: `.cursor/rules/accessibility-standards.mdc`
- Test-Konventionen: `.cursor/rules/testing-standards.mdc`
