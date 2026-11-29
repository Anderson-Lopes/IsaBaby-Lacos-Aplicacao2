# Guia de Deployment - IsaBaby Laços v1.0.0

## ⚡ Resumo de Mudanças

A aplicação foi refatorada com:
- ✅ Autenticação administrativa exclusiva (isa.baby.lacos.e.mimos@gmail.com)
- ✅ Funcionalidade de personalização de laços (nome + acabamento)
- ✅ Reforço de segurança (OWASP Top 10)
- ✅ Novas migrations SQL e componentes React

**Versão anterior**: N/A (primeira implementação)
**Nova versão**: 1.0.0
**Data**: 28 de novembro de 2026

---

## 📋 Pré-Requisitos

1. **Ambiente Supabase**:
   - Projeto Supabase criado e funcional
   - Service Role Key disponível
   - Database pronto para migrations

2. **Variáveis de Ambiente**:
   - SUPABASE_URL
   - SUPABASE_ANON_KEY (frontend)
   - SUPABASE_SERVICE_ROLE_KEY (apenas para bootstrap, não commit)
   - VITE_SELLER_WHATSAPP (número da vendedora)

3. **Tools**:
   - Node.js 16+
   - npm ou pnpm
   - Supabase CLI (opcional, mas recomendado)

---

## 🚀 Procedimento de Deployment (Passo a Passo)

### 1️⃣ Preparação Local

```bash
cd /path/to/IsaBaby-Lacos-Aplicacao2

# Verificar ambiente
npm run typecheck          # Deve passar
npm run build              # Deve gerar dist/ sem erros
npm run lint               # Verificar code style
```

### 2️⃣ Executar Migrations no Supabase

**Opção A: Usando Supabase CLI**
```bash
# Login no Supabase
supabase login

# Link ao projeto
supabase link --project-id YOUR_PROJECT_ID

# Executar migrations
supabase migration up
```

**Opção B: Usando Dashboard Supabase**
1. Acesse https://supabase.com/dashboard/
2. Selecione seu projeto
3. Vá para SQL Editor
4. Copie e execute cada migração em ordem:
   ```
   20261128220000_add_personalization_support.sql
   20261128220001_admin_authentication_hardening.sql
   20261128220002_update_product_functions_for_personalization.sql
   20261128220003_guest_order_security_hardening.sql
   20261128220004_authorized_admin_email_registration.sql
   ```
   Esses cinco arquivos dependem de todas as migrations anteriores. Em um banco novo,
   execute primeiro os demais arquivos de `supabase/migrations/` em ordem pelo nome.
   Pare se alguma migration falhar; não execute as seguintes até corrigir o erro.
   Se já houver dados ou migrations aplicadas, confirme o projeto e faça backup antes de prosseguir.

**Verificação**:
```sql
-- No SQL Editor do Supabase, execute:
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'products' AND column_name = 'allow_personalization';
-- Deve retornar: allow_personalization

SELECT column_name FROM information_schema.columns 
WHERE table_name = 'order_items' AND column_name = 'personalized_name';
-- Deve retornar: personalized_name
```

### 3️⃣ Bootstrap do Admin

```powershell
# Preencha os valores no seu terminal local; não compartilhe a chave nem a senha.
$env:SUPABASE_URL = "https://seu-projeto.supabase.co"
$env:SUPABASE_SERVICE_ROLE_KEY = "sua-chave-service-role"
$env:ADMIN_INITIAL_PASSWORD = "sua-senha-inicial"
npm run bootstrap:admin
```

**⚠️ IMPORTANTE**: 
- A senha inicial é temporária
- O admin DEVE mudar na primeira vez que acessar
- A senha deve ter pelo menos 8 caracteres; recomenda-se usar uma senha forte e única
- **Não** armazene o `SUPABASE_SERVICE_ROLE_KEY` em variáveis permanentes
- O script cria ou atualiza somente `isa.baby.lacos.e.mimos@gmail.com` e marca o e-mail como confirmado. Essa operação deve ser feita por quem controla o projeto Supabase e a conta de e-mail.
- Após o bootstrap, abra a loja e clique em **Acesso administrativo** no rodapé. Entre com a senha inicial e defina uma nova senha.

