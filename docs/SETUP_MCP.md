# Configuração do MCP do Godot AI (Web Client)

Este guia mostra como conectar o plugin **Godot AI** ao Antigravity para **visualização e inspeção** opcional do projeto diretamente no seu Godot 4.7.2 local.

> **Nota de fluxo de trabalho:** a implementação principal de código, testes headless e commits acontece diretamente no repositório GitHub. O MCP do Godot é opcional e serve para inspecionar cenas, nós e propriedades ao vivo no editor local.

---

## Pré-requisitos
- Godot **4.7.2** instalado no seu PC.
- Repositório clonado/atualizado localmente (`git pull origin main`).
- Projeto aberto no editor do Godot apontando para o arquivo `project.godot` na raiz do repositório.

---

## Passo a passo

### 1. Instalar o plugin Godot AI via AssetLib
1. Abra o projeto no **Godot 4.7.2**.
2. Na barra superior do editor, clique em **AssetLib**.
3. No campo de busca, procure por **Godot AI**.
4. Selecione o plugin **Godot AI**, clique em **Download** e depois em **Install**.
5. Caso o plugin não seja ativado automaticamente, vá em **Project → Project Settings → Plugins** e marque **Godot AI** como **Enabled**.

> **Importante:** não commite arquivos locais de configuração de credenciais ou cache do plugin MCP caso ele gere arquivos específicos da sua máquina.

### 2. Verificar o servidor MCP no dock do Godot
1. Após ativar o plugin, localize o dock **Godot AI** no editor.
2. O plugin inicia automaticamente o servidor MCP local e exibe o status da porta/endpoint no próprio dock (por exemplo, `Running` / URL local ou comando stdio fornecido pelo plugin).
3. Anote o comando/URL exibido pelo plugin (ele será usado no passo 3).

### 3. Configurar o Antigravity (`~/.gemini/antigravity/mcp_config.json`)
1. Abra (ou crie) o arquivo `~/.gemini/antigravity/mcp_config.json` no seu computador.
2. Adicione a entrada do servidor MCP do Godot dentro de `mcpServers` conforme o modo exposto pelo plugin instalado. Exemplo genérico:

```json
{
  "mcpServers": {
    "godot-ai": {
      "url": "http://127.0.0.1:6505/mcp"
    }
  }
}
```

> Se a versão instalada do **Godot AI** usar transporte `stdio` (comando local) ou outra porta HTTP, substitua o bloco acima exatamente pelo trecho de configuração exibido no dock **Godot AI** do editor.

3. Salve o arquivo e reinicie/recarregue a conexão MCP no cliente do Antigravity.

### 4. Verificar a conexão no dock
1. Volte ao editor do Godot e observe o dock **Godot AI**.
2. Confirme que o status mostra a conexão ativa (cliente conectado) e sem erros de porta.
3. A partir daí, você pode usar o MCP para inspecionar a árvore de cena em tempo real enquanto executa `scenes/main.tscn`.

---

## Solução rápida de problemas
- **Porta ocupada**: altere a porta nas configurações do dock **Godot AI** e reflita o mesmo número em `~/.gemini/antigravity/mcp_config.json`.
- **Plugin não aparece**: confirme que `Project → Project Settings → Plugins` lista o **Godot AI** como habilitado e recarregue o projeto (`Project → Reload Current Project`).
- **Mudanças feitas pelo agente não aparecem no editor**: execute `git pull origin main` no repositório local; o Godot recarregará os scripts automaticamente.
