# CREATIVE_CYCLES.md — Planejamento de Ciclos Criativos & Mapa de Patch Canon v4 — MUSHI

> **Documento-alvo:** `docs/design/CREATIVE_CYCLES.md`
> **Função:** Alinhar as entregas criativas (`docs/design/`) aos ciclos técnicos do PO (`docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`) e ao pipeline de arte (`docs/ASSETS_NEEDED.md`).

---

## 1. Mapa de Sincronia (Criativo ↔ Técnico)

| Marco Técnico (`ROADMAP.md` / `main`) | Estado Técnico | Marco Criativo Correspondente | Status / Impacto |
| :--- | :--- | :--- | :--- |
| Ciclos 1–5 + `#6` + `#8` + `#11` (26 PNGs integrados) + **Frente A `#9`** (4 salas-âncora & `InteractiveDoor3D`, HEAD `bf41649`) | **Concluídos (CI Verde)** | Ciclos Criativos 0–1 + Etapa Criativa 01 (`cc797c6`, `92d2c8b`, `fcc1d4f`) | Base jogável FPS + 26 assets + 4 salas físicas no ar. |
| **Patch de Alinhamento Canon v4** *(Novo — Pós-Entrevista Rodadas 1–6)* | **Pronto para triagem & fatiamento pelo PO** | **Atualização Canon Master v4** *(2026-12-15)* | **Atenção PO (Ver §5):** mistura patches leves de texto/lore com **3 mudanças estruturais grandes** (Combate *Sulfur* tempo real sem AP, Tempo Híbrido e Vertical Slice com Motel Hub + Delegacia/Minas). |
| **Frente B (`#10`)** — UI Diegética ("Caderno do Detetive") | Pendente (deve absorver Canon v4: sem barra de AP, com PTSD `15→0` e Relógio Híbrido) | `UI_UX_SPEC.md` (alinhar pós-decisão de patch do PO) | Evita retrabalho: já desenhar `CombatHUD` para **tempo real *Sulfur*** em vez de turnos/AP! |

---

## 2. Histórico de Ciclos Concluídos
* **Ciclo Criativo 0 (`cc797c6`):** Fundação de `docs/design/` (10 documentos base + Auditoria Anti-Slop v1).
* **Ciclo Criativo 1 (`92d2c8b`):** 4 plantas em `ROOMS/`, diálogos do Hub/Rádio/Telefone e `CYCLE5_PACING_AND_L10N.md`.
* **Etapa Criativa 01 (`fcc1d4f`):** Blueprint da Demo MVP (`DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`, `UI_UX_SPEC.md`, `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md` — 26 assets gerados e integrados em `1572ed7` + Frente A `#9` em `bf41649`).

---

## 3. Consolidação Canon Master v4 & Vertical Slice Ato 1 — 2026-12-15 *(Concluída — Pronta para Patch do PO)*

