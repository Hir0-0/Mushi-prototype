# UI_UX_SPEC.md — Redesign de Interface Diegética, Caderno Unificado & Interações — MUSHI

> **Documento-alvo:** `docs/design/UI_UX_SPEC.md`
> **Objetivo:** Eliminar o visual de *"painel cinza de debug"* (`StyleBoxFlat` empilhados, barra fixa de atalhos de teclado, `Label3D` flutuantes e 4 modais desconectados) e substituir por uma **identidade visual coesa de investigação analógica anos 1980**, inspirada na contenção tátil de *Silent Hill 2* / *Signalis* / *Disco Elysium*.

---

## 1. Regras de Ouro da UI (Anti-Slop)

1. **Zero `Label3D` flutuando no mundo 3D:** Nenhum objeto, porta, baú ou NPC exibe texto colorido pairando sobre a cabeça. Toda leitura contextual acontece no **retículo central dinâmico**.
2. **Zero barra permanente de atalhos de debug:** Remover a faixa fixa `"WASD: Mover | Tab: Trocar Sala | F5/F6 | ESC"` da tela de jogo. Controles aparecem apenas no menu de Pausa (`ESC`) e em dicas breves contextuais de 1ª vez (fade automático após 4s).
3. **Um único menu unificado (Caderno do Detetive):** Acabar com 4 janelas separadas que parecem apps diferentes. `[Tab]` (ou `[J]`/`[I]`/`[M]` abrindo direto na aba correspondente) abre o **Caderno do Detetive** em papel pautado amarelado com 4 abas físicas.
4. **Paleta & Tipografia Analógicas Anos 1980:**
   * **Papel / Ficha:** `#E6DEC8` (papel pautado gasto) e `#CBBFA4` (borda dobrada) para o Caderno; `#14171A` (90% opaco) com borda `#594639` / `#8A7E42` para a caixa de diálogo noir e mostrador do HUD.
   * **Tinta:** `#1F1D1A` (texto principal no papel), `#8C2D2D` (carimbo vermelho / alerta / barbante de dedução), `#2B4F38` (mancha *tarashikomi* fúngica), `#E09F3E` (âmbar de destaque).
   * **Tipografia:** 1 fonte **datilografada/monoespaçada vintage** (ex.: *Special Elite* ou *Courier Prime* / pixel serif CC0) para títulos, carimbos, relógio e nomes + 1 fonte **sans/serif limpa legível** para corpo de diálogos e pistas (suportando acentos `pt-BR`/`fr`/`es` e fallback para `jp`).

---

## 2. Tela de Exploração Limpa (`GameHUD` Redesenhado)

### 2.1 Layout da Tela em 1ª Pessoa (90% da Tela Livre para a Atmosfera)

```text
+------------------------------------------------------------------------------+
|  [NOITE 1 · ANOITECER]  Rua Principal (Normal)                               |  <-- Carimbo discreto
|                                                                              |      (canto sup. esq.)
|                                                                              |
|                                     ( )                                      |  <-- Retículo dinâmico
|                         [E] Entrar — The Rusty Lantern                       |      (só aparece c/ alvo)
|                                                                              |
|                                                                              |
| +-------------------------+                                    [  LANTERNA ] |  <-- Viewmodel 1º plano
| | HP  [████████░░] 80     |                                    [  (mão 2D) ] |      (canto inf. dir.)
| | STM [██████████] 100    |                                    [           ] |
| | SAN [██████░░░░] 62 · L |                                                  |
| +-------------------------+                                                  |
+------------------------------------------------------------------------------+
```

* **Canto Superior Esquerdo (Carimbo de Tempo & Local):** 1 linha compacta em fonte datilografada (`NOITE 1 · ANOITECER — RUA PRINCIPAL`), com ícone minúsculo de Sol/Lua e cor discreta para o estado do distrito (cinza frio = `NORMAL`, âmbar pulsante = `WARNING`, verde-musgo = `CORROMPIDA`).
* **Canto Inferior Esquerdo (Ficha de Estado Analógica):** Bloco compacto (`210px` larg., sem bordas arredondadas modernas — cantos retos/cortados de ficha policial) exibindo **HP**, **Stamina** (só aparece ou destaca quando `< 100%` ou em combate!) e **Sanidade** com selo curto (`LÚCIDO` / `ACTÉON` / `COLAPSO`).
  * *Em `Sanidade < 50%`:* pequena mancha *tarashikomi* esverdeada surge no canto da ficha e o selo `ACTÉON` vibra sutilmente.
  * *Em `Sanidade < 30%`:* vinheta cardíaca pulsa nas bordas da tela.
