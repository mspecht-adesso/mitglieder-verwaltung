---
name: release
description: Workflow für das Erstellen eines neuen Releases der Mitgliederverwaltung nach SemVer. Aktualisiert CHANGELOG.md, erstellt einen Git-Tag und aktualisiert die Versionsnummer in der Dokumentation. Verwenden wenn ein Release erstellt werden soll, eine neue Version veröffentlicht werden soll oder wenn gefragt wird, wie die Versionsnummer zu bumpen ist.
disable-model-invocation: true
---

# Release erstellen

## Checkliste

```
- [ ] 1. Alle [Unreleased]-Änderungen prüfen
- [ ] 2. Version nach SemVer bestimmen
- [ ] 3. CHANGELOG.md aktualisieren
- [ ] 4. package.json-Versionen anpassen
- [ ] 5. Dokumentation mit neuer Version aktualisieren
- [ ] 6. Git-Tag erstellen
```

## Schritt 1: Unreleased-Änderungen prüfen

```bash
# Prüfen, was in [Unreleased] steht
cat CHANGELOG.md
```

Wenn keine Änderungen vorhanden → kein Release nötig.

## Schritt 2: Version bestimmen

| Änderungstyp | Aktion |
|---|---|
| Nur Bugfixes, Docs, Tippfehler | Patch: 0.0.**x** |
| Neue Features, neue Komponenten | Minor: 0.**x**.0 |
| Breaking Change (API, Datenmodell) | Major: **x**.0.0 |

Startversion: **0.0.0**. Während < 1.0.0: Minor für Features, Patch für Fixes.

## Schritt 3: CHANGELOG.md aktualisieren

```markdown
<!-- VORHER -->
## [Unreleased]
### Added
- Mitgliederliste mit Filterfunktion

## [0.0.0] - 2026-06-09

<!-- NACHHER -->
## [Unreleased]

## [0.1.0] - 2026-06-10
### Added
- Mitgliederliste mit Filterfunktion

## [0.0.0] - 2026-06-09
```

## Schritt 4: Versionen anpassen

```bash
# Backend
sed -i '' 's/"version": ".*"/"version": "x.y.z"/' backend/package.json

# Frontend
sed -i '' 's/"version": ".*"/"version": "x.y.z"/' frontend/package.json
```

## Schritt 5: Dokumentation aktualisieren

In `docs/user/index.html` und `docs/technical/index.html`:
- Versionsnummer im `<title>` und in der Navigation aktualisieren
- Release-Datum eintragen
- Neue Features/Änderungen dokumentieren

## Schritt 6: Git-Tag

```bash
git add CHANGELOG.md backend/package.json frontend/package.json docs/
git commit -m "chore: release v0.1.0"
git tag v0.1.0
git push && git push --tags
```

## Weitere Ressourcen

- Versionierungsregeln: `.cursor/rules/changelog-versioning.mdc`
- Dokumentationspflege: `.cursor/rules/documentation-maintenance.mdc`
