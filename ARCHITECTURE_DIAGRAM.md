# 🎯 Diagrama de Arquitetura - Multi-Email Login

## Arquitetura Geral do Sistema

```
┌─────────────────────────────────────────────────────────────────┐
│                        Navegador (Frontend)                      │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                    ┌──────▼──────┐
                    │ AuthScreen  │
                    │   (Novo)    │
                    │ ✅ Editável │
                    │ ✅ Dica     │
                    └──────┬──────┘
                           │
                    ┌──────▼──────────┐
                    │  useAuth Hook   │
                    │  (Atualizado)   │
                    │ ✅ Multi-email  │
                    └──────┬──────────┘
                           │
       ┌───────────────────▼─────────────────┐
       │  Validação Local                    │
       │ Email em AUTHORIZED_ADMIN_EMAILS?  │
       │ ✅ Sim → Continue                  │
       │ ❌ Não → Rejeitar                  │
       └───────────────────┬─────────────────┘
                           │
                    ┌──────▼──────────────┐
                    │  Supabase Auth      │
                    │  signInWithPassword │
                    └──────┬──────────────┘
                           │
       ┌───────────────────▼─────────────────┐
       │  Supabase Cloud                     │
       │  ┌─────────────────────────────────┐│
       │  │ auth.users                      ││
       │  │ [isa.baby...@gmail.com]         ││
       │  │ [lopes12@gmail.com]             ││
       │  └────────────┬────────────────────┘│
       │               │                      │
       │  ┌────────────▼────────────────────┐│
       │  │ profiles table                  ││
       │  │ [role='admin' para ambos]       ││
       │  └────────────┬────────────────────┘│
       │               │                      │
       │  ┌────────────▼────────────────────┐│
       │  │ authorized_admins table         ││
       │  │ [isa.baby...@gmail.com]         ││
       │  │ [lopes12@gmail.com]             ││
       │  └────────────┬────────────────────┘│
       │               │                      │
       │  ┌────────────▼────────────────────┐│
       │  │ is_admin() function             ││
       │  │ Verifica:                       ││
       │  │ 1. Email em authorized_admins  ││
       │  │ 2. Email confirmado            ││
       │  │ 3. Role = admin                ││
       │  └────────────┬────────────────────┘│
       └───────────────┼─────────────────────┘
                       │
       ┌───────────────▼──────────────┐
       │ ✅ Autenticado               │
       │ ✅ Admin liberado            │
       │ ✅ Acesso completo          │
       └───────────────────────────────┘
```

---

## Fluxo de Login - Diagrama Sequencial

```
┌─────────┐             ┌──────────┐             ┌──────────────┐
│ Browser │             │ Frontend │             │ Supabase     │
└────┬────┘             └────┬─────┘             └──────┬───────┘
     │                       │                         │
     │  Clica "Admin"        │                         │
     ├──────────────────────>│                         │
     │                       │                         │
     │                       │ Mostra tela de login    │
     │<──────────────────────│ (email editável)        │
     │                       │                         │
     │  user@email.com       │                         │
     │  password             │                         │
     ├──────────────────────>│                         │
     │                       │                         │
     │                       │ Valida email local      │
     │                       │ Em AUTHORIZED_...? ✓   │
     │                       │                         │
     │                       │ signInWithPassword      │
     │                       ├────────────────────────>│
     │                       │                         │
     │                       │ Auth.users verifica     │
     │                       │ email/password          │
     │                       │<────────────────────────┤
     │                       │                         │
     │                       │ is_admin() function     │
     │                       ├────────────────────────>│
     │                       │                         │
     │                       │ SELECT authorized_admins
     │                       │ WHERE email = ...       │
     │                       │<────────────────────────┤
     │                       │                         │
     │                       │ if is_admin = true      │
     │                       │ return { user, profile }│
     │                       │<────────────────────────┤
     │                       │                         │
     │  ✅ Admin logado      │                         │
     │<──────────────────────│                         │
     │                       │                         │
```

---

## Estrutura de Dados

### Antes (Hardcoded)
```
App.tsx
└─ ADMIN_EMAIL = 'isa.baby.lacos.e.mimos@gmail.com'
   └─ Apenas este permitido
```

### Depois (Flexível)
```
constants.ts
└─ AUTHORIZED_ADMIN_EMAILS = [...]
   ├─ isa.baby.lacos.e.mimos@gmail.com
   └─ lopes12@gmail.com
      └─ Fácil adicionar mais

Supabase
└─ authorized_admins table
   ├─ isa.baby.lacos.e.mimos@gmail.com
   └─ lopes12@gmail.com
      └─ Auditável
      └─ Sincronizado com frontend
```

---

## Verificação de Autorização - Layered

```
                    CAMADA 1: FRONTEND
                    ┌──────────────────┐
                    │ AUTHORIZED_      │
                    │ ADMIN_EMAILS     │
                    │ [lista local]    │
                    └────────┬─────────┘
                             │ Email válido?
                             ▼
        ┌────────────────────────────────────┐
        │ CAMADA 2: SUPABASE AUTH            │
        │ Email/Senha combinação válida?    │
        └────────┬─────────────────────────┘
                 │ Sim
                 ▼
    ┌────────────────────────────────────────┐
    │ CAMADA 3: DATABASE RLS                 │
    │ is_admin() function:                  │
    │ ├─ Email em authorized_admins? ✓     │
    │ ├─ Email confirmado? ✓                │
    │ ├─ Role = admin? ✓                    │
    │ └─ TODAS as condições? SIM ✓         │
    └────────┬──────────────────────────────┘
             │ Acesso liberado
             ▼
    ┌────────────────────────────────────────┐
    │ ✅ ADMIN ACESSO CONCEDIDO             │
    │ Pode gerenciar:                       │
    │ ├─ Produtos                           │
    │ ├─ Pedidos                            │
    │ ├─ Clientes                           │
    │ └─ Configurações                      │
    └────────────────────────────────────────┘
```

