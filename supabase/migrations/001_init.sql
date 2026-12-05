-- CampoServ v1.0 — esquema inicial
-- Zona horaria operativa: America/Chihuahua

create extension if not exists "pgcrypto";

-- Perfiles (1:1 con auth.users)
create table public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null,
  email text not null,
  rol text not null check (rol in ('coordinador', 'tecnico')),
  created_at timestamptz not null default now()
);

-- Plantas
create table public.plantas (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  cliente text not null,
  correo_contacto text not null,
  direccion text not null,
  latitud double precision,
  longitud double precision,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Órdenes de servicio
create table public.ordenes (
  id uuid primary key default gen_random_uuid(),
  folio text not null unique,
  planta_id uuid not null references public.plantas (id) on delete restrict,
  tecnico_id uuid not null references public.perfiles (id) on delete restrict,
  descripcion text not null,
  fecha_programada date not null,
  estado text not null default 'ASIGNADA'
    check (estado in ('ASIGNADA', 'EN_SITIO', 'COMPLETADA', 'CANCELADA')),
  temp_max double precision,
  temp_min double precision,
  prob_lluvia double precision,
  clima_disponible boolean not null default false,
  hora_llegada timestamptz,
  lat_llegada double precision,
  lng_llegada double precision,
  hora_cierre timestamptz,
  notas text,
  reporte_enviado_at timestamptz,
  motivo_cancelacion text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index ordenes_estado_idx on public.ordenes (estado);
create index ordenes_tecnico_idx on public.ordenes (tecnico_id);
create index ordenes_fecha_idx on public.ordenes (fecha_programada);

-- Evidencias fotográficas
create table public.evidencias (
  id uuid primary key default gen_random_uuid(),
  orden_id uuid not null references public.ordenes (id) on delete cascade,
  etiqueta text not null check (etiqueta in ('Antes', 'Después')),
  storage_path text not null,
  created_at timestamptz not null default now()
);

create index evidencias_orden_idx on public.evidencias (orden_id);

-- Folio automático CS-YYYYMMDD-####
create or replace function public.generar_folio()
returns text
language plpgsql
as $$
declare
  hoy text := to_char((now() at time zone 'America/Chihuahua')::date, 'YYYYMMDD');
  seq int;
begin
  select count(*)::int + 1 into seq
  from public.ordenes
  where folio like 'CS-' || hoy || '-%';
  return 'CS-' || hoy || '-' || lpad(seq::text, 4, '0');
end;
$$;

create or replace function public.set_orden_folio()
returns trigger
language plpgsql
as $$
begin
  if new.folio is null or new.folio = '' then
    new.folio := public.generar_folio();
  end if;
  new.updated_at := now();
  return new;
end;
$$;

create trigger trg_orden_folio
before insert on public.ordenes
for each row execute function public.set_orden_folio();

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger trg_plantas_updated
before update on public.plantas
for each row execute function public.touch_updated_at();

create trigger trg_ordenes_updated
before update on public.ordenes
for each row execute function public.touch_updated_at();

-- Perfil automático al registrar (rol por defecto tecnico; el coordinador se asigna en DB)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.perfiles (id, nombre, email, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'nombre', split_part(new.email, '@', 1)),
    new.email,
    coalesce(new.raw_user_meta_data->>'rol', 'tecnico')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Helpers RLS
create or replace function public.mi_rol()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select rol from public.perfiles where id = auth.uid();
$$;

create or replace function public.es_coordinador()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.perfiles where id = auth.uid() and rol = 'coordinador'
  );
$$;

-- RLS
alter table public.perfiles enable row level security;
alter table public.plantas enable row level security;
alter table public.ordenes enable row level security;
alter table public.evidencias enable row level security;

-- Perfiles
create policy "Ver propio perfil o todos si coordinador"
  on public.perfiles for select
  using (id = auth.uid() or public.es_coordinador());

create policy "Actualizar propio perfil"
  on public.perfiles for update
  using (id = auth.uid())
  with check (id = auth.uid());

-- Plantas: coordinador todo; técnico solo plantas de sus órdenes
create policy "Coordinador lee plantas"
  on public.plantas for select
  using (
    public.es_coordinador()
    or exists (
      select 1 from public.ordenes o
      where o.planta_id = plantas.id and o.tecnico_id = auth.uid()
    )
  );

create policy "Coordinador inserta plantas"
  on public.plantas for insert
  with check (public.es_coordinador());

create policy "Coordinador actualiza plantas"
  on public.plantas for update
  using (public.es_coordinador())
  with check (public.es_coordinador());

create policy "Coordinador borra plantas"
  on public.plantas for delete
  using (public.es_coordinador());

-- Órdenes
create policy "Coordinador lee todas las órdenes; técnico solo las suyas"
  on public.ordenes for select
  using (public.es_coordinador() or tecnico_id = auth.uid());

create policy "Coordinador crea órdenes"
  on public.ordenes for insert
  with check (public.es_coordinador());

create policy "Coordinador actualiza cualquier orden"
  on public.ordenes for update
  using (public.es_coordinador())
  with check (public.es_coordinador());

create policy "Técnico actualiza solo sus órdenes abiertas"
  on public.ordenes for update
  using (
    tecnico_id = auth.uid()
    and estado in ('ASIGNADA', 'EN_SITIO')
  )
  with check (tecnico_id = auth.uid());

-- Evidencias
create policy "Ver evidencias según acceso a la orden"
  on public.evidencias for select
  using (
    exists (
      select 1 from public.ordenes o
      where o.id = evidencias.orden_id
        and (public.es_coordinador() or o.tecnico_id = auth.uid())
    )
  );

create policy "Técnico inserta evidencias de sus órdenes EN_SITIO"
  on public.evidencias for insert
  with check (
    exists (
      select 1 from public.ordenes o
      where o.id = evidencias.orden_id
        and o.tecnico_id = auth.uid()
        and o.estado = 'EN_SITIO'
    )
  );

create policy "Coordinador inserta evidencias"
  on public.evidencias for insert
  with check (public.es_coordinador());

-- Storage bucket evidencias
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'evidencias',
  'evidencias',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

create policy "Lectura pública evidencias"
  on storage.objects for select
  using (bucket_id = 'evidencias');

create policy "Técnicos suben evidencias"
  on storage.objects for insert
  with check (
    bucket_id = 'evidencias'
    and auth.role() = 'authenticated'
    and public.mi_rol() in ('tecnico', 'coordinador')
  );

create policy "Técnicos actualizan sus archivos"
  on storage.objects for update
  using (
    bucket_id = 'evidencias'
    and auth.role() = 'authenticated'
  );

-- Realtime
alter publication supabase_realtime add table public.ordenes;

-- La API de Supabase entra como anon o authenticated. Sin estos GRANT el panel recibe 42501.
grant usage on schema public to anon, authenticated, service_role;
grant select, insert, update, delete on all tables in schema public to anon, authenticated, service_role;
grant usage, select on all sequences in schema public to anon, authenticated, service_role;
grant execute on all functions in schema public to anon, authenticated, service_role;
