-- Schritt 1b (erst zusammen mit dem Deploy der neuen App): Tabellen für Besucher sperren.
-- Danach kann niemand mehr alle Teams auflisten oder fremde Spielstände direkt ändern.
drop policy if exists "games insert" on public.games;
drop policy if exists "games read" on public.games;
drop policy if exists "photos update" on public.team_photos;
drop policy if exists "photos insert" on public.team_photos;
drop policy if exists "photos read" on public.team_photos;
revoke all on public.games, public.team_photos from anon, authenticated;
alter publication supabase_realtime drop table public.games;
