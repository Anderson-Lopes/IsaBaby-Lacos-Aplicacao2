# 🧪 TESTE PLAN - IsaBaby Laços v1.0.0

## Visão Geral

Este documento define os testes necessários para validar:
1. ✅ Autenticação administrativa
2. ✅ Funcionalidade de personalização
3. ✅ Proteção de segurança
4. ✅ Integração com WhatsApp

**Total de Testes**: 42 casos
**Tempo Estimado**: 2-3 horas (manual)
**Ambiente**: Staging/Produção no Vercel

---

## 1️⃣ TESTES DE AUTENTICAÇÃO (8 casos)

### T1.1: Login com Email Administrativo Autorizado
```
Precondição: Admin não autenticado
Passos:
  1. Acessar /admin ou clicar em "Acesso administrativo"
  2. Inserir email: isa.baby.lacos.e.mimos@gmail.com
  3. Inserir senha: (a que foi configurada no bootstrap)
  4. Clicar em "Entrar"
Resultado Esperado:
  ✅ Login bem-sucedido
  ✅ Redirecionado para dashboard de admin
  ✅ Nome de usuário exibido
  ✅ Opção de logout disponível
```

### T1.2: Primeiro Acesso - Criação de Senha
```
Precondição: Novo admin criado via bootstrap com must_change_password=true
Passos:
  1. Fazer login com email autorizado
  2. Receber prompt de "Defina uma nova senha"
  3. Inserir nova senha (12+ caracteres, maiúsculas, minúsculas, números, símbolos)
    Exemplo: "NovoAdmin2024!@"
  4. Confirmar senha
  5. Clicar em "Salvar nova senha"
Resultado Esperado:
  ✅ Senha alterada com sucesso
  ✅ must_change_password removido
  ✅ Acesso ao dashboard liberado
  ✅ Logout + login com nova senha funciona
```

### T1.3: Confirmação de Email
```
Precondição: Admin fez primeiro login e criou senha
Passos:
  1. Verificar se email de confirmação foi recebido
  2. Clicar no link de confirmação no email
  3. Verificar se redirecionado para app
Resultado Esperado:
  ✅ Email marcado como confirmado em auth.users
  ✅ Admin pode fazer login sem problemas
  ✅ Sem mensagens de "email não confirmado"
```

### T1.4: Segundo Acesso com Senha Cadastrada
```
Precondição: Admin já completou primeira senha
Passos:
  1. Fazer logout
  2. Fazer login com mesmo email e nova senha
  3. Verificar dashboard
Resultado Esperado:
  ✅ Login bem-sucedido
  ✅ Sem prompt de mudança de senha
  ✅ Acesso direto ao dashboard
```

### T1.5: Recuperação de Senha
```
Precondição: Admin esqueceu a senha
Passos:
  1. Na tela de login, clicar em "Esqueci minha senha"
  2. Inserir email: isa.baby.lacos.e.mimos@gmail.com
  3. Clicar em "Enviar link de recuperação"
  4. Verificar caixa de entrada (incluir spam)
  5. Clicar no link recebido
  6. Inserir nova senha
  7. Confirmar
Resultado Esperado:
  ✅ Email de recuperação recebido
  ✅ Link funciona e redireciona
  ✅ Senha alterada com sucesso
  ✅ Novo login com nova senha funciona
```

### T1.6: Tentativa de Login com Email Diferente
```
Precondição: Usar email não autorizado
Passos:
  1. Acessar tela de login
  2. Inserir email: outro.email@gmail.com
  3. Inserir qualquer senha
  4. Clicar em "Entrar"
Resultado Esperado:
  ❌ Login rejeitado
  ✅ Mensagem: "Email ou senha inválidos" (genérica)
  ✅ Sem enumeration: Não revelar se email existe
```

### T1.7: Tentativa de Acessar Rota Admin Sem Autenticação
```
Precondição: Sem sessão de autenticação
Passos:
  1. Acessar https://isa-baby-lacos-aplicacao2.vercel.app/admin
     (simulado com tela de novo produto sem auth)
  2. Verificar se redireciona para login
Resultado Esperado:
  ✅ Sem acesso ao formulário de novo produto
  ✅ Redirecionado para página de login ou catálogo
  ✅ Sem exposição de dados administrativos
```

