-- KAVOD Control: dados que a tela do cliente pode ver. Execute depois do 001.
-- Vitrine: só o que o cliente pode ver (sem vendas, caixa ou nomes de clientes)
create or replace function public.vitrine()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  d jsonb;
  hoje text := to_char(now() at time zone 'America/Sao_Paulo', 'YYYY-MM-DD');
  r jsonb;
begin
  select e.dados into d from public.estado e where e.id = 1;
  d := coalesce(d, '{}'::jsonb);

  r := jsonb_build_object(
    'precos', coalesce((select jsonb_object_agg(p->>'id', p->'p')
                        from jsonb_array_elements(d->'prods') p
                        where p->>'id' in ('1','2','900')), '{}'::jsonb),
    'barbeiros', greatest(1, jsonb_array_length(coalesce(d->'barb', '[]'::jsonb))),
    'ocupados', coalesce((
      select jsonb_agg(jsonb_build_object('q', o.q, 'dur', o.dur))
      from (
        select a->>'q' as q, coalesce((a->>'dur')::int, 30) as dur
        from jsonb_array_elements(coalesce(d->'ag', '[]'::jsonb)) a
        where a->>'q' >= hoje
        union all
        select to_char(po.corte_em, 'YYYY-MM-DD"T"HH24:MI'),
               case po.servico when 'Corte' then 30 when 'Barba' then 20 else 50 end
               + case when po.itens ? 'vip' then 60 else 0 end
        from public.pedidos_online po
        where po.status = 'novo' and po.servico is not null
          and po.corte_em >= hoje::timestamp
      ) o), '[]'::jsonb),
    'hor', d->'hor',
    'mod', d->'mod',
    'planos', d->'planos'
  );

  -- Sem produtos gravados ainda, a tela usa a lista padrão
  if d ? 'prods' then
    r := r || jsonb_build_object('itens', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', p->'id', 'n', p->'n', 'p', p->'p', 'g', p->'g', 'foto', p->'foto'))
      from jsonb_array_elements(d->'prods') p
      where p->>'o' = '1' and coalesce(p->>'app', 'true') <> 'false'), '[]'::jsonb));
  end if;

  return r;
end;
$$;
revoke all on function public.vitrine() from public;
grant execute on function public.vitrine() to anon, authenticated;
