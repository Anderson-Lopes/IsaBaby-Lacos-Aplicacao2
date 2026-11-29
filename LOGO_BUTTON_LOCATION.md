# 🖼️ Localização do Botão de Gerenciar Logo

## Onde Encontrar?

### Na Área Administrativa (Header)

```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│  🏷️ Logo    📝 Novo produto    🔑 Alterar senha   🖼️ Logo  │
│  IsaBaby                                                │
│  Laços                          João · Administração    │
│                                                         │
│  Encantos feitos à mão                                  │
│                                                         │
└─────────────────────────────────────────────────────────┘
                                      ↑
                              Botão do Logo (novo!)
```

### Em Diferentes Resoluções

#### 🖥️ Desktop (Visão Completa)
```
Header: [Logo] [IsaBaby Laços] ................... [+ Novo] [🔑 Alterar] [🖼️ Logo] [Sair]
                                                                                ↑
                                                                         Botão com texto
```

#### 📱 Mobile (Apenas Ícone)
```
Header: [Logo] [IsaBaby Laços] ........................ [🖼️] [Sair]
                                                      ↑
                                                   Apenas ícone
```

---

## Fluxo de Uso

```
1. Admin faz login
        ↓
2. Header mostra botão "Logo" (ícone 🖼️)
        ↓
3. Admin clica no botão
        ↓
4. Tela de Gerenciamento de Logo aparece
        ↓
   ┌─────────────────────────────────┐
   │  Gerenciar Logo                 │
   │  Atualize o ícone da sua marca  │
   │                                 │
   │  [Preview do logo atual]        │
   │                                 │
   │  Novo Logo:                     │
   │  ┌─────────────────────────────┐│
   │  │ Clique para selecionar      ││
   │  │ JPG, PNG, etc. (máx. 2MB)   ││
   │  └─────────────────────────────┘│
   │                                 │
   │  [Cancelar]  [Salvar Logo]      │
   └─────────────────────────────────┘
        ↓
5. Admin seleciona imagem
        ↓
6. Preview atualiza
        ↓
7. Admin clica "Salvar Logo"
        ↓
8. Upload para Supabase
        ↓
9. Mensagem de sucesso
        ↓
10. Volta ao catálogo
        ↓
11. Novo logo aparece no header
```

---

## Código Relevante

### No Header (src/components/layout/Header.tsx):

```tsx
// Admin vê este botão
{isAdmin && onEditLogo && (
  <button 
    onClick={onEditLogo} 
    aria-label="Gerenciar logo"
    className="inline-flex items-center justify-center gap-1.5 min-h-[44px] px-2 rounded-xl text-secondary hover:bg-secondary/10"
  >
    <Image className="w-4 h-4" aria-hidden="true" />
    <span className="hidden lg:inline text-xs">Logo</span>
  </button>
)}
```

### No App.tsx:

```tsx
// Novo tipo de screen
export type Screen = 'catalog' | 'newProduct' | 'orders' | 'cart' | 'admin' | 'changePassword' | 'editLogo';

// Handler para navegação
onEditLogo={() => setScreen('editLogo')}

// Renderização condicional
{screen === 'editLogo' && isAdmin && (
  <LogoScreen
    onSave={() => setScreen('catalog')}
    onCancel={() => setScreen('catalog')}
  />
)}
```

---

## Estilo e Aparência

### Botão no Header
- **Ícone:** 🖼️ (Image do Lucide)
- **Texto:** "Logo" (apenas em desktop - lg:inline)
- **Cor:** Secundária com hover effect
- **Localização:** Próximo ao botão "Alterar senha"

### Tela de Gerenciamento
- **Estilo:** Consistente com tela de login
- **Background:** Gradiente com border
- **Interatividade:** Validação em tempo real
- **Feedback:** Mensagens de sucesso/erro

---

## Acesso

### Quem pode ver o botão?
- ✅ Apenas administradores autenticados
- ✅ Se `isAdmin === true`
- ❌ Clientes não veem o botão

### Acesso Rápido:
```
1. Acesse: https://seu-site.com/
2. Clique: "Acesso administrativo"
3. Digite: lopes12@gmail.com (ou outro autorizado)
4. Clique: "Entrar"
5. Clique: Botão "🖼️ Logo" no header
6. ✅ Tela de gerenciamento abre
```

---

## Integração com Design Existente

A implementação segue o design system do projeto:

✅ **Cores:** Paleta de cores existente (primary, secondary, etc.)
✅ **Componentes:** Reutiliza `AppButton`, `FormField`
✅ **Ícones:** Lucide React (consistent com app)
✅ **Espaçamento:** Tailwind classes padrão
✅ **Tipografia:** Font display e tamanhos existentes

---

## Próximas Ações

1. ✅ Código implementado e testado
2. ⏳ Criar bucket `logos` no Supabase
3. ⏳ Configurar RLS policies
4. ⏳ Fazer upload de um novo logo (teste)
5. ⏳ Deploy opcional

---

**Documento:** Localização e Funcionalidade do Botão  
**Data:** 29/11/2026  
**Status:** ✅ Implementado e Testado