### T1.8: Tentativa de Elevar Privilégios
```
Precondição: Cliente anônimo ou autenticado como customer
Passos:
  1. Abrir DevTools (F12) > Console
  2. Executar: localStorage.setItem('user_role', 'admin')
  3. Recarregar página
  4. Tentar criar novo produto via endpoint
  5. Executar no console:
     ```js
     const data = { name: 'Test', role: 'admin' };
     fetch('/update-profile', { method: 'POST', body: JSON.stringify(data) })
     ```
Resultado Esperado:
  ❌ Acesso negado
  ✅ Erro: "Only administrators can manage products"
  ✅ Sem mudança de role no banco
  ✅ Validação backend bloqueou (não frontend)
```

---

## 2️⃣ TESTES DE PERSONALIZAÇÃO (10 casos)

### T2.1: Cadastro de Produto SEM Personalização
```
Precondição: Admin logado
Passos:
  1. Clicar em "Novo Cadastro"
  2. Preencher campos (nome, modelo, preço, etc)
  3. Toggle "Permitir personalização com nome?" = OFF
  4. Clicar em "Cadastrar produto"
Resultado Esperado:
  ✅ Produto salvo
  ✅ allow_personalization = false no banco
  ✅ No catálogo: Não exibe seletor de personalização
```

### T2.2: Cadastro de Produto COM Personalização
```
Precondição: Admin logado
Passos:
  1. Clicar em "Novo Cadastro"
  2. Preencher campos
  3. Toggle "Permitir personalização com nome?" = ON
  4. Clicar em "Cadastrar produto"
Resultado Esperado:
  ✅ Produto salvo
  ✅ allow_personalization = true no banco
  ✅ No catálogo: Exibe seletor de personalização
```

### T2.3: Edição do Toggle de Personalização
```
Precondição: Produto criado SEM personalização
Passos:
  1. Clicar em editar produto
  2. Ativar toggle "Permitir personalização com nome?"
  3. Salvar mudanças
  4. Verificar no catálogo
Resultado Esperado:
  ✅ Toggle salvo
  ✅ allow_personalization = true
  ✅ Seletor de personalização agora visível no catálogo
```

### T2.4: Exibição Correta no Catálogo
```
Precondição: Dois produtos: um com, um sem personalização
Passos:
  1. Ir ao catálogo
  2. Clicar em produto COM personalização
  3. Verificar seção "Personalize seu laço"
  4. Voltar ao catálogo
  5. Clicar em produto SEM personalização
  6. Verificar se NÃO exibe seção de personalização
Resultado Esperado:
  ✅ Produto COM personalização: Seção visível, campos preenchíveis
  ✅ Produto SEM personalização: Nenhuma seção de personalização
```

### T2.5: Seleção de Nome + Rosé
```
Precondição: Cliente na tela de detalhes de produto com personalização
Passos:
  1. Campo "Digite o nome para personalizar":
     Inserir "Maria"
  2. Verificar que botões "Rosé" e "Dourado" aparecem
  3. Clicar em "Rosé"
  4. Verificar preview: "Laço com nome 'Maria' em acabamento Rosé"
  5. Clicar em "Adicionar ao pedido"
Resultado Esperado:
  ✅ Nome salvo em CartItem.personalizedName = "Maria"
  ✅ Acabamento salvo em CartItem.personalizationFinish = "Rosé"
  ✅ Exibido preview correto
  ✅ Item adicionado ao carrinho
```

### T2.6: Seleção de Nome + Dourado
```
Precondição: Cliente na tela de detalhes
Passos:
  1. Inserir nome "João"
  2. Clicar em "Dourado"
  3. Verificar preview
  4. Adicionar ao carrinho
Resultado Esperado:
  ✅ personalizedName = "João"
  ✅ personalizationFinish = "Dourado"
  ✅ Carrinho exibe ambos
```

### T2.7: Validação - Nome Vazio
```
Precondição: Cliente na tela de detalhes
Passos:
  1. Deixar campo de nome em branco
  2. Tentar clicar em "Rosé"
Resultado Esperado:
  ❌ Botão "Rosé" desabilitado ou cinza
  ✅ Mensagem: "Informe o nome antes de selecionar o acabamento"
  ❌ Não permite adicionar ao carrinho
```

