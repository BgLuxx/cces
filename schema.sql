-- =========================================================
-- CCES · Sistema logístico de custos de embalagem
-- Rode este arquivo inteiro no Supabase > SQL Editor > New query > Run
-- Pode rodar mais de uma vez sem problema.
-- =========================================================

-- 1) Fontes de compra de embalagens (aba "Embalagens")
create table if not exists public.embalagens (
  id           uuid primary key default gen_random_uuid(),
  nome         text not null check (length(trim(nome)) > 0),
  categoria    text not null,
  data_compra  date,
  unidade      text not null check (unidade in ('m','un')),
  pacote       text not null default 'rolo',
  qtd          numeric not null check (qtd > 0),
  conteudo     numeric not null check (conteudo > 0),
  valor        numeric not null check (valor >= 0),
  frete_tipo   text not null check (frete_tipo in ('gratis','pago')),
  frete        numeric not null default 0 check (frete >= 0),
  origem       text not null check (origem in ('ml','shopee','site','forn')),
  link         text not null default '',
  fornecedor   text not null default '',
  contato      text not null default '',
  obs          text not null default '',
  foto_url     text not null default '',
  criado_em    timestamptz not null default now(),
  criado_por   uuid default auth.uid(),
  -- origem nunca vazia: link para marketplace/site, nome para fornecedor
  constraint origem_preenchida check (
    (origem = 'forn' and length(trim(fornecedor)) > 1) or
    (origem <> 'forn' and link like 'https://%')
  )
);

-- 2) Produtos / fichas de envio (aba "Custo por SKU")
create table if not exists public.produtos (
  id               uuid primary key default gen_random_uuid(),
  sku              text not null check (length(trim(sku)) > 0),
  descricao        text not null default '',
  foto_url         text not null default '',
  custo_produto    numeric not null default 0,
  itens            jsonb not null default '[]'::jsonb,
  custo_embalagem  numeric not null default 0,
  total            numeric not null default 0,
  recalculado_em   timestamptz,
  historico        jsonb not null default '[]'::jsonb,
  criado_em        timestamptz not null default now(),
  criado_por       uuid default auth.uid()
);
create unique index if not exists produtos_sku_unico on public.produtos (lower(sku));

-- 3) Categorias criadas pelos usuários (as padrão já vêm no site)
create table if not exists public.categorias (
  nome       text primary key,
  criado_em  timestamptz not null default now()
);

-- 4) Segurança: só quem está logado lê e grava
alter table public.embalagens enable row level security;
alter table public.produtos   enable row level security;
alter table public.categorias enable row level security;

drop policy if exists "logados podem tudo" on public.embalagens;
drop policy if exists "logados podem tudo" on public.produtos;
drop policy if exists "logados podem tudo" on public.categorias;
create policy "logados podem tudo" on public.embalagens for all to authenticated using (true) with check (true);
create policy "logados podem tudo" on public.produtos   for all to authenticated using (true) with check (true);
create policy "logados podem tudo" on public.categorias for all to authenticated using (true) with check (true);

-- 5) Fotos (bucket "fotos": leitura pública pelo link, envio só logado)
insert into storage.buckets (id, name, public)
values ('fotos', 'fotos', true)
on conflict (id) do nothing;

drop policy if exists "fotos: logados enviam"  on storage.objects;
drop policy if exists "fotos: logados alteram" on storage.objects;
drop policy if exists "fotos: logados apagam"  on storage.objects;
create policy "fotos: logados enviam"  on storage.objects for insert to authenticated with check (bucket_id = 'fotos');
create policy "fotos: logados alteram" on storage.objects for update to authenticated using (bucket_id = 'fotos');
create policy "fotos: logados apagam"  on storage.objects for delete to authenticated using (bucket_id = 'fotos');

-- 6) Atualização em tempo real entre os usuários
do $$
begin
  begin alter publication supabase_realtime add table public.embalagens; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.produtos;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.categorias; exception when duplicate_object then null; end;
end $$;
