# ROOM: Galpão de Arquivos da Antiga Cooperativa (*Yohaku* & Puzzle dos 3 Registros)

> **Arquivo:** `docs/design/ROOMS/galpao_cooperativa.md`
> **ID Canônico da Sala:** `coop_archive_shed`
> **Distrito:** 2 — Cooperativa, Delegacia & Central Telefônica (`+1 bloco` na transição saindo do Distrito 1)
> **Tipo:** Sala-Âncora Fixa (Interior investigativo — palco do Puzzle Central do Ato 1)
> **Dimensões Orientativas:** `18m (Norte–Sul) × 14m (Leste–Oeste) × 4.5m (Pé-direito industrial)` — planta retangular com divisória de vidro sujo separando a doca de carga do escritório de arquivos.

---

## 1. Propósito Dramático & Regra do *Ma*

* **Função no Ato 1:** Primeiro espaço de investigação autônoma sem NPCs. Entrega as ferramentas físicas iniciais (**`Barra de Ferro Enferrujada`** e **`Kit de Extração de Esporos`**) e abriga o **Puzzle dos 3 Registros Analógicos** que destrava as **`Fichas dos Desaparecidos`** — prova que rompe o silêncio de Ashpine.
* **Regra do *Ma* (*Yohaku* Espacial):** Galpão silencioso, empoeirado e vazio de gente. A luz entra apenas por janelas altas de vidro quebrado, criando grandes zonas de sombra onde só o cone da **Lanterna Analógica** recorta papéis, pastas e manchas químicas. A ausência de música contínua (apenas vento nas telhas de zinco e goteira no ralo) faz cada passo de John soar alto demais.

---

## 2. Planta Estrutural (Vista Superior — 1ª Pessoa)

```text
                       NORTE (Doca de Carga — Portão Metálico Emperrado)
   +-----------------------------------------------------------------------+
   | [I2: Manifesto Lote Químico]             [I4: Ralo c/ Lama Verde]     |
   |  (Sobre tambores enferrujados +          (Pista drenagem dos poços)   |
   |   manchas Tarashikomi no chão)                                        |
   |                                                                       |
   |   [I5: Bancada Ferramentas]              [Foco Coleta: Esporo Pálido] |
   |    (Barra de Ferro Enferrujada)          (Canto úmido — Corrompida)   |
   |                                                                       |
   +-----------[ Passagem Aberta ]-------+=== DIVISÓRIA VIDRO SUJO ========+
   |                                     |                                 |
   |  [I1: Mesa de Triagem]              |   ESCRITÓRIO DE ARQUIVOS        |
   |   (Jornal Local — Perfuração)       |   [I3: Livro de Ponto Agrícola] |
   |                                     |                                 |
   |  [I6: Armário de Campo]             |   [PUZZLE: Arquivo Metálico     |
   |   (Kit de Extração de Esporos)      |    Trancado c/ Cadeado 3 Discos]|
   |                                     |    └─► Fichas dos Desaparecidos |
   +----------------[ D_EXT ]------------+---------------------------------+
                    SUL (Porta Cadeada — Exige Molho de Chaves de Clara)
                    [Spawn P0: 1.5m dentro da porta Sul]
```

---

## 3. Puzzle Central do Ato 1 — Solução Documentada (Sem Auto-Solve)

**Objetivo:** Abrir o **Arquivo Metálico Trancado** no Escritório de Arquivos usando um **cadeado analógico de 3 discos alfanuméricos** (`[Ano-2Dígitos] – [Código-Lote] – [Iniciais]`) para obter as **`Fichas dos Desaparecidos`**.

### As 3 Pistas Físicas Espalhadas no Galpão
1. **Estação `[I1]` — Recorte de Jornal na Mesa de Triagem (`clue_coop_drilling_news`):**
   * Manchete de arquivo local: *"Perfuração na Cratera da Serra completa 10 anos em **84** — Hesperia assume estação experimental"*.
   * **Fragmento 1 (Disco 1 — Ano):** **`84`** *(marcação sublinhada à caneta vermelha pela antiga arquivista)*.
2. **Estação `[I2]` — Manifesto de Carga da Hesperia na Doca (`clue_coop_chemical_batch`):**
   * Guia de entrega manchada de lama verde: *"Descarga noturna autorizada pelo Condado — Lote Experimental **`H-07`** — Destino: Nascente do Vale"*.
   * **Fragmento 2 (Disco 2 — Lote):** **`07`** *(além de liberar pista da assinatura do Xerife)*.
3. **Estação `[I3]` — Livro de Ponto Agrícola no Escritório (`clue_coop_ledger_names`):**
   * Última página antes do fechamento da cooperativa. Apenas uma linha está circulada com a anotação *"subiu aos poços / não retornou — pasta 3"*: **Tomasz Kowalski** (`T.K.`, irmão de Martha!).
   * **Fragmento 3 (Disco 3 — Iniciais):** **`TK`** *(conecta diretamente ao interrogatório de Martha na Interação 2 do Bar!)*.