### T2.8: Validação - Nome Acima de 30 Caracteres
```
Precondição: Cliente na tela de detalhes
Passos:
  1. Inserir nome com 40 caracteres:
     "MariaMariaMariaMariaMariaMariaMariaMaria"
  2. Verificar campo
  3. Tentar selecionar acabamento
Resultado Esperado:
  ✅ Campo truncado a 30 caracteres ou rejeitado
  ✅ Mensagem: "O nome não pode exceder 30 caracteres"
  ❌ Não adiciona ao carrinho se > 30
```

### T2.9: Validação - HTML/Scripts no Nome
```
Precondição: Cliente na tela de detalhes
Passos:
  1. Inserir: "<script>alert('hack')</script>"
  2. Tentar selecionar acabamento
Resultado Esperado:
  ❌ Rejeitado
  ✅ Mensagem: "O nome não pode conter HTML ou scripts"
  ❌ Não adiciona ao carrinho
  ✅ No banco: Sem execução de script (validação trigger)
```

### T2.10: Persistência no Carrinho
```
Precondição: Produto com personalização adicionado ao carrinho
Passos:
  1. Adicionar produto: "Laço Rosé / Nome: Sofia"
  2. Ir para o carrinho
  3. Verificar if personalização foi salva
  4. Recarregar a página (F5)
  5. Verificar se personalização persiste
  6. Ir para WhatsApp checkout
  7. Verificar if personalização aparece na mensagem
Resultado Esperado:
  ✅ Carrinho exibe: "Nome personalizado: Sofia" e "Acabamento: Rosé"
  ✅ Após reload: Dados ainda lá
  ✅ WhatsApp inclui personalização
```

---

## 3️⃣ TESTES DE SEGURANÇA (12 casos)

### T3.1: Acesso Anônimo a Operações de Admin Bloqueado
```
Precondição: Sem autenticação
Passos:
  1. Abrir DevTools > Network
  2. Tentar criar produto:
     ```js
     const response = await fetch('/rpc/save_product_with_gallery', {
       method: 'POST',
       body: JSON.stringify({...})
     });
     console.log(response.status);
     ```
  3. Verificar resposta
Resultado Esperado:
  ❌ Status: 403 (Forbidden) ou erro de RLS
  ✅ Sem criação de produto
  ✅ Mensagem: "Only administrators can manage products"
```

### T3.2: RLS Policies via API Direta
```
Precondição: Cliente A e Cliente B (contas diferentes)
Passos:
  1. Cliente A: Criar pedido
  2. Cliente B: Tentar ler pedido de A via API:
     ```js
     const { data, error } = await supabase
       .from('orders')
       .select('*')
       .eq('id', '<order_id_of_A>');
     ```
  3. Verificar se erro ocorre
Resultado Esperado:
  ✅ error = RLS policy violation
  ❌ Sem retorno de dados de outro cliente
  ✅ RLS enforces: auth.uid() = user_id
```

### T3.3: Manipulação de Preço Bloqueada
```
Precondição: Produto com preço R$ 50,00
Passos:
  1. Cliente cria carrinho com preço alterado no localStorage:
     ```js
     localStorage.setItem('isababy.cart.v1', JSON.stringify([{
       ...,
       unitPrice: 10.00,  // Alterado para 10
       total: 10.00
     }]));
     ```
  2. Ir ao checkout via WhatsApp
  3. Verificar preço no pedido no banco
Resultado Esperado:
  ✅ No banco (order.total): Preço correto R$ 50,00
  ❌ Não R$ 10,00 (cliente não conseguiu manipular)
  ✅ Validação RPC create_guest_order recalcula total
```

### T3.4: Acesso a Dados de Outro Cliente Bloqueado
```
Precondição: Dois clientes (A e B) com pedidos diferentes
Passos:
  1. Cliente A vê apenas seus pedidos
  2. Cliente B tenta via DevTools:
     ```js
     const { data } = await supabase
       .from('orders')
       .select('*')
       .neq('user_id', auth.uid());
     ```
  3. Verificar if retorna dados
Resultado Esperado:
  ❌ Error: RLS policy violation
  ✅ Sem dados de outros clientes
  ✅ RLS policy: select_own_orders valida
```