* **Centro — Retículo Dinâmico (`16×16` px `Nearest-Neighbor`):**
  * **Neutro (sem alvo):** ponto minimalista `4×4` branco a 45% de opacidade.
  * **Mirando em Porta (`InteractiveDoor3D`):** muda para ícone de **Porta** (ou **Cadeado** se trancada) + 1 linha discreta abaixo (`[E] Entrar — The Rusty Lantern` ou `[E] Ir à Cooperativa (+1 Bloco)`).
  * **Mirando em Pista / Documento:** muda para ícone de **Olho/Lupa** + `[E] Examinar Manifesto de Carga`.
  * **Mirando em NPC:** muda para ícone de **Fala** + `[E] Falar — Martha Kowalski`.
  * **Mirando em Foco de Coleta / Item:** muda para ícone de **Mão/Frasco** + `[E] Coletar Esporo Pálido`.
  * **Mira FPS de Combate (`.38`):** retículo em cruz aberta que **contrai** ao firmar fôlego (`1 AP`) e **oscila suavemente** se `Sanidade < 50%`; destaca borda amarela quando sobreposto a **Olhos Compostos** ou **Glândula**.
* **Canto Inferior Direito — Viewmodel 1ª Pessoa:** Sprite 2D pixel art (`256×256`) da mão de John segurando a **Lanterna Analógica** (ou o equipamento selecionado em combate), com balanço suave acoplado ao movimento (*sway* + *headbob*).

---

## 3. O "Caderno do Detetive" Unificado (`DetectiveNotebookUI`)

Substitui visualmente `InvestigationHUD`, `RoguelikeHUD` e `WorldHUD` por **um único caderno aberto sobre fundo escurecido (65% opaco)**, com **4 abas físicas no topo** (atalhos diretos: `[Tab]` última aba, `[J]` Aba 1, `[I]` Aba 2, `[M]` Aba 3, `[K]` Aba 4; `[ESC]` fecha o caderno).

```text
     [ 1. DEDUÇÃO ]  [ 2. PASTA & ITENS ]  [ 3. MAPA & TEMPO ]  [ 4. 12 VOZES ]
+==================================================================================+
|  PÁGINA ESQUERDA (Papel Pautado #E6DEC8) |  PÁGINA DIREITA (Cortiça / Dossiê)    |
|                                          |                                       |
|  • Lista de Pistas / Itens / Distritos   |  • Inspecção ampliada (Polaroid /     |
|    com ícone 64x64 e nota datilografada  |    documento / receita / mapa)        |
|                                          |  • Botões de ação contextuais         |
|  • Em Sanidade < 50%: manchas verdes     |    (Combinar / Usar / Sintetizar)     |
|    nas margens e notas riscadas à mão    |                                       |
+==================================================================================+
```

### Detalhamento das 4 Abas
1. **Aba 1 — Quadro de Dedução (`[J]`):**
   * Esquerda: lista de **Pistas Físicas & Químicas** coletadas (estilo recortes de papel presos com clipe).
   * Direita: **Mesa de Combinação** com 2–3 espaços de alfinete ligados por linha vermelha tracejada (barbante) + botão `[Conectar Pistas]` + histórico de deduções validadas.
   * *Efeito Letes (Álcool):* se John bebeu uísque, a conexão apagada aparece visualmente como uma **mancha borrada de tinta/álcool** com a nota *"Lembrança turva — releia as provas físicas"*.
2. **Aba 2 — Pasta & Inventário (`[I]`):**
   * Esquerda: grade limpa `4×4` de ícones pixel art `64×64` separados por categoria visual (**Equipamentos** | **Provas** | **Espécimes & Insumos** | ***Phármakon***).
   * Direita: ficha do item selecionado (ilustração ampliada, descrição noir, custo colateral de *Phármakon* em vermelho) + botões `[Usar]` e `[Combinar A + B]`. *(Na Bancada de Síntese do Bar, abre direto a versão Bancada com receitas disponíveis!)*
