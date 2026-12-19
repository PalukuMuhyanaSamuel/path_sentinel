-- PathSentinel : table des signatures (à exécuter dans Supabase > SQL Editor)

-- 1. Contrôle de l'arborescence : minuscules, sans espaces autour des noms,
--    sans nom vide, triée par ordre d'octets, séparateur |&|
create function public.tree_is_normalized(t text)
returns boolean
language sql
immutable
as $$
  select
    t <> ''
    and t = lower(t)
    and not exists (
      select 1 from unnest(string_to_array(t, '|&|')) as p
      where p = '' or p <> btrim(p)
    )
    and t = (
      select string_agg(p, '|&|' order by p collate "C")
      from unnest(string_to_array(t, '|&|')) as p
    );
$$;

-- 2. La table
create or replace table public.vulnerability_signatures (
  id              bigint generated always as identity primary key,
  software        text not null check (btrim(software) <> ''),
  severity        text not null check (severity in ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW')),
  cve             text not null check (cve ~ '^CVE-[0-9]{4}-[0-9]{4,}$'),
  description     text not null,
  remediation     text not null,
  normalized_tree text not null check (public.tree_is_normalized(normalized_tree)),

  -- Calculé par la base : impossible de saisir un hash qui ne correspond pas à l'arborescence.
  structure_hash  text generated always as
                    (encode(extensions.digest(normalized_tree, 'sha256'), 'hex')) stored,

  is_active       boolean not null default true,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),

  unique (structure_hash)
);

-- 3. Sécurité : l'application (clé publishable) ne peut que LIRE les signatures actives.
--    Aucune règle d'écriture : seules les personnes connectées au tableau de bord Supabase modifient la table.
alter table public.vulnerability_signatures enable row level security;

create policy "lecture seule des signatures actives"
  on public.vulnerability_signatures
  for select
  to anon
  using (is_active);

-- 4. Données de test (CVE fictives en 2099)
insert into public.vulnerability_signatures
  (software, severity, cve, description, remediation, normalized_tree)
values
  ('Lecteur multimédia (test) 3.0.18', 'CRITICAL', 'CVE-2099-00001',
   'Description fictive de la vulnérabilité.',
   'Mettre à jour vers une version corrigée.',
   'locale|&|lua|&|plugins|&|skins'),
  ('Serveur web (test) 2.4.54', 'HIGH', 'CVE-2099-00002',
   'Description fictive de la vulnérabilité.',
   'Mettre à jour vers une version corrigée.',
   'bin|&|conf|&|logs|&|modules');

-- Vérification : le hash est calculé tout seul
-- select software, normalized_tree, structure_hash from public.vulnerability_signatures;