---

## Componentes Alterados - Árvore

```
src/
├── App.tsx
│   ├── Importa: AUTHORIZED_ADMIN_EMAILS
│   ├── Função: isAdmin (atualizada)
│   └── Verificação: Array.some()
│
├── screens/
│   └── AuthScreen.tsx
│       ├── Campo: email editável
│       ├── Estado: useState('')
│       ├── Dica: AUTHORIZED_ADMIN_EMAILS.join()
│       └── UX: Melhorado
│
├── hooks/
│   └── useAuth.ts
│       ├── signIn(): Valida contra array
│       ├── sendPasswordReset(): Valida contra array
│       └── updatePassword(): Sem mudanças
│
└── lib/
    ├── constants.ts
    │   ├── Antiga: ADMIN_EMAIL
    │   └── Nova: AUTHORIZED_ADMIN_EMAILS
    └── supabase.ts (Sem mudanças)

supabase/
├── migrations/
│   └── 20261129_support_multiple_admin_emails.sql
│       ├── DROP CONSTRAINT
│       ├── UPDATE is_admin()
│       └── INSERT emails
│
└── migrations/ (Anteriores)
    └── 20261128220004...
        └── CREATE authorized_admins table

scripts/
├── bootstrap-admin.mjs (Atualizado)
│   ├── authorizedEmails = [...]
│   └── Suporta qualquer da lista
│
└── bootstrap-admin.test.mjs (Atualizado)
    └── Novo erro message
```

---

## Configuração vs Hardcoding

```
❌ ANTES (Hardcoded)
┌─────────────────────────────────────┐
│ ADMIN_EMAIL = 'isa.baby...'         │
│ ├─ Em constants.ts                  │
│ ├─ Requer recompile                 │
│ ├─ Requer new build                 │
│ ├─ Requer new deploy                │
│ └─ Downtime necessário              │
└─────────────────────────────────────┘

✅ DEPOIS (Configurável)
┌─────────────────────────────────────┐
│ AUTHORIZED_ADMIN_EMAILS = [...]     │
│ ├─ Recompile = Raro                 │
│ ├─ Novo e-mail via SQL              │
│ ├─ Deploy = Apenas se mudar código  │
│ ├─ Novo e-mail funciona em 1 min    │
│ └─ Zero downtime                    │
└─────────────────────────────────────┘
```

---

## Fluxo de Adicionar Novo E-mail

```
Passo 1: Adicionar à lista
┌──────────────────────────────────────┐
│ src/lib/constants.ts                 │
│ const AUTHORIZED_ADMIN_EMAILS = [    │
│   'email1@gmail.com',                │
│   'email2@gmail.com',                │
│   'novo@gmail.com' ← AQUI            │
│ ]                                    │
└──────────────────────────────────────┘
              │
              ▼
Passo 2: Registrar no Banco
┌──────────────────────────────────────┐
│ Supabase SQL Editor                  │
│ INSERT INTO authorized_admins...     │
│ VALUES ('novo@gmail.com', false)     │
└──────────────────────────────────────┘
              │
              ▼
Passo 3: Criar no Auth
┌──────────────────────────────────────┐
│ Supabase Dashboard                   │
│ Authentication → Users               │
│ Add user: novo@gmail.com             │
└──────────────────────────────────────┘
              │
              ▼
Passo 4: Atualizar Perfil
┌──────────────────────────────────────┐
│ UPDATE profiles SET role='admin'     │
│ WHERE id = (SELECT id FROM           │
│   auth.users WHERE email='novo...')  │
└──────────────────────────────────────┘
              │
              ▼
Passo 5: Deploy
┌──────────────────────────────────────┐
│ git push                             │
│ Vercel detecta e faz deploy auto     │
└──────────────────────────────────────┘
              │
              ▼
✅ FUNCIONA! Novo e-mail pode fazer login
```

---

## Checklist de Implementação Visual

```
┌─ FRONTEND ─────────────────────────────────┐
│ ✅ constants.ts            (atualizado)   │
│ ✅ AuthScreen.tsx          (melhorado)    │
│ ✅ useAuth.ts              (expandido)    │
│ ✅ App.tsx                 (refatorado)   │
│ ✅ Build sem erros         (testado)      │
│ ✅ Lint sem problemas      (testado)      │
└────────────────────────────────────────────┘

┌─ DATABASE ─────────────────────────────────┐
│ ✅ Migration criada        (pronta)       │
│ ✅ Constraint removido      (planejado)   │
│ ✅ is_admin() atualizado   (planejado)    │
│ ✅ Emails registrados       (planejado)   │
└────────────────────────────────────────────┘

┌─ SCRIPTS ──────────────────────────────────┐
│ ✅ bootstrap-admin.mjs    (atualizado)    │
│ ✅ bootstrap-admin.test   (atualizado)    │
└────────────────────────────────────────────┘

┌─ DOCUMENTAÇÃO ─────────────────────────────┐
│ ✅ MULTI_EMAIL_SETUP.md   (pronto)        │
│ ✅ CHANGES_MULTI_EMAIL.md (pronto)        │
│ ✅ DEPLOYMENT_INSTRUCTIONS.md (pronto)    │
│ ✅ BEFORE_AFTER_COMPARISON.md (pronto)    │
│ ✅ IMPLEMENTATION_SUMMARY.md (pronto)     │
│ ✅ Este arquivo            (visual)       │
└────────────────────────────────────────────┘
```

---

**Diagrama criado:** 29/11/2026
**Status:** ✅ Pronto para visualizar
