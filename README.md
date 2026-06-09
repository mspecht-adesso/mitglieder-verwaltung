# Mitgliederverwaltung

Eine webbasierte Mitgliederverwaltungssoftware für Vereine.

## Funktionen (geplant)

- Mitgliederverwaltung (anlegen, bearbeiten, archivieren)
- Beitragsabrechnung und Zahlungsverfolgung
- Kommunikation (E-Mail an Mitgliedergruppen)
- Dokumentenverwaltung
- Berichte und Statistiken

## Tech-Stack

| Bereich | Technologie |
|---|---|
| Backend | Node.js 20+, TypeScript (strict), ExpressJS |
| Frontend | Angular 17+, Vite |
| Tests Backend | Jest |
| Tests Frontend | Jasmine/Karma, Playwright (E2E) |
| Datenbank | PostgreSQL (geplant) |

## Projektstruktur

```
mitglieder-verwaltung/
├── backend/          # Node.js + TypeScript + ExpressJS API
├── frontend/         # Angular + Vite SPA
├── docs/
│   ├── user/         # Benutzerdokumentation (HTML)
│   └── technical/    # Technische Dokumentation (HTML)
├── .cursor/          # Cursor AI Infrastruktur (Rules, Hooks, Skills)
├── CHANGELOG.md
└── README.md
```

## Lokale Entwicklung

### Voraussetzungen

- Node.js >= 20
- npm >= 10

### Backend starten

```bash
cd backend
npm install
npm run dev
```

API läuft unter: `http://localhost:3000`

### Frontend starten

```bash
cd frontend
npm install
npm run dev
```

App läuft unter: `http://localhost:4200`

### Tests ausführen

```bash
# Backend
cd backend && npm test

# Frontend
cd frontend && npm test

# E2E
cd frontend && npm run e2e
```

## Dokumentation

- [Benutzerdokumentation](docs/user/index.html)
- [Technische Dokumentation](docs/technical/index.html)

## Version

Aktuelle Version: **0.0.0** — siehe [CHANGELOG.md](CHANGELOG.md)

## Qualitätsstandards

- TypeScript strict mode
- Test-Coverage ≥ 80 %
- WCAG 2.1 AA Barrierefreiheit
- Responsives Design (Mobile, Tablet, Desktop)
- Definition of Done wird bei jedem Feature eingehalten

## Lizenz

Privates Projekt – alle Rechte vorbehalten.
