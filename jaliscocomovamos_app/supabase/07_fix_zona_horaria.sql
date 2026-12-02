-- ===========================================================================
-- Arreglo: las fechas de las encuestas se evalúan en hora de México
-- Correr UNA vez en Supabase → SQL Editor (se puede volver a correr).
--
-- Problema: Supabase corre en UTC. Entre las 6 pm y la medianoche (hora de
-- Guadalajara) current_date ya es "mañana", así que el último día de una
-- encuesta la base respondía "La encuesta no está abierta" aunque la app la
-- mostrara como disponible (la app usa la fecha del teléfono).
-- ===========================================================================

create or replace function public.enviar_respuestas(p_encuesta_id uuid, p_respuestas jsonb)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_envio uuid;
begin
  if auth.uid() is null then
    raise exception 'Debes iniciar sesión para contestar';
  end if;

  if not exists (
    select 1 from encuestas
    where id = p_encuesta_id
      and estado = 'publicada'
      and (now() at time zone 'America/Mexico_City')::date between apertura and cierre
  ) then
    raise exception 'La encuesta no está abierta';
  end if;

  if not exists (
    select 1 from encuesta_grupos eg
    join grupo_miembros gm on gm.grupo_id = eg.grupo_id
    where eg.encuesta_id = p_encuesta_id and gm.user_id = auth.uid()
  ) then
    raise exception 'Esta encuesta no está asignada a tu grupo';
  end if;

  -- Todas las preguntas obligatorias tienen al menos un valor
  if exists (
    select 1 from preguntas p
    where p.encuesta_id = p_encuesta_id and p.obligatoria
      and not exists (
        select 1 from jsonb_array_elements(p_respuestas) x
        where (x->>'pregunta_id')::uuid = p.id
          and jsonb_array_length(x->'valores') > 0
      )
  ) then
    raise exception 'Faltan preguntas obligatorias';
  end if;

  -- Cada valor es válido para el tipo de su pregunta
  if exists (
    select 1
    from jsonb_array_elements(p_respuestas) x
    left join preguntas p
      on p.id = (x->>'pregunta_id')::uuid and p.encuesta_id = p_encuesta_id
    where p.id is null
       or (p.tipo <> 'opcion_multiple' and jsonb_array_length(x->'valores') > 1)
       or (p.tipo = 'opcion_multiple'
           and jsonb_array_length(x->'valores') > coalesce(p.max, 999))
       or exists (
         select 1 from jsonb_array_elements_text(x->'valores') v(val)
         where not coalesce(case p.tipo
           when 'opcion_unica'    then val = any(p.opciones)
           when 'opcion_multiple' then val = any(p.opciones)
           when 'si_no'           then val in ('Sí', 'No')
           when 'escala'  then case when val ~ '^[0-9]+$'
                                    then val::int between p.min and p.max end
           when 'numero'  then case when val ~ '^[0-9]+(\.[0-9]+)?$'
                                    then val::numeric between coalesce(p.min, val::numeric)
                                                          and coalesce(p.max, val::numeric) end
         end, false)
       )
  ) then
    raise exception 'Hay respuestas inválidas';
  end if;

  insert into participaciones (encuesta_id, user_id)
  values (p_encuesta_id, auth.uid())
  on conflict do nothing;
  if not found then
    raise exception 'Ya contestaste esta encuesta';
  end if;

  insert into envios (encuesta_id) values (p_encuesta_id) returning id into v_envio;

  insert into respuestas (envio_id, pregunta_id, valor)
  select v_envio, (x->>'pregunta_id')::uuid, val
  from jsonb_array_elements(p_respuestas) x
  cross join lateral jsonb_array_elements_text(x->'valores') v(val);
end;
$$;

-- Supabase ya lo da por defecto; se deja explícito para no depender de eso.
revoke execute on function public.enviar_respuestas(uuid, jsonb) from public, anon;
grant  execute on function public.enviar_respuestas(uuid, jsonb) to authenticated;
