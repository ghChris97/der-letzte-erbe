# Supabase (Projekt der-letzte-erbe)

- `01_rpc_teamcode.sql`: Funktionen `get_game`, `game_exists`, `create_game`, `save_game`, `get_team_photo`, `save_team_photo`, `check_admin`. Additiv.
- `02_lockdown.sql`: sperrt die Tabellen für Besucher. Erst anwenden, wenn die neue App (Teamcodes, RPC) live ist.
- Spielleitungs-PIN ändern: `insert into app_secrets(key,value) values ('admin_pin', extensions.crypt('NEUE-PIN', extensions.gen_salt('bf'))) on conflict (key) do update set value = excluded.value;`
- Neue Stände melden sich per Realtime-Broadcast (Kanal `team-<code>`), zusätzlich fragt jedes Handy alle 20 s nach.
