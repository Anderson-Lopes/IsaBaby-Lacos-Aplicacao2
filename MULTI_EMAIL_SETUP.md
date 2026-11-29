# Configuração de Múltiplos E-mails de Administrador

## Resumo das Alterações

O sistema foi atualizado para permitir múltiplos e-mails administrativos ativos simultaneamente:
- **lopes12@gmail.com**
- **isa.baby.lacos.e.mimos@gmail.com**

## O que foi modificado

### 1. **Migration do Banco de Dados** 
   - Arquivo: `supabase/migrations/20261129_support_multiple_admin_emails.sql`
   - Removeu o constraint que limitava a apenas um e-mail
   - Atualizou a função `is_admin()` para verificar contra uma tabela de e-mails autorizados
   - Inseriu ambos os e-mails na tabela `authorized_admins`

### 2. **Constantes da Aplicação**
   - Arquivo: `src/lib/constants.ts`
   - Substituiu `ADMIN_EMAIL` constante única por `AUTHORIZED_ADMIN_EMAILS` array
   - Permite adicionar novos e-mails de forma simples

### 3. **Hook de Autenticação**
   - Arquivo: `src/hooks/useAuth.ts`
   - Atualizado para validar e-mail contra a lista de e-mails autorizados
   - Ambos `signIn()` e `sendPasswordReset()` agora aceitam qualquer e-mail autorizado

### 4. **Tela de Login**
   - Arquivo: `src/screens/AuthScreen.tsx`
   - E-mail agora é um campo **editável** (não mais readonly)
   - Usuário pode inserir seu e-mail administrativo
   - Adicionada dica visual mostrando os e-mails autorizados

### 5. **Componente Principal**
   - Arquivo: `src/App.tsx`
   - Lógica de verificação de admin atualizada
   - Agora verifica se o e-mail do usuário está na lista de autorizados

## Como Usar

### Login
1. Acesse a área administrativa clicando em "Acesso administrativo"
2. Insira seu e-mail (qualquer um dos dois autorizados)
3. Insira sua senha
4. Clique em "Entrar"

### Adicionar Novos E-mails

Para adicionar um novo e-mail administrativo autorizado:

#### No Frontend:
```typescript
// src/lib/constants.ts
export const AUTHORIZED_ADMIN_EMAILS = [
  'isa.baby.lacos.e.mimos@gmail.com',
  'lopes12@gmail.com',
  'novo.admin@gmail.com', // Novo e-mail
] as const;
```

#### No Banco de Dados:
Execute a query SQL:
```sql
INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('novo.admin@gmail.com', false)
ON CONFLICT (email) DO NOTHING;
```

Depois, crie um novo usuário no Supabase Auth com esse e-mail.

## Fluxo de Autenticação

```
Usuário insere e-mail e senha
    ↓
Email é validado contra AUTHORIZED_ADMIN_EMAILS
    ↓
Supabase autentica com e-mail/senha
    ↓
Perfil é carregado do banco de dados
    ↓
Sistema verifica se:
  - role = 'admin'
  - email está em authorized_admins
  - email_confirmed_at não é nulo
    ↓
Acesso administrativo concedido
```

## Segurança

- ✅ Apenas e-mails cadastrados em `authorized_admins` podem acessar admin
- ✅ E-mail deve estar confirmado (email_confirmed_at)
- ✅ Perfil deve ter role = 'admin'
- ✅ Restrição também aplicada no banco de dados (RLS)

## Próximos Passos

1. ✅ Aplicar a migration ao banco de dados Supabase
2. ✅ Testar login com ambos os e-mails
3. ✅ Deploy da aplicação com as mudanças

## Notas Importantes

- A constante `ADMIN_EMAIL` foi completamente removida
- O campo de e-mail na tela de login agora é editável
- Os e-mails devem ser inseridos exatamente como estão em `AUTHORIZED_ADMIN_EMAILS` (podem ter case diferentes, pois são comparados em lowercase)
- Ambos os e-mails devem ter contas confirmadas no Supabase Auth