3. **Aba 3 — Mapa de Ashpine & Relógio (`[M]`):**
   * Esquerda: **Mapa ilustrado em papel dobrado** dos 6 distritos (Ato 1 mostra Ashpine + zonas do Hub/Cooperativa/Encosta; ao entrar em zona procedural do Ciclo 4, exibe o rascunho a lápis das salas conectadas).
   * Direita: **Carimbo do Relógio (`Dia/Noite` + bloco atual)**, lista de status dos distritos (`NORMAL` / `WARNING` / `CORROMPIDA`), último boletim registrado da Rádio AM 91.4 e **seletor discreto de Idioma** (`pt-BR` | `en` | `fr` | `jp` | `es`).
4. **Aba 4 — As 12 Vozes (`[K]`):**
   * 4 colunas (Intelecto, Psique, Físico, Motor) com os 12 nomes canônicos, ícones `64×64`, nível atual e estado (`LÚCIDA` em tinta preta vs. **`CONTAMINADA — ACTÉON`** em texto trêmulo verde-oliva quando `Sanidade < 50%`).

---

## 4. Interface de Diálogo Noir em 1ª Pessoa

* **Câmera:** Permanece em 1ª pessoa olhando para o sprite billboard do NPC (com leve aproximação suave de FOV `75° → 62°` para intimidade).
* **Caixa no Terço Inferior (`altura ~240px`):**
  * **Esquerda:** Retrato `128×128` pixel art em moldura de foto polaroid/ficha policial (muda de expressão ou mostra estágio de mutação).
  * **Centro-Direita:** Nome datilografado em âmbar `#E09F3E` + fala curta (máx. 3 linhas por bloco — sem muralha de texto!) + até 4 escolhas limpas abaixo com indicação clara de **Camada 2 (ícone de prova física)** ou **Teste de Skill (`[Zumbido de Colmeia]`)**.
  * **Intervenção das 12 Skills:** Aparece como um **cartão lateral estreito** (estilo coluna de *Disco Elysium*, mas contida em 2 linhas) com o ícone da skill. Se `Sanidade < 50%`, a borda ganha textura *tarashikomi* e selo `[ACTÉON — HIPÓTESE CONTAMINADA]`.

---

## 5. Interface de Combate 1ª Pessoa (`CombatHUD` Redesenhado)

* **Topo (Minimalista):** Apenas faixa fina com `TURNO 1 · SEU TURNO` (ou `TURNO DO ENXAME`) + nome e **estado de carapaça** do alvo sob a mira (`Operário Mutante · Quitina Fechada · Olhos Expostos`).
* **Base (Barra Analógica de 5 Slots + AP):**
  * **AP exibido como 4 marcadores físicos** (fichas/cápsulas âmbar acesas vs. apagadas — leitura instantânea sem precisar ler `"AP: 3/4"`!).
  * **5 slots fixos de Equipamento (`[1] .38` · `[2] Lanterna` · `[3] Barra` · `[4] Kit Extração` · `[5] Fôlego/Recarga`)** com ícones `64×64` + atalho rápido **`[Q]` para Compostos *Phármakon*** do inventário + botão **`[Espaço]` Passar Turno**.
  * **Viewmodel em 1º Plano:** Trocar entre slots `1..4` troca imediatamente o sprite da mão de John no canto inferior direito!
  * **Log de Combate Contido:** Máximo de **2 linhas** com fade suave acima da barra (em vez de uma caixa gigante tampando a tela).

---

## 6. Puzzle Analógico Diegético (Cadeado `84-07-TK` da Cooperativa)

Ao interagir com `obj_coop_locked_cabinet` na Cooperativa, abre um **overlay simples e tátil** no centro da tela:
* Imagem/moldura de cadeado industrial metálico com **3 discos clicáveis** (`[84]` · `[07]` · `[TK]`), bilhete rasgado pregado ao lado (*"Ano da posse da cratera / Lote de quinta-feira / Último ponto sem baixa"*) e botão `[Girar Tranca]` com som metálico real de clique por disco.
* Zero necessidade de digitar código em caixa de texto genérica!