### T3.5: Upload de Arquivo Inválido Bloqueado (não-admin)
```
Precondição: Cliente anônimo ou customer
Passos:
  1. Tentar fazer upload para storage.product-images via API:
     ```js
     const { data, error } = await supabase.storage
       .from('product-images')
       .upload('test.txt', new Blob(['teste']));
     ```
  2. Verificar resposta
Resultado Esperado:
  ❌ Error: 403 Forbidden ou RLS violation
  ✅ Upload rejeitado
  ✅ Policy: admins_upload_product_images bloqueia
```

### T3.6: Ausência de Secrets no Bundle Frontend
```
Precondição: Build de produção gerado
Passos:
  1. Executar: npm run build
  2. Descomprimir dist/assets/index-*.js
  3. Buscar por strings:
     - "SUPABASE_SERVICE_ROLE_KEY"
     - "ADMIN_INITIAL_PASSWORD"
     - "sk_live_" (secrets Stripe, etc)
  4. Verificar source map (se presente)
Resultado Esperado:
  ✅ ZERO menções de service role key
  ✅ ZERO passwords em bundle
  ✅ Apenas VITE_SUPABASE_ANON_KEY e VITE_SUPABASE_URL (públicas)
```

### T3.7: npm audit - Vulnerabilidades Críticas
```
Precondição: Repositório com package.json
Passos:
  1. Executar: npm audit
  2. Verificar relatório
Resultado Esperado:
  ✅ 0 critical vulnerabilities
  ✅ 0 high severity (ideal)
  ⚠️ Aceitar low/medium se necessário (documentar)
```

### T3.8: Teste de XSS - Payload Escapado
```
Precondição: Cliente na tela de novo produto
Passos:
  1. Inserir no nome do produto:
     "<img src=x onerror=\"alert('XSS')\""
  2. Salvar
  3. Verificar no catálogo
  4. Abrir DevTools > Elements
  5. Inspecionar elemento do nome
Resultado Esperado:
  ❌ Sem popup de alert (script não executado)
  ✅ HTML escapado no DOM: &lt;img src=...&gt;
  ✅ React escapa por padrão (JSX)
```

### T3.9: Teste de SQL Injection via API
```
Precondição: Cliente com acesso ao Supabase SDK
Passos:
  1. Tentar construir query vulnerável:
     ```js
     const malicious = "1'; DROP TABLE products; --";
     const { data, error } = await supabase
       .from('products')
       .select('*')
       .contains('name', malicious);
     ```
  2. Verificar se tabela foi dropada
Resultado Esperado:
  ✅ Tabela intacta (não foi dropada)
  ✅ Query parametrizada pelo SDK
  ✅ Sem SQL injection (safe from default)
```

### T3.10: Teste de CSRF - Cookie SameSite
```
Precondição: Verificar cookies de autenticação
Passos:
  1. DevTools > Network > Cookies
  2. Procurar cookies de Supabase Auth
  3. Verificar atributo "SameSite"
Resultado Esperado:
  ✅ SameSite=Lax ou SameSite=Strict
  ❌ SameSite=None (apenas se Secure)
  ✅ Protegido contra CSRF
```

### T3.11: Teste de Brute Force (Rate Limiting)
```
Precondição: Sem rate limiting implementado (planejamento)
Passos:
  1. Enviar 20 tentativas de login em 1 minuto
  2. Verificar se bloqueado
Resultado Esperado:
  ⚠️ PENDENTE (implementar no futuro)
  - Recomendação: Implementar no Supabase Edge Functions
  - Ou no Cloudflare/WAF
```

### T3.12: Teste de Email Enumeration
```
Precondição: Usar 2 emails: um existente, um inexistente
Passos:
  1. Tentar login com email EXISTENTE + senha errada
  2. Verificar mensagem
  3. Tentar login com email INEXISTENTE + qualquer senha
  4. Verificar se mensagem é IGUAL
Resultado Esperado:
  ✅ Ambas retornam: "Email ou senha inválidos"
  ❌ Não diferencia se email existe (genérico)
  ✅ Sem enumeration de contas
```

---

## 4️⃣ TESTES DE INTEGRAÇÃO (5 casos)

### T4.1: Fluxo Completo do Cliente
```
Passos:
  1. Acessar catálogo
  2. Clicar em produto com personalização
  3. Preencher nome e acabamento
  4. Adicionar ao carrinho
  5. Ir para carrinho
  6. Revisar dados
  7. Preencher nome do cliente
  8. Enviar pedido via WhatsApp
  9. Verificar mensagem WhatsApp

Resultado Esperado:
  ✅ Personalização aparece na mensagem WhatsApp
  ✅ Nome, acabamento, preço corretos
  ✅ Sem manipulação de dados
```

