-- KAVOD Control: dados iniciais. Execute depois do 002.

insert into public.estado (id) values (1) on conflict (id) do nothing;

-- Antes: crie o usuário em Authentication > Users > Add user (marque "Auto Confirm User").
-- Depois execute este arquivo. Para outra pessoa da equipe, troque o e-mail e repita.
insert into public.equipe (user_id)
select id from auth.users where email = 'franciscocristiano90@gmail.com'
on conflict (user_id) do nothing;

-- Conferir quem está na equipe
select u.email, e.criado from public.equipe e join auth.users u on u.id = e.user_id;
