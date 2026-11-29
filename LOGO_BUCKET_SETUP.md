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

### Via Dashboard Supabase:

1. Vá para o bucket `logos`
2. Clique em **Policies** (tab)
3. Clique em **New policy**

#### Política 1: Leitura Pública

**Nome:** `Allow public read`
**Method:** SELECT
**Target role:** anon (ou public)
**Using expression:** `true`
**Clique:** Create policy

#### Política 2: Escrita para Autenticados

**Nome:** `Allow authenticated upload`
**Method:** INSERT
**Target role:** authenticated
**Using expression:** `true`
**Clique:** Create policy

#### Política 3: Atualizar para Autenticados

**Nome:** `Allow authenticated update`
**Method:** UPDATE
**Target role:** authenticated
**Using expression:** `true`
**Clique:** Create policy

### Via SQL (Completo):

```sql
-- Permitir leitura pública
CREATE POLICY "Allow public read" ON storage.objects
  FOR SELECT
  USING (bucket_id = 'logos');

-- Permitir upload para autenticados
CREATE POLICY "Allow authenticated upload" ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'logos');

-- Permitir atualizar para autenticados
CREATE POLICY "Allow authenticated update" ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'logos')
  WITH CHECK (bucket_id = 'logos');

-- Permitir delete para autenticados (opcional)
CREATE POLICY "Allow authenticated delete" ON storage.objects
  FOR DELETE
  TO authenticated
  USING (bucket_id = 'logos');
```

---

## ✅ Passo 3: Verificar Setup

Execute a query abaixo no SQL Editor:

```sql
SELECT 
  b.name as bucket_name,
  b.public,
  p.name as policy_name,
  p.definition
FROM storage.buckets b
LEFT JOIN storage.bucket_policies p ON b.id = p.bucket_id
WHERE b.name = 'logos'
ORDER BY b.name, p.name;
```

**Resultado esperado:**
```
bucket_name | public | policy_name              | definition
─────────────────────────────────────────────────────────────
logos       | true   | Allow public read        | ...
logos       | true   | Allow authenticated...   | ...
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
[ ] ✅ Policy: Allow public read
[ ] ✅ Policy: Allow authenticated upload
[ ] ✅ Policy: Allow authenticated update
[ ] ✅ Policy: Allow authenticated delete (opcional)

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
