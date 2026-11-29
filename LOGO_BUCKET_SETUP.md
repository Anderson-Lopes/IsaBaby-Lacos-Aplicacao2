# ⚡ Setup Rápido - Bucket de Logos (5 minutos)

## 🎯 Objetivo
Criar um bucket no Supabase para armazenar logos e configurar permissões

## 📋 Pré-requisitos
- ✅ Acesso ao Supabase Dashboard
- ✅ Projeto já configurado

---

## 🚀 Passo 1: Criar o Bucket

### Via Dashboard Supabase:

1. Vá para [app.supabase.com](https://app.supabase.com)
2. Selecione seu projeto
3. Clique em **Storage** (lado esquerdo)
4. Clique em **New bucket**
5. Configure:
   - **Name:** `logos`
   - ✅ **Public bucket** (marque a caixa)
6. Clique em **Create bucket**

### Via SQL (Alternativo):

```sql
INSERT INTO storage.buckets (id, name, public)
VALUES ('logos', 'logos', true);
```

---

## 🔐 Passo 2: Configurar Permissões RLS

Execute no SQL Editor do projeto Supabase ativo. A função `public.is_admin()` deve existir e reconhecer as contas administrativas.

```sql
-- Leitura necessária para localizar o logo no cabeçalho.
DROP POLICY IF EXISTS "public_read_logos" ON storage.objects;
CREATE POLICY "public_read_logos" ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id = 'logos' AND name LIKE 'isababy-logo.%');

DROP POLICY IF EXISTS "admins_upload_logos" ON storage.objects;
CREATE POLICY "admins_upload_logos" ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'logos' AND public.is_admin());

DROP POLICY IF EXISTS "admins_update_logos" ON storage.objects;
CREATE POLICY "admins_update_logos" ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'logos' AND public.is_admin())
  WITH CHECK (bucket_id = 'logos' AND public.is_admin());
```

Remova políticas anteriores que permitam escrita a qualquer usuário autenticado. A migration `20261129220000_public_read_logos.sql` adiciona a leitura pública; ela não substitui as políticas de escrita para administradores.

---

## ✅ Passo 3: Verificar Setup

Execute a query abaixo no SQL Editor:

```sql
SELECT policyname, roles, cmd, qual, with_check
FROM pg_policies
WHERE schemaname = 'storage' AND tablename = 'objects'
ORDER BY policyname;
```

**Resultado esperado:**
```
public_read_logos, admins_upload_logos e admins_update_logos devem constar na lista.
```

---

## 🧪 Teste o Upload

### Via UI do Supabase:

1. Vá para Storage → logos
2. Clique em **Upload**
3. Selecione uma imagem (JPG, PNG, etc.)
4. Nomeie como: `isababy-logo.jpg`
5. Clique em **Upload**
6. Copie a URL pública
7. Cole no navegador → Deve carregar a imagem

### Via Código (Test):

```typescript
import { uploadLogo } from '@/lib/logoStorage';

// Teste
const file = new File(['teste'], 'test.jpg', { type: 'image/jpeg' });
try {
  const url = await uploadLogo(file);
  console.log('URL:', url);
} catch (error) {
  console.error('Erro:', error);
}
```

---

## 🎉 Pronto!

Bucket configurado com sucesso! Agora:

1. ✅ Admins podem fazer login
2. ✅ Clicam no botão "Logo" no header
3. ✅ Fazem upload de nova imagem
4. ✅ Logo atualiza automaticamente

---

## 🆘 Troubleshooting

### "Erro de permissão ao fazer upload"
**Causa:** RLS policies não configuradas
**Solução:** Adicione policies conforme Passo 2

### "Imagem não aparece depois do upload"
**Causa:** Bucket não é público
**Solução:** Marque **Public bucket** nas configurações

### "Erro: bucket not found"
**Causa:** Bucket não foi criado
**Solução:** Crie o bucket conforme Passo 1

### "URL retorna 404"
**Causa:** Arquivo não foi salvo corretamente
**Solução:** Verifique o bucket no Storage → logos

---

## 📊 Checklist de Implementação

```
Bucket
[ ] ✅ Bucket "logos" criado
[ ] ✅ Bucket marcado como public

Policies
[ ] ✅ Policy: public_read_logos
[ ] ✅ Policy: admins_upload_logos
[ ] ✅ Policy: admins_update_logos

Teste
[ ] ✅ Upload via UI funciona
[ ] ✅ URL pública acessível
[ ] ✅ Admin consegue fazer upload

Código
[ ] ✅ src/lib/logoStorage.ts criado
[ ] ✅ src/screens/LogoScreen.tsx criado
[ ] ✅ Header atualizado com botão
[ ] ✅ App.tsx trata 'editLogo' screen
```

---

## 🚀 Próximas Ações

1. ✅ Execute este setup (5 min)
2. ✅ Teste upload de imagem
3. ✅ Deploy da aplicação
4. ✅ Administradores podem usar!

---

**Tempo estimado:** 5 minutos  
**Complexidade:** Baixa  
**Status:** ✅ Pronto para executar