### Documentos Consolidados em `docs/design/` (Zero Duplicação)
- [x] `CANON_MASTER.md` *(novo)* — fonte única de verdade das 6 rodadas de entrevista criativa.
- [x] `NARRATIVE_BIBLE.md` (v4) + `ENREDO_3_ATOS_COMPLETO.md` *(novo)* — John Mercer completo (PTSD `15→0`, afastamento de 10 anos / caso da menina de 9 anos, café 2,5 colheres, chiclete), *Athropodaceae Insectaria*, hiperoxigenação, Ciclo Clínico de 3 Dias + Casulo, **Rainha Emily**, roteiro cena a cena dos 3 Atos e **4 Finais**.
- [x] `CHARACTERS.md` (v4) — nomes anos 1980 já integrados na `main` preservados + novas facções (**Diretor Corporativo**, **Chefe de Segurança**), **Descendente dos Povos Originários**, **Padre** e **Minerador Antigo**.
- [x] `GAMEPLAY.md` (v4) + `ITEMS_AND_SYNTHESIS.md` (v3) — **Combate em Tempo Real estilo *Sulfur*** (sem turnos/AP), **Tempo Híbrido** (pausado durante leitura/diálogo/quadro), **PTSD `15→0` vs. Álcool (*Letes*)**, **Minigames comunitários *Immersive Sim***, `.38` com 2 balas no Carro + 4 na Delegacia, preservando os 12 IDs canônicos de skills e `SanityRules` (`50% / 30%`).
- [x] `LEVEL_DESIGN.md` (v5.1) — absorve todas as **20 fichas completas de Ashpine** (sem arquivo duplicado), **Motel como Hub Principal** e integração de `systems/roguelike/` nas Minas Abandonadas / Floresta / Pátio Industrial.
- [x] `ART_DIRECTION.md` (v2) + `REFERENCES.md` (v2) — *Silent Hill f* × *Sulfur* × *Shroom and Gloom* × *Ovates of the Wheel* + *gore* `#6B1D24`, preservando o pipeline pixel art `128×128` + billboards `256×256` + 4 referências arquitetônicas reais.
- [x] `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` (v2.0) — absorve `DEMO_ATO1_VERTICAL_SLICE.md` (5 áreas jogáveis, reaproveitamento seletivo da Frente A `#9`, puzzle **`74-09-13`**, combate obrigatório *Sulfur* contra Infectado Estágio 3 + Casulo e critérios de aceite DoD).
- [x] `UI_UX_SPEC.md` (v2.0) — remove AP/turnos, especifica HUD contínuo *Sulfur* (tambor `.38` + recarga manual + `[Q]` *Phármakon* + `[C]` Contagem `15→0`), Relógio Híbrido, Caderno do Detetive (4 abas), cadeado numérico **`74-09-13`** e overlays dos 2 minigames comunitários.
- [x] `DIALOGUES/demo_ato1_completo.md` *(novo)* + `DIALOGUES/bar_local.md` (v4) + `ROOMS/galpao_cooperativa.md` (`74-09-13`) — roteiro completo jogável das 5 cenas do Ato 1 100% sincronizado.

---

## 4. Mapa de Impacto de Patch para o PO (3 Camadas Recomendadas)

Para o PO fatiar a migração ao Canon v4 sem quebrar a base estável (`bf41649`):

| Camada | Escopo Técnico | Complexidade | O que Reaproveita da `main` (`bf41649`) |
| :--- | :--- | :---: | :--- |
| **Patch 1 — Dados, Lore, Puzzle `74-09-13` & L10N** | Atualizar `GDD.md`, `act1_demo_data.gd`, `coop_padlock_puzzle.gd` + `padlock_puzzle_overlay.gd` (`84-07-TK` → `74-09-13` 3 discos numéricos), `locales/*`, itens (`chiclete`/`café`/`.38` 2+4 balas) e textos do Ato 1 (`DIALOGUES/demo_ato1_completo.md`). | **Baixa** | 100% da infraestrutura de diálogos, puzzle overlay e L10N. |
| **Patch 2 — Refatoração Combate Tempo Real *Sulfur* + UI Frente B (`#10`)** | Substituir turnos/AP em `systems/combat/` por combate FPS tempo real (tiro/recarga manual `[R]`, corpo a corpo, esquiva com Stamina, arremesso rápido `[Q]` de *Phármakon*, extração segurando `[E]`, contagem PTSD `[C]` `15→0`, *gore* `#6B1D24`); construir **Frente B (`#10`)** já seguindo `UI_UX_SPEC.md` v2.0 (sem AP!). | **Alta** *(Refatoração dedicada)* | Reaproveita `PlayerStats` (HP/Stamina/Sanidade), `SanityRules`, `CarapaceState`, `InteractionType`, `FpsAimCaster`, `EnemyTarget3D`, `InventoryManager` e os 4 viewmodels `vm_*`. |
| **Patch 3 — Tempo Híbrido, Motel Hub, Delegacia, Boca das Minas & 2 Minigames** | Adicionar tick em tempo real pausável em `WorldClock`; construir `motel_hub_builder.gd` (Recepção/Quarto 4/Minigame 1) e `precinct_builder.gd` (Delegacia 3 rotas); evoluir `hillside_trail_builder.gd` para **Entrada das Minas** (vagonetas + Estágio 3 + Casulo); adicionar **Minigame 2** no Bar. | **Média/Alta** | Reaproveita `InteractiveDoor3D`, `WorldStateManager`, `main_street_builder.gd`, `bar_local_builder.gd`, `coop_shed_builder.gd` e os 26 PNGs já integrados em `assets/final/`. |
