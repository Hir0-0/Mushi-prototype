# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-07*

## Tarefa atual e próxima tarefa
- **Status atual:** Ciclos 1 e 2 concluídos na `main` (último commit da `main`: `40cbc95`, CI GUT headless **verde**).
- **Próxima tarefa (Prioridade Alta — em ordem):**
  1. **Pré-requisito / Etapa 0 — Issue [#5](https://github.com/Hir0-0/Mushi-prototype/issues/5):** `[Tech Debt] Pipeline de migração de schema no SaveManager (v1 -> v2)`.
  2. **Marco principal — Issue [#2](https://github.com/Hir0-0/Mushi-prototype/issues/2):** `[Ciclo 3] Investigação, 12 skills mentais e motor de diálogo stub`.

## Contexto importante que você precisa saber
- **Rodada recente do Bug Fix (`833782d` → `40cbc95`):** antes de iniciar qualquer implementação, faça `git pull origin main` e considere as mudanças recentes:
  - `systems/save/save_slot_data.gd` e `scripts/player_stats.gd` agora fazem **validação estrita de tipos de campos JSON** (`524c296`). A migração v1 → v2 em `#5` deve preservar esse comportamento *fail-closed*.
  - `scenes/main.gd` agora encerra combate ativo e valida a cena no quick-load (`833782d`), trata fallback de alvo morto (`75a046e`) e reinicia combate a partir de derrota (`79ab1e2`).
  - `ui/combat_hud.gd` desabilita foco de teclado nos botões (`21e587f`) e limpa indicador de mira/controles ao encerrar combate (`b552f6c`).
  - `systems/combat/combat_manager.gd`, `enemy_target_3d.gd` e `fps_aim_caster.gd` receberam validações extras (`1743651`, `40cbc95`).
- **Assets (`bf22774`):** existe um manifesto em `assets_manifest.json` sincronizado com o Google Drive pelo chat Assets. Caso o Ciclo 3 adicione arquivos de placeholder em `assets/placeholders/`, mantenha nomes em `snake_case` e sinalize no resumo final para o PO acionar `update_manifest` no chat Assets.
- **Arquitetura REA (`docs/ARCHITECTURE.md`):**
  - Modelos de domínio em `systems/investigation/` e `systems/dialogue/` devem ser `RefCounted` puros (dependências fluindo para dentro, sem acoplamento com `SceneTree`/UI).
  - Cenas e UIs construídas via código (`Node.new()` / `add_child()`).
  - Contratos públicos dos Ciclos 1 e 2 são estáveis e não podem ser quebrados.

## Restrições específicas deste ciclo
- **Fluxo obrigatório:** apresente primeiro uma **proposta de plano técnico** (arquivos, contratos públicos, estratégia de migração v1→v2 e plano de testes GUT) e aguarde aprovação antes de implementar.
- **CI e Regressão:** toda a suíte GUT headless (Ciclo 1 + Ciclo 2 + novos testes do Ciclo 3) precisa passar em `--headless --rendering-driver dummy`.
- **Commit:** aguarde aprovação explícita antes de commitar na `main`.

## Referência às issues atribuídas
- [#5](https://github.com/Hir0-0/Mushi-prototype/issues/5) — `[Tech Debt] Pipeline de migração de schema no SaveManager (v1 -> v2)` (executar primeiro ou integrado como base do Ciclo 3).
- [#2](https://github.com/Hir0-0/Mushi-prototype/issues/2) — `[Ciclo 3] Investigação, 12 skills mentais e motor de diálogo stub`.
- Futuro (não iniciar agora): [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) (evolução do combate), [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) (Ciclo 4 procedural), [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) (Mobile UX).

## O que NÃO fazer neste ciclo
- Não quebrar nem alterar assinaturas públicas estáveis dos Ciclos 1 e 2 (`PlayerStats`, `UnifiedInput`, `SaveManager`, `SceneRouter`, `CombatManager`, etc.) — apenas adições retrocompatíveis.
- Não iniciar geração procedural de salas/inventário (Ciclo 4 — `#3`) nem localização completa (Ciclo 5).
- Não alterar arquivos de placeholders já catalogados em `assets/placeholders/` nem editar `assets_manifest.json` (domínio do chat Assets).
- Não iniciar `#6` (deck/feedback de combate) antes do fechamento do Ciclo 3.
