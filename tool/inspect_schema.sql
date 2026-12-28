-- Describes the live database so it can be compared with supabase/migrations.
-- READ ONLY: a single select that changes nothing and reads no user data.
-- Paste it in the Supabase SQL Editor and save the one result cell as
-- supabase-inspection.json (ignored by Git) in the project folder.
with ours as (
  select c.oid, c.relname, c.relrowsecurity, c.relacl, c.relowner
  from pg_class c
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
),
funcs as (
  select p.oid, n.nspname || '.' || p.proname || '('
      || pg_get_function_identity_arguments(p.oid) || ')' as name,
    md5(regexp_replace(p.prosrc, '\s+', ' ', 'g')) as body,
    p.prosecdef, p.proacl, p.proowner
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private')
)
select jsonb_build_object(
  'postgres', current_setting('server_version'),
  'has_migration_history',
    to_regclass('supabase_migrations.schema_migrations') is not null,
  'enums', (select jsonb_object_agg(typname, vals) from (
    select t.typname, jsonb_agg(e.enumlabel order by e.enumsortorder) as vals
    from pg_type t join pg_enum e on e.enumtypid = t.oid
    where t.typnamespace = 'public'::regnamespace group by t.typname) x),
  'columns', (select jsonb_object_agg(o.relname || '.' || a.attname,
      format_type(a.atttypid, a.atttypmod)
      || case when a.attnotnull then ' not null' else '' end
      || coalesce(' default ' || pg_get_expr(d.adbin, d.adrelid), ''))
    from ours o join pg_attribute a on a.attrelid = o.oid
    left join pg_attrdef d on d.adrelid = o.oid and d.adnum = a.attnum
    where a.attnum > 0 and not a.attisdropped),
  'constraints', (select jsonb_object_agg(o.relname || '.' || c.conname,
      pg_get_constraintdef(c.oid))
    from ours o join pg_constraint c on c.conrelid = o.oid
    where c.contype <> 'n'),
  'indexes', (select jsonb_object_agg(indexname, indexdef)
    from pg_indexes where schemaname = 'public'),
  'rls', (select jsonb_object_agg(relname, relrowsecurity) from ours),
  'policies', (select jsonb_object_agg(
      schemaname || '.' || tablename || ': ' || policyname,
      jsonb_build_object('for', cmd, 'to', to_jsonb(roles::text[]),
        'kind', permissive, 'using', qual, 'check', with_check))
    from pg_policies where schemaname in ('public', 'storage')),
  'table_grants', (select jsonb_object_agg(k, v) from (
    select o.relname || ' -> ' || a.grantee::regrole::text as k,
      jsonb_agg(a.privilege_type order by a.privilege_type) as v
    from ours o, aclexplode(o.relacl) a
    where a.grantee::regrole::text in ('anon', 'authenticated')
    group by 1) x),
  'column_grants', (select jsonb_object_agg(k, v) from (
    select o.relname || '.' || c.attname || ' -> '
        || a.grantee::regrole::text as k,
      jsonb_agg(a.privilege_type order by a.privilege_type) as v
    from ours o join pg_attribute c on c.attrelid = o.oid,
      aclexplode(c.attacl) a
    where a.grantee::regrole::text in ('anon', 'authenticated')
    group by 1) x),
  'functions', (select jsonb_object_agg(name, jsonb_build_object(
      'body', body, 'security_definer', prosecdef,
      'anon', has_function_privilege('anon', oid, 'execute'),
      'authenticated', has_function_privilege('authenticated', oid, 'execute')))
    from funcs),
  'triggers', (select jsonb_object_agg(
      t.tgrelid::regclass::text || ': ' || t.tgname, pg_get_triggerdef(t.oid))
    from pg_trigger t join pg_class c on c.oid = t.tgrelid
    where not t.tgisinternal and (c.relnamespace = 'public'::regnamespace
      or t.tgrelid = 'auth.users'::regclass)),
  'buckets', (select jsonb_object_agg(id, jsonb_build_object('public', public,
      'limit', file_size_limit, 'types', to_jsonb(allowed_mime_types)))
    from storage.buckets),
  'realtime', (select jsonb_agg(schemaname || '.' || tablename
      order by schemaname, tablename)
    from pg_publication_tables where pubname = 'supabase_realtime')
) as inspection;
