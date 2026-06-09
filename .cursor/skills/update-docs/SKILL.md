---
name: update-docs
description: Anleitung zum Aktualisieren der HTML-Projektdokumentation in docs/user/ und docs/technical/. Deckt Struktur, Templates, Verlinkung und Mindestinhalte beider Dokumentationstypen ab. Verwenden wenn die Dokumentation aktualisiert werden soll, neue HTML-Seiten hinzugefügt werden sollen oder wenn gefragt wird, wie ein API-Endpunkt oder eine Komponente zu dokumentieren ist.
disable-model-invocation: true
---

# Dokumentation aktualisieren

## Wann welche Dokumentation

| Änderung | docs/user/ | docs/technical/ |
|---|---|---|
| Neue Funktion für Benutzer | ✅ | ✅ |
| Neue API-Route | — | ✅ |
| Neues Datenmodell | — | ✅ |
| UI-Änderung | ✅ | — |
| Neuer Service/Komponente | — | ✅ |
| Konfigurationsänderung | — | ✅ |

## Template: Neue Seite

```html
<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>[Seitentitel] – Mitgliederverwaltung</title>
  <link rel="stylesheet" href="../assets/style.css" />
</head>
<body>
  <header>
    <nav aria-label="Hauptnavigation">
      <a href="index.html">Übersicht</a>
      <!-- weitere Links -->
    </nav>
  </header>
  <main>
    <h1>[Seitentitel]</h1>
    <!-- Inhalt -->
  </main>
  <footer>
    <p>Mitgliederverwaltung – Version [x.y.z]</p>
  </footer>
</body>
</html>
```

## Benutzerdokumentation (docs/user/)

Zielgruppe: Vereinsadministratoren ohne technischen Hintergrund.

Struktur einer Anleitungsseite:
1. **Überschrift** (h1): Was wird beschrieben?
2. **Kurze Einleitung**: Was kann der Benutzer hier tun?
3. **Schritt-für-Schritt-Anleitung** (geordnete Liste `<ol>`)
4. **Hinweise** (optional): `<aside>` für Tipps und Warnungen
5. **Verwandte Themen**: Links zu anderen Seiten

## Technische Dokumentation (docs/technical/)

### API-Endpunkt dokumentieren

```html
<section id="members-get">
  <h2>GET /api/members</h2>
  <p>Gibt alle Mitglieder zurück.</p>
  <h3>Query-Parameter</h3>
  <dl>
    <dt>search</dt><dd>Freitextsuche (optional)</dd>
  </dl>
  <h3>Response 200</h3>
  <pre><code>{ "data": [{ "id": "...", "name": "..." }] }</code></pre>
  <h3>Fehler</h3>
  <p>401 Unauthorized, 500 Internal Server Error</p>
</section>
```

### Komponente dokumentieren

- Selektor, Inputs, Outputs
- Accessibility-Hinweise
- Verwendungsbeispiel

## Navigation aktualisieren

In jeder `index.html` die Navigation ergänzen, wenn neue Seiten hinzukommen:
```html
<nav aria-label="Dokumentationsnavigation">
  <ul>
    <li><a href="erste-schritte.html">Erste Schritte</a></li>
    <li><a href="mitglieder.html">Mitglieder verwalten</a></li>
  </ul>
</nav>
```

## Weitere Ressourcen

- Dokumentationsregeln: `.cursor/rules/documentation-maintenance.mdc`
- Release-Workflow: `.cursor/skills/release/SKILL.md`
