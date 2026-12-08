# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-07 (início do Ciclo 4)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Ciclo 4 liberado para proposta técnica REA.** Ciclo 3 (`#5` + `#2`) foi validado em playtest pelo Diretor e endurecido pelo chat Bug Fix (`52300e2` → `9326118`).
- **Tarefa atual (Prioridade Alta):**
  - **Issue [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3):** `[Ciclo 4] Geração procedural de salas metroidvania, encontros e inventário`.
- **Próximas candidatas (após Ciclo 4 e hardening):**
  - Issue [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) — `[Combate] Pilha de compra/descarte do deck leve e feedback visual/sonoro de acerto em ponto fraco`.
  - Ciclo 5 — Localização híbrida (CSV + JSON) e estados do mundo.

## Contexto importante que você precisa saber
- **5 novos commits do Bug Fix na `main` (`52300e2` → `9326118`) — faça `git pull origin main` e valide GUT headless local antes de iniciar:**
  - `52300e2` — validação fail-closed de escolhas, ordem de sinais e cleanup em `DialogueEngine`.
  - `7bec73c` — limpeza de widgets de diálogo, marcadores de pistas e feedback ao fechar `InvestigationHUD`.
  - `d70522c` — bloqueio de captura de cursor via `ESC` enquanto modal de investigação estiver aberto em `scenes/main.gd`.
  - `69ac109` — movimento travado e investigação desabilitada também durante telas `VICTORY`/`DEFEAT` do combate.
  - `9326118` — quick-load aceita **`F6` e `F9`** em `UnifiedInput`/`GameHUD`/`scenes/main.gd` (para evitar conflito com o `F9` do editor Godot).
- **Escopo essencial do Ciclo 4 (`#3` + `docs/GDD.md` §4/§5.4 + `docs/ROADMAP.md`):**
  1. **Geração procedural determinística por seed (`systems/roguelike/`):** grafo conectado de salas metroidvania (conectividade 100% garantida a partir da origem), com tipos de sala (ex.: entrada segura, exploração/investigação, zona de perigo/encontro, sala de loot) e navegação entre salas integrável ao `SceneRouter` sem quebrar as salas fixas `test_room` e `secondary_room`.
  2. **Encontros aleatórios periódicos e tabela de loot procedural (`systems/roguelike/`):** totalmente determinísticos via `RandomNumberGenerator` com seed explícita; encontros conectáveis ao `CombatManager` e loot gerando itens reais do inventário.
  3. **Sistema de inventário persistente:** itens usáveis no mundo (ex.: recuperar HP/Stamina/Sanidade), combináveis (A + B == B + A, fail-closed) e utilizáveis em combate (integrado ao `CombatManager` ou ação de item) e/ou diálogo (consulta/consumo via hook/flag).
  4. **Persistência retrocompatível (`SaveSchemaMigrator` `v2 -> v3`):** se persistir inventário + seed/estado do mapa procedural em `SaveSlotData`, estender o pipeline fail-closed para `v1 -> v2 -> v3` preservando 100% dos códigos de erro e testes existentes de v1 e v2.
  5. **UI construída via código (`ui/`):** painel de Inventário e indicador/minimapa de salas conectadas seguindo todas as regras consolidadas (`focus_mode = Control.FOCUS_NONE`, cursor liberado + bloqueio de `ESC` quando modal aberto, fechamento limpo em quick-load `F6`/`F9`, troca de sala e combate).
- **Arquitetura REA (`docs/ARCHITECTURE.md`):**
  - Domínio puro (`RefCounted`) em `systems/roguelike/` (e `systems/inventory/` se separado), sem acoplamento com `SceneTree`/UI.
  - Preservar todos os contratos públicos dos Ciclos 1, 2 e 3 (`test_room`, `secondary_room`, `PlayerStats`, `UnifiedInput`, `SaveManager`, `SceneRouter`, `CombatManager`, `MentalSkills`, `InvestigationJournal`, `DialogueEngine`, etc.).

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico** (arquivos, contratos públicos, estratégia `v2 -> v3`, integração com `SceneRouter`/`CombatManager`/`DialogueEngine` e plano de testes GUT) e receber aprovação do Diretor/PO.
- **CI e Regressão:** validar suíte GUT headless completa (novos testes de determinismo, conectividade, loot/encontros, inventário e migração `v1 -> v2 -> v3` + regressão de todos os ciclos anteriores, 0 falhas e 0 órfãos).
- **Commit:** aguardar `"aprovado"` explícito do Diretor antes de commitar na `main`.

## Referência às issues atribuídas
- **Ativa:** [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) — `[Ciclo 4] Geração procedural de salas metroidvania, encontros e inventário`.
- **Futuras (não iniciar neste ciclo):** [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) (evolução do deck/combate), [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) (Mobile UX).

## O que NÃO fazer neste ciclo
- Não quebrar as salas fixas `test_room` / `secondary_room` nem qualquer contrato público dos Ciclos 1, 2 e 3.
- Não iniciar localização completa (Ciclo 5), `#6` (pilha de compra/descarte do combate) nem `#4` (joystick visual mobile).
- Não alterar `project.godot`, `assets_manifest.json`, arquivos existentes em `assets/placeholders/` nem os docs de PO (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*`).
