-- KAVOD Control: banco de dados para Supabase (PostgreSQL)
-- Execute os arquivos no SQL Editor do Supabase, na ordem 001, 002, 003.
-- Pode ser executado de novo sem apagar dados.

-- 1. Quem faz parte da equipe
create table if not exists public.equipe (
  user_id uuid primary key references auth.users(id) on delete cascade,
  criado  timestamptz not null default now()
);

-- 2. Dados do sistema (uma única linha; "versao" evita que um aparelho sobrescreva o outro)
create table if not exists public.estado (
  id     int primary key check (id = 1),
  dados  jsonb  not null default '{}'::jsonb,
  versao bigint not null default 0
);

-- 3. Pedidos enviados pela tela do cliente
create table if not exists public.pedidos_online (
  id          bigint generated always as identity primary key,
  nome        text not null check (char_length(nome) between 2 and 80),
  fone        text not null check (char_length(fone) between 8 and 30),
  servico     text check (servico in ('Corte','Barba','Corte e barba')),
  corte_em    timestamp,            -- horário local da loja, sem fuso
  itens       jsonb not null default '{}'::jsonb
              check (jsonb_typeof(itens) = 'object' and char_length(itens::text) <= 2000),
  retirada_em timestamp,            -- horário local da loja, sem fuso
  status      text not null default 'novo' check (status in ('novo','aceito','recusado')),
  criado      timestamptz not null default now()
);
create index if not exists pedidos_online_status_idx on public.pedidos_online (status, criado);

-- 4. Segurança
create or replace function public.eh_equipe()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.equipe e where e.user_id = auth.uid());
$$;
revoke all on function public.eh_equipe() from public, anon;
grant execute on function public.eh_equipe() to authenticated;

alter table public.equipe         enable row level security;
alter table public.estado         enable row level security;
alter table public.pedidos_online enable row level security;

revoke all on public.equipe, public.estado, public.pedidos_online from anon, authenticated;
grant select, update on public.estado to authenticated;
grant select on public.pedidos_online to authenticated;
grant update (status) on public.pedidos_online to authenticated;
grant insert (nome, fone, servico, corte_em, itens, retirada_em)
  on public.pedidos_online to anon, authenticated;

drop policy if exists estado_ler on public.estado;
create policy estado_ler on public.estado
  for select to authenticated using (public.eh_equipe());
drop policy if exists estado_gravar on public.estado;
create policy estado_gravar on public.estado
  for update to authenticated using (public.eh_equipe()) with check (public.eh_equipe());

drop policy if exists pedidos_enviar on public.pedidos_online;
create policy pedidos_enviar on public.pedidos_online
  for insert to anon, authenticated with check (status = 'novo');
drop policy if exists pedidos_ler on public.pedidos_online;
create policy pedidos_ler on public.pedidos_online
  for select to authenticated using (public.eh_equipe());
drop policy if exists pedidos_responder on public.pedidos_online;
create policy pedidos_responder on public.pedidos_online
  for update to authenticated using (public.eh_equipe()) with check (public.eh_equipe());
