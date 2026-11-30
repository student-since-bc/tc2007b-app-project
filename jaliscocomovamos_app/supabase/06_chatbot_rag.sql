-- ===========================================================================
-- Chatbot (RAG) · tablas y funciones
-- Correr UNA vez en Supabase → SQL Editor (pegar todo y dar "Run").
-- Todo es 100 % PostgreSQL + pgvector (incluido en el plan gratuito de Supabase).
--
-- Seguridad: las tablas tienen RLS activado y SIN políticas, así que solo la
-- Edge Function (service_role) puede leerlas. La app nunca toca estas tablas.
-- ===========================================================================

create extension if not exists vector with schema extensions;

-- ---------------------------------------------------------------------------
-- Base de conocimiento: un renglón = un "chunk" que el bot puede citar
-- ---------------------------------------------------------------------------
create table if not exists public.chatbot_chunks (
  id          text primary key,                 -- ej. 'app-donar', 'dato-Q_36'
  corpus      text not null default 'real',     -- 'real' | 'poisoned' (solo pruebas)
  tipo        text not null check (tipo in ('app', 'organizacion', 'dato')),
  titulo      text not null,
  contenido   text not null,
  embedding   extensions.vector(768) not null,
  fts         tsvector generated always as
              (to_tsvector('spanish', titulo || ' ' || contenido)) stored,
  actualizado timestamptz not null default now()
);

create index if not exists chatbot_chunks_embedding_idx
  on public.chatbot_chunks using hnsw (embedding extensions.vector_cosine_ops);
create index if not exists chatbot_chunks_fts_idx
  on public.chatbot_chunks using gin (fts);
create index if not exists chatbot_chunks_corpus_idx
  on public.chatbot_chunks (corpus);

alter table public.chatbot_chunks enable row level security;   -- sin políticas: solo service_role

-- ---------------------------------------------------------------------------
-- Búsqueda híbrida: vectores (significado) + texto completo (palabras exactas),
-- combinadas con Reciprocal Rank Fusion. Devuelve también la similitud coseno.
-- ---------------------------------------------------------------------------
create or replace function public.match_chunks(
  p_embedding extensions.vector(768),
  p_query     text,
  p_count     int  default 6,
  p_corpus    text default 'real'
)
returns table (id text, tipo text, titulo text, contenido text, similarity float)
language sql stable
set search_path = public, extensions
as $$
  with q as (
    -- OR en vez de AND: una pregunta coloquial rara vez contiene TODAS las palabras
    select nullif(replace(plainto_tsquery('spanish', p_query)::text, '&', '|'), '')::tsquery as tsq
  ),
  vec as (
    select c.id, row_number() over (order by c.embedding <=> p_embedding) as r
    from chatbot_chunks c
    where c.corpus = p_corpus
    order by c.embedding <=> p_embedding
    limit p_count * 3
  ),
  kw as (
    select c.id, row_number() over (order by ts_rank_cd(c.fts, q.tsq) desc) as r
    from chatbot_chunks c, q
    where c.corpus = p_corpus and q.tsq is not null and c.fts @@ q.tsq
    order by ts_rank_cd(c.fts, q.tsq) desc
    limit p_count * 3
  ),
  fused as (
    select id, coalesce(1.0 / (60 + vec.r), 0) + coalesce(1.0 / (60 + kw.r), 0) as score
    from vec full join kw using (id)
  )
  select c.id, c.tipo, c.titulo, c.contenido,
         (1 - (c.embedding <=> p_embedding))::float as similarity
  from fused f
  join chatbot_chunks c on c.id = f.id
  order by f.score desc
  limit p_count;
$$;

revoke execute on function public.match_chunks(extensions.vector, text, int, text)
  from public, anon, authenticated;
grant  execute on function public.match_chunks(extensions.vector, text, int, text)
  to service_role;

-- ---------------------------------------------------------------------------
-- Límite de uso (protege la cuota gratuita de Gemini y evita abuso)
-- ---------------------------------------------------------------------------
create table if not exists public.chatbot_uso (
  clave   text        not null,      -- 'ip:1.2.3.4' | 'user:<uuid>' | 'global'
  ventana timestamptz not null,      -- inicio del minuto / del día
  n       int         not null default 0,
  primary key (clave, ventana)
);
alter table public.chatbot_uso enable row level security;       -- sin políticas

-- true = permitido, false = se pasó del límite
create or replace function public.chatbot_limitar(p_clave text, p_ventana timestamptz, p_max int)
returns boolean
language plpgsql
set search_path = public
as $$
declare
  v_n int;
begin
  insert into chatbot_uso (clave, ventana, n) values (p_clave, p_ventana, 1)
  on conflict (clave, ventana) do update set n = chatbot_uso.n + 1
  returning n into v_n;

  if random() < 0.02 then   -- limpieza ocasional
    delete from chatbot_uso where ventana < now() - interval '2 days';
  end if;

  return v_n <= p_max;
end;
$$;

revoke execute on function public.chatbot_limitar(text, timestamptz, int)
  from public, anon, authenticated;
grant  execute on function public.chatbot_limitar(text, timestamptz, int)
  to service_role;
