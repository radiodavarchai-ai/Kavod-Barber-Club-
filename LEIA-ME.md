# Como instalar

## Banco de dados (Supabase)

1. Em **Authentication > Users > Add user**, crie o seu usuário e marque *Auto Confirm User*.
2. No **SQL Editor**, execute na ordem: `001_core.sql`, `002_vitrine.sql`, `003_dados_iniciais.sql`.
3. O resultado do último deve mostrar o seu e-mail.
4. Em **Authentication > Sign In / Providers**, desligue o cadastro de novos usuários.

## Conexão

No `index.html`, procure `SUPABASE_URL` e preencha a URL do projeto e a chave **publishable** (ou **anon**).
Nunca use a chave `service_role` ou `secret`.

## GitHub

Envie todos os arquivos para a raiz de um repositório novo e ative em **Settings > Pages** (branch `main`, pasta `/ (root)`).
A equipe entra pelo endereço do site com `#loja` no final.

## Antes de usar com clientes

- A chave PIX no `index.html` é **fictícia** (`pix@kavod.exemplo`). Troque pela verdadeira, com o nome do titular.
- Revise preços e produtos de exemplo e lance o estoque dos assados.
- As telas liberadas por funcionário só escondem o menu: quem é da equipe acessa todos os dados pelo banco.
- Qualquer visitante pode enviar pedidos, inclusive falsos, que ocupam horários até serem recusados.