### Solução & Regra Anti-Slop
* **Combinação exata:** **`84 – 07 – TK`**.
* **Sem tentativa-e-erro cega:** O bilhete colado no arquivo diz *"Ano da posse da cratera / Lote de quinta-feira / Último ponto sem baixa"*. O jogador precisa **ler** os 3 documentos analógicos (e pode cruzá-los no Quadro de Dedução).
* **Erro de Dedução / Sanidade `< 50%`:** Se `ash_memory` ou `mycelium_trail` estiverem contaminadas, a skill sugere um número falso tirado do caso da capital (`86` em vez de `84`). Testar combinação errada produz clique seco e `-3 Sanidade` por frustração/estática, sem travar o puzzle.
* **Recompensa ao abrir:**
  1. **`Fichas dos Desaparecidos`** (item-chave que desbloqueia Camada 2 no Bar e no Xerife).
  2. **`Mapa Rural do Vale`** (abre acesso ao Distrito 3 — Vale Agrícola).
  3. **Gatilho narrativo:** Abrir o arquivo marca o Distrito 2 como "perturbado", elevando a pressão de corrupção (Nora Bell alerta na próxima noite na Rádio AM).

---

## 4. Matriz dos 4 Estados do Mundo (Ciclo 5)

| Dimensão | **Dia / Normal** | **Noite / Normal** | **Dia / Corrompida** | **Noite / Corrompida** |
| :--- | :--- | :--- | :--- | :--- |
| **Luz & Neblina** | Fachos de luz fria pelas janelas altas; poeira visível; leitura fácil sem lanterna. | Escuridão fechada; exige **Lanterna Analógica** acesa para ler papéis e ver a doca. | Neblina esverdeada entrando sob o portão Norte; manchas *tarashikomi* subindo pelas paredes. | Breu total + esporos bioluminescentes no ralo `[I4]`; miasma na metade Norte (`-4 Sanidade` sem filtro). |
| **Objetos & Coleta** | Todos os 3 registros + `Barra de Ferro` + `Kit de Extração` intactos. | Igual ao Dia/Normal, porém reflexos de lanterna destacam melhor a tinta vermelha (`lantern_reflex`). | Brota `Esporo Pálido Comum` no canto Nordeste; água do ralo borbulha. | 1× `Esporo Pálido` + `Filamento Micelial` pendendo do teto próximo à divisória. |
| **Ameaças** | Sem inimigos (investigação pura). | Sem inimigos internos, mas passos pesados ecoam lá fora na saída Sul (tensão *yohaku*). | Sem combate fixo; risco de Sanidade se ficar na doca sem filtro. | **1× Operário Mutante (*Mirmidões*)** vasculhando a doca Norte (repetindo o gesto de carregar sacos vazios). |

---

## 5. Narrativa Ambiental (Sem Diálogo Expositivo)

1. **Ralo da Doca com Lama Verde (`[I4]`):** Uma poça viscosa escorre de um tambor tombado da Hesperia direto para a tubulação que aponta para o Vale Agrícola — contando visualmente a rota de contaminação dos poços antes mesmo de o jogador visitar o Distrito 3.
2. **Xícara de Café Mofada ao Lado do Livro de Ponto (`[I3]`):** O livro ficou aberto no meio de uma frase inacabada, com uma marca de mão seca na divisória de vidro indicando que quem trabalhava ali saiu correndo às pressas.

---

## 6. Pontos Interativos & Costura Sistêmica

| ID do Objeto | Tipo | Entrega / Função | Skills Canônicas | Pilares Costurados |
| :--- | :--- | :--- | :--- | :--- |
| `obj_coop_newspaper` | Pista (`I1`) | `clue_coop_drilling_news` (Disco 1: `84`). | `mycelium_trail` (liga a perfuração à idade das raízes na rua). | Investigação + Puzzle |
| `obj_coop_manifest` | Pista (`I2`) | `clue_coop_chemical_batch` (Disco 2: `07` + rubrica do Xerife). | `badge_voice` (reconhece rubrica oficial do condado). | Investigação + Diálogo |
| `obj_coop_ledger` | Pista (`I3`) | `clue_coop_ledger_names` (Disco 3: `TK` — Kowalski). | `ash_memory` (reconstroi fuga súbita da mesa). | Investigação + Personagens |
| `obj_coop_drain` | Investigável (`I4`) | Pista ambiental `clue_drain_to_wells` (conecta à água dos poços). | `plague_taxonomy` + `subsoil_breath` (detectam solvente orgânico). | Investigação + Level Design |
| `obj_coop_crowbar` | Equipamento (`I5`) | Entrega **`Barra de Ferro Enferrujada`** (slot 3 da barra de combate). | `carapace_and_bone` (avalia peso contundente para quebrar carapaça). | Exploração + Combate |
| `obj_coop_extraction_kit` | Equipamento (`I6`) | Entrega **`Kit de Extração de Esporos`** (slot 4 da barra de combate). | `surgical_hand` (nota seringas de vidro intactas no estojo). | Exploração + Extração |
| `obj_coop_locked_cabinet` | Puzzle | Cadeado `84-07-TK` → **`Fichas dos Desaparecidos`** + **`Mapa Rural`**. | `mycelium_trail` (sugere `86` falso se `Sanidade < 50%`). | Dedução + Sanidade + Gating |

---

## 7. Compatibilidade FPS 1ª Pessoa & Sprites Billboard

* **Divisória de Vidro Sujo:** Permite ao jogador ver o vulto do Operário Mutante na doca Norte (em Noite/Corrompida) antes de cruzar a passagem aberta — criando linha de visão cinematográfica em 1ª pessoa e dando tempo de preparar a `Lanterna` ou recuar.
* **Espaço de Combate (Noite/Corrompida):** A área da doca (`14m × 8m`) dá margem limpa para movimentação com Stamina, posicionamento do sprite billboard longe das paredes laterais e aproximação controlada (`≤ 2.5m`) para extração após atordoamento.
