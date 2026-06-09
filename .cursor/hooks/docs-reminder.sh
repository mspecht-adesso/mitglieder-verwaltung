#!/bin/bash
# Liest die Tool-Ausgabe aus stdin und prüft, ob eine Quellcode-Datei bearbeitet wurde.
# Gibt einen Hinweis zurück, die Dokumentation zu prüfen.

input=$(cat)

# Geänderte Datei aus dem Hook-Input extrahieren
file_path=$(echo "$input" | grep -o '"path":"[^"]*"' | head -1 | cut -d'"' -f4)

# Nur bei Quellcode-Dateien in backend/ oder frontend/src/ reagieren
if echo "$file_path" | grep -qE '^(backend/|frontend/src/)'; then
  echo '{
    "additional_context": "⚠️  Dokumentationserinnerung: Du hast eine Quellcode-Datei geändert. Prüfe nach Abschluss des Features:\n- docs/user/ → Benutzerdokumentation aktualisiert?\n- docs/technical/ → Technische Dokumentation aktualisiert?\n- CHANGELOG.md → Eintrag unter [Unreleased] vorhanden?\nDies ist Teil der Definition of Done."
  }'
  exit 0
fi

echo '{}'
exit 0
