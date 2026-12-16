# Der letzte Erbe – Akte 1475

Weihnachtlicher Krimi-Stadtrundgang durch Landshut. Die Spieler ermitteln mit „Falkenrieds Handy“, einer Web-App im Stil eines Smartphones, an acht Stationen der Altstadt.

**Live:** https://der-letzte-erbe.netlify.app (jede Gruppe bekommt beim Start einen eigenen Teamcode, Beitritt per QR-Code oder `?team=code`)

## Aufbau

| Pfad | Inhalt |
|---|---|
| `src/index.html` | Die komplette App (HTML, CSS, JS in einer Datei) |
| `src/img/` | Bilder: Porträts, Tatort, Hintergrund, Platzhalter-Motive, App-Icons, QR-Code |
| `src/audio/` | Stimmen (MP3) und `cues.json` mit Satz-Zeitmarken |
| `src/sw.js` | Service Worker (Installation, Offline-Cache) |
| `build.py` | Baut `dist/` für Netlify (Head, Manifest, Vollbild auf dem Handy) |
| `docs/` | Spielkonzept und Druckvorlagen |
| `tools/` | Skripte für Stimmen (Microsoft-Neuralstimmen) und Bilder (xAI) |

## Bauen und deployen

```bash
python3 build.py              # erzeugt dist/
npx netlify deploy --prod --dir dist
```

## Gemeinsamer Spielstand

Supabase-Projekt `der-letzte-erbe`. Gelesen und geschrieben wird nur über Funktionen mit Teamcode (`get_game`, `create_game`, `save_game` …, siehe `supabase/`). Neue Stände melden sich per Realtime-Broadcast, zusätzlich fragt jedes Handy alle 20 s nach. Ohne Verbindung läuft die App allein auf dem Gerät.

## Spielleitung

Fünfmal auf die Uhrzeit oben links tippen, PIN (liegt nur gehasht in Supabase, siehe `supabase/README.md`): Ereignisse auslösen, Stationen springen, Druckvorlagen, Spielstand zurücksetzen.

## Vor Ort gemessen

Heiliggeistkirche: vier Eckpunkte in `CHURCH` (Rundgang, Ring aus zwölf Wegstücken, elf davon nötig). Mit „Standortprüfung: aus“ im Spielleiter-Menü lässt sich der Rundgang auf diesem Handy von Hand freigeben.