### 4️⃣ Deploy em Vercel

#### 4.1 Variáveis de Ambiente

No dashboard da Vercel, adicione:
```
VITE_SUPABASE_URL = https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY = eyJ... (anon key apenas)
VITE_SELLER_WHATSAPP = 55XXXXXXXXXXX (Ex: 5512999887766)
```

**Não adicione**:
- ❌ SUPABASE_SERVICE_ROLE_KEY (nunca no frontend)
- ❌ ADMIN_EMAIL em variáveis permanentes
- ❌ Senhas ou secrets

#### 4.2 Deploy via Git

```bash
# Commit das mudanças
git add .
git commit -m "feat: Add personalization and admin auth hardening"
git push origin main

# Vercel automaticamente faz deploy quando mudança é detectada
# Monitorar em: https://vercel.com/dashboard
```

#### 4.3 Verificar Build

Vercel exibirá:
- ✅ Build succeeded
- ✅ Deployment live
- ✅ All tests passed

Se houver erro, revisar logs em Vercel > Deployments > Build Logs

### 5️⃣ Configurações de Segurança no Vercel

Criar arquivo `vercel.json`:
```json
{
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "X-Content-Type-Options",
          "value": "nosniff"
        },
        {
          "key": "X-Frame-Options",
          "value": "DENY"
        },
        {
          "key": "Referrer-Policy",
          "value": "strict-origin-when-cross-origin"
        },
        {
          "key": "Content-Security-Policy",
          "value": "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' https: data:; font-src 'self'; connect-src 'self' https://supabase.co https://wa.me"
        }
      ]
    }
  ]
}
```

Commit e fazer push para ativar.

### 6️⃣ Configurações no Supabase (Dashboard)

#### 6.1 Email Verification
1. Settings > Authentication > Email
2. Ativar "Confirm email"
3. Configurar templates de email (padrão geralmente funciona)

#### 6.2 Password Security
1. Settings > Authentication > Password Security
2. Ativar "Require strong password"
3. Comprimento mínimo: 12 caracteres
4. Require numbers, uppercase, special characters

#### 6.3 Rate Limiting (Recomendado)
1. Usar Supabase Edge Functions para rate limiting
2. Ou configurar no Cloudflare/WAF da rede

---

## ✅ Checklist de Validação Pós-Deploy

### Autenticação
- [ ] Acesso à URL da app: https://isa-baby-lacos-aplicacao2.vercel.app/
- [ ] Admin pode fazer login com isa.baby.lacos.e.mimos@gmail.com
- [ ] Primeira vez obriga mudança de senha
- [ ] Logout funciona
- [ ] Recuperação de senha funciona (email é enviado)
- [ ] Cliente anônimo pode navegar no catálogo
- [ ] Cliente não consegue acessar admin sem login

### Personalização
- [ ] Criar novo produto COM personalização ativada
- [ ] Criar novo produto SEM personalização
- [ ] Produto com personalização exibe seletor de nome/acabamento
- [ ] Produto sem personalização não exibe seletor
- [ ] Validação: nome vazio é rejeitado
- [ ] Validação: nome > 30 caracteres é truncado
- [ ] Acabamento só aparece após nome preenchido
- [ ] Personalização persiste ao adicionar ao carrinho
- [ ] Personalização aparece na mensagem WhatsApp

### Segurança
- [ ] Admin não consegue criar outro admin
- [ ] Cliente não consegue elevar privilégio (mesmo editando localStorage)
- [ ] Preço do produto não pode ser alterado pelo cliente
- [ ] RLS funciona: Cliente A não consegue ver pedido de Cliente B
- [ ] Upload de arquivo por cliente é bloqueado
- [ ] `npm audit` retorna sem vulnerabilidades altas

