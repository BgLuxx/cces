# CCES · Sistema logístico

Controle de custos de embalagem e expedição: fontes de compra de insumos, custo por metro/unidade, ficha de envio por SKU, recálculo e comparação de preços.

Uso interno (até 3 pessoas). Site estático no **GitHub Pages** + dados, login e fotos no **Supabase**.

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | O sistema inteiro (telas, visual e lógica) |
| `config.js` | URL e chave pública (anon) do projeto Supabase |
| `supabase/schema.sql` | Tabelas, regras de segurança, bucket de fotos e tempo real |

## Instalação

1. **Supabase**: crie o projeto `cces`, abra o *SQL Editor*, cole o conteúdo de `supabase/schema.sql` e clique em **Run**.
2. **Supabase > Authentication**
   - *Sign In / Providers*: desligue **Allow new users to sign up**.
   - *URL Configuration*: Site URL = `https://SEU-USUARIO.github.io/cces/` e adicione o mesmo endereço em *Redirect URLs*.
   - *Users > Add user > Send invitation*: convide as 3 pessoas. Cada uma recebe um e-mail, clica no link e cria a própria senha.
3. **config.js**: cole a *Project URL* e a *anon public key* (Supabase > Project Settings > API).
4. **GitHub Pages**: *Settings > Pages > Deploy from a branch > main / (root)*.
5. **Keep-alive**: adicione o projeto ao `projects.json` do repositório `sol-solucoes-keepalive` (tabela `categorias`).

## Observações

- A *anon key* pode ficar pública: os dados só são acessados por quem está logado (RLS).
- Fotos ficam no bucket público `fotos` (quem tiver o link exato da imagem consegue abri-la).
- Esqueceu a senha? Na tela de login, digite o e-mail e clique em **Esqueci minha senha**.
