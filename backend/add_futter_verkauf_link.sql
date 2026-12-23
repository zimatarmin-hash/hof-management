-- Futtermittel-Verkauf <-> Finanzen: verknüpft den automatisch angelegten Eintrag in
-- "erntevermarktung" mit der Verkaufs-Buchung beim Futtermittel, damit beim Bearbeiten
-- oder Löschen der Buchung der Erlös mit nachgeführt wird.
-- Einmal im Supabase SQL Editor ausführen (kann gefahrlos wiederholt werden).

alter table public.erntevermarktung
  add column if not exists futtermittelbewegung_id uuid
  references public.futtermittel_bewegungen(id) on delete set null;

-- Kontrolle: sollte genau eine Zeile liefern
select column_name, data_type from information_schema.columns
where table_schema = 'public' and table_name = 'erntevermarktung' and column_name = 'futtermittelbewegung_id';
