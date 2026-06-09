---
name: git-workflow
description: Definiert die Git-Branching-Strategie, Conventional-Commits-Format und Pull-Request-Prozess für die Mitgliederverwaltung. Verwenden wenn ein neuer Branch angelegt werden soll, eine Commit-Nachricht formuliert werden soll, ein Pull Request erstellt wird oder der Git-Workflow unklar ist.
disable-model-invocation: true
---

# Git-Workflow

## Branch-Strategie

```
main          ← Stabile, produktionsreife Versionen (nur via PR)
develop       ← Integrationsbranch für fertige Features
feature/*     ← Neue Features (von develop abzweigen)
fix/*         ← Bugfixes (von develop oder main abzweigen)
release/*     ← Release-Vorbereitung (von develop abzweigen)
```

```bash
# Neues Feature starten
git checkout develop
git pull
git checkout -b feature/mitglied-anlegen

# Fix starten
git checkout -b fix/email-validierung
```

## Conventional Commits

Format: `<type>(<scope>): <beschreibung>`

| Type | Wann |
|---|---|
| `feat` | Neues Feature |
| `fix` | Bugfix |
| `docs` | Nur Dokumentation |
| `style` | Formatierung, kein Logikwechsel |
| `refactor` | Umbau ohne neues Feature/Fix |
| `test` | Tests hinzufügen oder anpassen |
| `chore` | Build, Abhängigkeiten, Konfiguration |
| `perf` | Performance-Verbesserung |

**Scopes für dieses Projekt**: `backend`, `frontend`, `db`, `auth`, `members`, `docs`, `config`

```bash
# Beispiele
git commit -m "feat(members): Mitglied-Liste mit Suchfunktion implementieren"
git commit -m "fix(auth): JWT-Ablauf korrekt abfangen"
git commit -m "docs: API-Referenz für /api/v1/members ergänzen"
git commit -m "test(members): Unit-Tests für MemberService erweitern"
git commit -m "chore: Prisma auf 6.x aktualisieren"

# Breaking Change
git commit -m "feat(api)!: Member-ID von int auf cuid umstellen

BREAKING CHANGE: Alle bestehenden IDs sind ungültig."
```

## Commit-Checkliste vor dem Push

```
- [ ] Alle Tests grün: npm test
- [ ] Kein Linter-Fehler: npm run lint
- [ ] Commit-Nachricht folgt Conventional Commits
- [ ] CHANGELOG.md unter [Unreleased] ergänzt
```

## Pull Request erstellen

```bash
git push -u origin feature/mitglied-anlegen
gh pr create \
  --base develop \
  --title "feat(members): Mitglied-Liste mit Suchfunktion" \
  --body "$(cat <<'EOF'
## Was wurde geändert?
- ...

## Checklist (Definition of Done)
- [ ] Tests grün (Coverage ≥ 80 %)
- [ ] CHANGELOG.md aktualisiert
- [ ] docs/user/ aktualisiert
- [ ] docs/technical/ aktualisiert
- [ ] Barrierefreiheit (WCAG 2.1 AA) geprüft
- [ ] Responsives Design verifiziert
- [ ] Keine Linter-Fehler
EOF
)"
```

## Release-Branch zusammenführen

```bash
# Release vorbereiten
git checkout -b release/0.1.0 develop
# Skill 'release' ausführen: CHANGELOG.md, package.json, Docs aktualisieren
git commit -m "chore: release v0.1.0"

# In main und develop mergen
git checkout main && git merge --no-ff release/0.1.0
git tag v0.1.0
git checkout develop && git merge --no-ff release/0.1.0
git branch -d release/0.1.0
git push origin main develop --tags
```

## .gitignore (Basis)

```
node_modules/
dist/
.env
.env.local
coverage/
*.log
.DS_Store
```
