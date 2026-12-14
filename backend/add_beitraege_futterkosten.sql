-- ============================================================================
-- 1) FUTTERMITTEL-ZUKAUF MIT KOSTEN
--    Ein Zukauf ist eine Futtermittel-Bewegung "Zugang (Zukauf)" mit Menge UND Betrag
--    (plus optional Beleg). Die Kosten erscheinen in den Finanzen als eigener Balken
--    "Futtermittelkosten" und werden keinem einzelnen Tier zugerechnet.
-- ============================================================================
alter table public.futtermittel_bewegungen add column if not exists betrag numeric;
alter table public.futtermittel_bewegungen add column if not exists beleg_url text;

-- ============================================================================
-- 2) BEITRÄGE & FÖRDERUNGEN (Grünlandbeitrag, Betriebsprämie ...) - allgemeine
--    Einnahmen des Betriebs. Beiträge für bestimmte Tiere stehen weiterhin bei den
--    Tiererlösen (Art "Beitrag") und zählen im Finanzen-Balken "Beiträge" mit.
-- ============================================================================
create table if not exists public.beitraege (
  id uuid primary key default gen_random_uuid(),
  datum date, kategorie text, betrag numeric, beschreibung text,
  erfasst_von text, erfasst_am timestamptz default now()
);

-- Zugriff wie bei allen anderen Tabellen: lesen/schreiben nur aktive Nutzer, löschen nur Admins
alter table public.beitraege enable row level security;
drop policy if exists "select_active" on public.beitraege;
drop policy if exists "insert_active" on public.beitraege;
drop policy if exists "update_active" on public.beitraege;
drop policy if exists "delete_admin" on public.beitraege;
create policy "select_active" on public.beitraege for select using (public.is_active_user());
create policy "insert_active" on public.beitraege for insert with check (public.is_active_user());
create policy "update_active" on public.beitraege for update using (public.is_active_user()) with check (public.is_active_user());
create policy "delete_admin" on public.beitraege for delete using (public.is_admin());

-- Kontrolle: beide Abfragen sollten Ergebnisse liefern
select column_name from information_schema.columns where table_name = 'futtermittel_bewegungen' and column_name in ('betrag', 'beleg_url');
select policyname from pg_policies where tablename = 'beitraege';