### T4.2: Fluxo de Admin - Novo Produto
```
Passos:
  1. Admin faz login
  2. Clica em "Novo Cadastro"
  3. Preenche dados + ativa personalização
  4. Faz upload de imagens
  5. Salva produto
  6. Verifica no catálogo
  7. Cliente testa personalização

Resultado Esperado:
  ✅ Produto criado com allow_personalization=true
  ✅ Imagens disponíveis
  ✅ Cliente consegue personalizar
```

### T4.3: Fluxo de Admin - Editar Produto
```
Passos:
  1. Admin faz login
  2. Encontra produto existente
  3. Clica em editar
  4. Altera toggle de personalização
  5. Altera preço/nome
  6. Salva
  7. Verifica no catálogo

Resultado Esperado:
  ✅ Alterações salvas
  ✅ Clientes já existentes não são afetados
  ✅ Novo cliente vê dados atualizados
```

### T4.4: Persistência de Dados após Reload
```
Passos:
  1. Cliente adiciona produto com personalização ao carrinho
  2. Recarrega página (F5)
  3. Verifica carrinho
  4. Muda de aba e volta
  5. Verifica novamente

Resultado Esperado:
  ✅ Carrinho intacto (localStorage)
  ✅ Personalização persiste
  ✅ Dados disponíveis após logout + login
```

### T4.5: Integração Supabase Auth + RLS
```
Passos:
  1. Admin faz login e cria produto
  2. Admin faz logout
  3. Cliente faz login e vê produto no catálogo
  4. Cliente cria pedido com personalização
  5. Admin faz login e vê pedido (com personalização)

Resultado Esperado:
  ✅ Sem conflito de roles
  ✅ Admin vê todos os pedidos
  ✅ Cliente vê apenas seus pedidos
  ✅ Personalização persiste em toda a jornada
```

---

## 🎬 ROTEIRO DE EXECUÇÃO

### Fase 1: Setup Inicial (30 min)
- [ ] Executar migrations no Supabase
- [ ] Executar bootstrap do admin
- [ ] Configurar variáveis em Vercel
- [ ] Verificar que deploy foi bem-sucedido

### Fase 2: Testes de Autenticação (30 min)
- [ ] Executar T1.1 até T1.8 sequencialmente
- [ ] Registrar qualquer desvio
- [ ] Se erro, revisar DEPLOYMENT_GUIDE

### Fase 3: Testes de Personalização (45 min)
- [ ] Executar T2.1 até T2.10
- [ ] Validar cada campo
- [ ] Testar edge cases

### Fase 4: Testes de Segurança (45 min)
- [ ] Executar T3.1 até T3.12
- [ ] Usar DevTools / scripts fornecidos
- [ ] Documentar resultados

### Fase 5: Integração (20 min)
- [ ] Executar T4.1 até T4.5
- [ ] Teste end-to-end
- [ ] Verificar WhatsApp

### Fase 6: Sign-Off (10 min)
- [ ] Revisar checklist
- [ ] Aprovar deployment
- [ ] Comunicar ao cliente

---

## 📊 Template de Resultado

```markdown
# Teste Execution Report
Data: [DATE]
Versão: 1.0.0
Executor: [NAME]

## Resumo
- Total de Testes: 42
- Passed: [ ]
- Failed: [ ]
- Skipped: [ ]
- Status: [ PASS / FAIL / CONDITIONAL ]

## Detalhes por Categoria
### Autenticação (8 testes)
- T1.1: ✅ PASS
- T1.2: ✅ PASS
...

### Personalização (10 testes)
...

### Segurança (12 testes)
...

### Integração (5 testes)
...

## Problemas Encontrados
1. [Descrever]
   - Impacto: Alto/Médio/Baixo
   - Solução: [ação]
   - Status: [resolvido/pendente]

## Sign-Off
[ ] Aceito para produção
[ ] Aceito com condições
[ ] Rejeitado (revisar)

Assinado por: ______________________
Data: ______________________
```

---

**Versão**: 1.0.0
**Data**: 28 de novembro de 2026
**Status**: 🟢 PRONTO PARA TESTE
