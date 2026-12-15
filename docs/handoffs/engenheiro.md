# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-15 (Consolidação Canon Master v4 `807ba07` — Plano de 3 Patches: `#12` → `#10` → `#13`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Patch 1 Canon v4 (`Issue #12`) liberado para proposta técnica REA.** Todos os demais chats (Bug Fix, Assets e Criativo) estão em **standby** (execução 100% sequencial, CI verde em `807ba07`).
- **Trilha oficial de 3 Patches Canon Master v4 (executar 1 por vez):**
  1. **TAREFA ATUAL — Patch 1 — Issue [#12](https://github.com/Hir0-0/Mushi-prototype/issues/12) (Baixa complexidade):** Dados, lore, puzzle `84-07-TK` → **`74-09-13`** (3 discos numéricos), itens de ritual (chiclete/café 2,5 colheres), `.38` (`2+4` balas), dedução de 3 pistas (`deduction_mines_origin`) e paridade L10N nos 5 idiomas (`DIALOGUES/demo_ato1_completo.md`).
  2. **PRÓXIMA — Patch 2 / Frente B — Issue [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) (Alta complexidade):** Refatoração de `systems/combat/` de turnos/AP para **Combate Tempo Real estilo *Sulfur*** (tiro/recarga manual `[R]`, corpo a corpo, esquiva com Stamina, `[Q]` *Phármakon*, extração segurando `[E]`, contagem PTSD `[C]` `15→0`, *gore* `#6B1D24`) + **Redesign UI/UX v2.0** (sem AP, `DetectiveNotebookUI` 4 abas, retículo `80×16`, viewmodels `vm_*`, retratos `por_*`, shader Bayer 4×4).
  3. *(Janela dedicada de Bug Fix pós-Patch 2)*
  4. **DEPOIS — Patch 3 — Issue [#13](https://github.com/Hir0-0/Mushi-prototype/issues/13) (Média/Alta complexidade):** **Tempo Híbrido** (tick tempo real pausável em `WorldClock` + saltos em blocos), Cena 1 no Sedã, novos interiores **Motel Hub (Quarto 4 + Minigame 1)** e **Delegacia (3 rotas)**, **Minigame 2** no Bar e evolução da trilha para **Entrada das Minas Abandonadas** (vagonetas + Infectado Estágio 3 + Casulo pulsando).

## Contexto importante que você precisa saber (Patch 1 — Issue `#12`)
- **Documentos oficiais obrigatórios (`807ba07`):**
  - `docs/design/CANON_MASTER.md`
  - `docs/design/DIALOGUES/demo_ato1_completo.md` (roteiro oficial completo das Cenas 1–5)
  - `docs/design/ROOMS/galpao_cooperativa.md` (especificação exata do código `74-09-13`)
  - `docs/design/ITEMS_AND_SYNTHESIS.md` (v3)
- **Pontos técnicos essenciais do Patch 1 (`#12`):**
  1. **Cadeado `74-09-13` (3 discos numéricos):** atualizar `coop_padlock_puzzle.gd`, `padlock_puzzle_overlay.gd` e os 3 objetos de pista em `coop_shed_builder.gd` (Ano `74`, Lote `09`, Total `13`), mantendo dica contaminada falsa sob Sanidade `< 50%` (*Actéon*) sem alterar a combinação válida `74-09-13`.
  2. **Dedução de 3 pistas (`InvestigationJournal`):** o roteiro v4 (§5.2) exige conectar manualmente `Carta Amassada` + `Autorizações da Estrada Única` + `Fichas dos Desaparecidos` → `deduction_mines_origin`. Adicionar suporte limpo (aditivo/retrocompatível) a receitas de **3 pistas** além das receitas de 2 pistas existentes, sem quebrar nenhum teste unitário do Ciclo 3 nem o efeito *Letes* (uísque apagando 1–2 conexões).
  3. **Itens de ritual & munição `.38` (`2+4`):** registrar `chewing_gum`, `coffee_cup` (2,5 colheres de açúcar), `ammo_38_cartridge` (4 cartuchos na Delegacia) e ajustar `.38` do Carro para começar com **2 balas**, além das novas pistas (`clue_delayed_postmark`, `clue_dream_buzz`, `clue_precinct_truck_permits`, `clue_thursday_trucks`).
  4. **Localização Híbrida (`locales/ui_strings.csv` + 5 `narrative.json`):** manter **100% de paridade de chaves** entre `pt-BR`, `en`, `fr`, `jp`, `es`, sem strings vazias e com fallback fail-closed `[MISSING:key]`.
  5. **Sem bump de schema:** manter `schema_version = 4` (toda a atualização de itens/pistas/deduções cabe em `inventory`, `clues`, `deductions` e `dialogue_flags` já existentes).

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico do Patch 1 (`#12`)** e receber aprovação do Diretor/PO.
- **Separar estritamente os 3 Patches:** NÃO começar a refatoração de combate tempo real *Sulfur* nem o redesign UI v2.0 (`#10`) nem o Tempo Híbrido / Motel / Delegacia (`#13`) dentro do Patch 1 (`#12`).
- **CI e Regressão:** suíte GUT headless completa verde (0 falhas, 0 nós órfãos).

## Referência às issues atribuídas
- **Ativa (1ª):** [#12](https://github.com/Hir0-0/Mushi-prototype/issues/12) — `[Canon v4 — Patch 1] Dados, Lore, Puzzle 74-09-13, Itens de Ritual, Dedução 3 Pistas & L10N do Roteiro Ato 1`.
- **Seguinte (2ª):** [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) — `[Canon v4 — Patch 2 / Frente B] Combate Tempo Real estilo Sulfur (sem AP) + Redesign UI/UX v2.0, Caderno Unificado & Viewmodels 2D`.
- **Depois (3ª):** [#13](https://github.com/Hir0-0/Mushi-prototype/issues/13) — `[Canon v4 — Patch 3] Tempo Híbrido, Motel Hub (Quarto 4 + Minigame 1), Delegacia (3 Rotas), Entrada das Minas + Casulo & Minigame 2 no Bar`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não mexer em `systems/combat/` (reservado para o Patch 2 `#10`).
- Não editar `project.godot`, `docs/design/*`, `assets/final/*`, `assets_manifest.json`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
