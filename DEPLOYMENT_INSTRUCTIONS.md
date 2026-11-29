# 🚀 Guia de Implementação - Deploy das Mudanças

## 1. Aplicar Migration ao Supabase

### Opção A: Via Dashboard Supabase (Recomendado)

1. Acesse [Supabase Dashboard](https://app.supabase.com)
2. Selecione seu projeto
3. Vá em **SQL Editor** (lado esquerdo)
4. Clique em **New Query**
5. Copie e cole o conteúdo de:
   ```
   supabase/migrations/20261129_support_multiple_admin_emails.sql
   ```
6. Clique em **Run**
7. Verifique se executou sem erros

### Opção B: Via CLI Supabase

```bash
cd C:\workplace\IsaBaby-Lacos-Aplicacao2

# 1. Login no Supabase
supabase login

# 2. Link ao projeto
supabase link

# 3. Aplicar migrations
supabase db push
```

## 2. Garantir que Ambos E-mails Existem no Supabase Auth

### Verificar E-mails Existentes

1. Acesse **Supabase Dashboard**
2. Vá em **Authentication** → **Users**
3. Verifique se ambos aparecem:
   - ✅ lopes12@gmail.com
   - ✅ isa.baby.lacos.e.mimos@gmail.com

### Se Algum E-mail Falta

1. Clique em **Add user**
2. Insira o e-mail faltante
3. Clique em **Generate password**
4. Copie a senha gerada
5. Clique em **Save user**
6. Marque como **Email confirmed**

## 3. Configurar Perfil Admin para Ambos E-mails

### Via Dashboard (SQL Editor)

Execute para o primeiro e-mail:
```sql
UPDATE public.profiles
SET role = 'admin'
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'isa.baby.lacos.e.mimos@gmail.com'
);
```

Execute para o segundo e-mail:
```sql
UPDATE public.profiles
SET role = 'admin'
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'lopes12@gmail.com'
);
```

## 4. Verificar Tabela authorized_admins

Execute na Dashboard:
```sql
SELECT * FROM public.authorized_admins;
```

Deve retornar:
```
id      | email                             | password_initialized | created_at
--------|-----------------------------------|----------------------|----------
[uuid]  | isa.baby.lacos.e.mimos@gmail.com | false                | [date]
[uuid]  | lopes12@gmail.com                 | false                | [date]
```

Se não aparecer ambos, execute:
```sql
INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('isa.baby.lacos.e.mimos@gmail.com', false)
ON CONFLICT (email) DO UPDATE SET password_initialized = false;

INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('lopes12@gmail.com', false)
ON CONFLICT (email) DO UPDATE SET password_initialized = false;
```

## 5. Push do Código

```bash
# 1. Ir para diretório do projeto
cd C:\workplace\IsaBaby-Lacos-Aplicacao2

# 2. Adicionar arquivos alterados
git add .

# 3. Commit com mensagem descritiva
git commit -m "feat: Support multiple admin emails

- Allow both lopes12@gmail.com and isa.baby.lacos.e.mimos@gmail.com to access admin
- Remove hardcoded single email limitation
- Update database function is_admin() to check authorized_admins table
- Make email field editable in login screen
- Add visual hint showing authorized emails
- Update bootstrap script to support multiple emails"

# 4. Push para repositório
git push
```

## 6. Deploy em Produção

### Se usar Vercel (Recomendado)

1. Vercel detectará push automaticamente
2. Deployment começará
3. Aguarde conclusão (geralmente 2-5 minutos)
4. Acesse sua aplicação

### Se usar outro hosting

```bash
# 1. Build da aplicação
npm run build

# 2. Upload da pasta `dist/` para seu servidor
# (Procedimento depende do seu hosting provider)
```

## 7. Testar a Implementação

### Teste 1: Login com Primeiro E-mail ✓
1. Acesse sua aplicação
2. Clique em "Acesso administrativo"
3. Insira: `isa.baby.lacos.e.mimos@gmail.com`
4. Insira a senha
5. Clique em "Entrar"
6. **Resultado esperado:** ✅ Acesso concedido ao admin

### Teste 2: Login com Segundo E-mail ✓
1. Clique em "Sair e usar outra conta"
2. Insira: `lopes12@gmail.com`
3. Insira a senha
4. Clique em "Entrar"
5. **Resultado esperado:** ✅ Acesso concedido ao admin

### Teste 3: Verificar Dica de E-mails ✓
1. Vá para "Acesso administrativo"
2. **Resultado esperado:** ✅ Vê texto com e-mails autorizados

### Teste 4: Recuperação de Senha ✓
1. Na tela de login, clique em "Esqueci minha senha"
2. Insira qualquer um dos e-mails
3. Clique em "Enviar link de recuperação"
4. **Resultado esperado:** ✅ Mensagem de sucesso

### Teste 5: Rejeitar E-mail Não Autorizado ✓
1. Na tela de login, insira: `teste@gmail.com`
2. Insira qualquer senha
3. Clique em "Entrar"
4. **Resultado esperado:** ❌ "E-mail ou senha inválidos"

## 8. Troubleshooting

### "E-mail ou senha inválidos" ao tentar login

**Causa 1:** E-mail não está em `authorized_admins`
```sql
-- Verificar
SELECT * FROM public.authorized_admins WHERE email = 'seu.email@gmail.com';

-- Adicionar se falta
INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('seu.email@gmail.com', false);
```

**Causa 2:** E-mail não confirmado
```sql
-- Verificar
SELECT email, email_confirmed_at FROM auth.users WHERE email = 'seu.email@gmail.com';

-- Se email_confirmed_at é NULL, marcar como confirmado
UPDATE auth.users 
SET email_confirmed_at = NOW() 
WHERE email = 'seu.email@gmail.com';
```

**Causa 3:** Perfil não tem role admin
```sql
-- Verificar
SELECT id, role FROM public.profiles WHERE id = (
  SELECT id FROM auth.users WHERE email = 'seu.email@gmail.com'
);

-- Corrigir se necessário
UPDATE public.profiles 
SET role = 'admin' 
WHERE id = (
  SELECT id FROM auth.users WHERE email = 'seu.email@gmail.com'
);
```

### "Esta conta não possui um perfil administrativo autorizado"

A conta foi criada em auth.users mas sem perfil em profiles.

**Solução:** Executar bootstrap script ou criar perfil manualmente

```sql
INSERT INTO public.profiles (id, username, role, must_change_password)
SELECT id, split_part(email, '@', 1), 'admin', false
FROM auth.users 
WHERE email = 'seu.email@gmail.com'
AND NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.users.id);
```

### Aplicação não consegue conectar no Supabase

1. Verifique variáveis de ambiente (`.env.local`)
2. Confirme que `VITE_SUPABASE_URL` está correto
3. Confirme que `VITE_SUPABASE_ANON_KEY` está correto
4. Recarregue a página

## 9. Checklist de Conclusão

```
Deploy Backend (Supabase)
[ ] Migration aplicada com sucesso
[ ] authorized_admins contém 2 e-mails
[ ] Ambos e-mails confirmados no Auth
[ ] Ambos perfis têm role='admin'
[ ] Função is_admin() retorna true para ambos

Deploy Frontend
[ ] Código faz push para repositório
[ ] Deploy iniciado automaticamente
[ ] Build completa com sucesso
[ ] Aplicação acessível online

Testes
[ ] Login funciona com email1
[ ] Login funciona com email2
[ ] E-mail não autorizado recusado
[ ] Dica de e-mails aparece na tela
[ ] Recuperação de senha funciona
[ ] Admin consegue gerenciar produtos
[ ] Admin consegue gerenciar pedidos

Monitoramento
[ ] Sem erros no console (F12)
[ ] Sem erros no Supabase logs
[ ] Usuários conseguem comprar (não admin)
```

## 10. Rollback (Se Necessário)

Se precisar voltar a apenas 1 e-mail:

```sql
-- Remover constraint
DELETE FROM public.authorized_admins 
WHERE email = 'lopes12@gmail.com';

-- Remover acesso admin do segundo e-mail
UPDATE public.profiles 
SET role = 'customer'
WHERE id = (
  SELECT id FROM auth.users WHERE email = 'lopes12@gmail.com'
);
```

Depois reverter o código para versão anterior.

---

## 📞 Dúvidas?

Se encontrar problemas:
1. Verifique os logs no Supabase Dashboard
2. Consulte o navegador (F12 → Console)
3. Revisite as instruções acima
4. Verifique a documentação em CHANGES_MULTI_EMAIL.md

**Data:** 29/11/2026
**Status:** ✅ Pronto para implementação