### Performance
- [ ] Build bundle < 400KB (gzipped < 110KB) ✅ Atual: 103.32 kB
- [ ] Primeira carga < 2 segundos
- [ ] Navegação entre telas < 500ms

---

## 🔄 Rollback / Desfazer Deploy

Se algo der errado:

### 1. Reverter Vercel
```bash
# No dashboard Vercel, clicar em deployment anterior e "Redeploy"
# Ou fazer push de commit anterior:
git revert HEAD
git push origin main
```

### 2. Desfazer Migrations SQL
Se migrations causaram erro:

```sql
-- Conectar ao Supabase SQL Editor
-- Desabilitar RLS para fazer DROP (apenas em teste):
DROP TABLE IF EXISTS public.authorized_admins CASCADE;
DROP FUNCTION IF EXISTS public.is_authorized_admin(text);
DROP FUNCTION IF EXISTS public.validate_personalization();
DROP FUNCTION IF EXISTS public.check_admin_authorization(text);
-- ... (após isto, executar migrations novamente)
```

**⚠️ CUIDADO**: Desfazer migrations em produção pode resultar em perda de dados. Só fazer se absolutamente necessário.

---

## 🐛 Troubleshooting

### Erro: "Products table missing column allow_personalization"

**Solução**:
1. Executar migration 20261128220000 novamente
2. Verificar se migration foi executada: 
   ```sql
   SELECT column_name FROM information_schema.columns 
   WHERE table_name = 'products';
   ```

### Erro: "Admin email not authorized"

**Solução**:
1. Verificar se email está em `authorized_admins`:
   ```sql
   SELECT * FROM public.authorized_admins;
   ```
2. Se vazio, executar bootstrap novamente
3. Verificar se email está correto (case-insensitive)

### Erro: "Build failed in Vercel"

**Solução**:
1. Verificar logs em Vercel > Build Logs
2. Executor localmente: `npm run build`
3. Se erro de tipo TypeScript: `npm run typecheck`
4. Verificar se `.env.local` tem variáveis necessárias

### Erro: "CORS error when calling Supabase"

**Solução**:
1. Verificar se `VITE_SUPABASE_URL` está correto (sem barra final)
2. Verificar se `VITE_SUPABASE_ANON_KEY` está correto
3. No Supabase Settings > API, verificar CORS origins:
   - Adicionar: `https://isa-baby-lacos-aplicacao2.vercel.app`

### Erro: "RLS policy denying access"

**Solução**:
1. Revisar policies:
   ```sql
   SELECT * FROM pg_policies 
   WHERE tablename = 'products';
   ```
2. Se há erro de lógica, revisar migration
3. Verificar se `is_admin()` function está funcionando:
   ```sql
   -- Como admin, execute:
   SELECT public.is_admin();
   -- Deve retornar: true
   ```

---

## 📞 Suporte

### Checklist de Informações para Debug
- [ ] URL do erro
- [ ] Logs do navegador (F12 > Console)
- [ ] Logs de Vercel (Deployments > Log)
- [ ] Logs do Supabase (Edge Functions ou SQL)
- [ ] Reproduzir erro localmente (npm run dev)

### Contatos
- **Documentação Supabase**: https://supabase.com/docs
- **Documentação Vercel**: https://vercel.com/docs
- **React Docs**: https://react.dev

---

## 🎉 Pronto para Produção!

Após validar todos os itens do checklist, a aplicação está pronta para:
- ✅ Clientes usarem o catálogo
- ✅ Admin gerenciar produtos com personalização
- ✅ Receber pedidos seguramente via WhatsApp

---

**Documento**: Deployment Guide v1.0.0
**Data**: 28 de novembro de 2026
**Status**: ✅ Pronto para Deploy
