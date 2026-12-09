# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-09 (janela ativa pós-Ciclo 5 `#7` — `37b851e`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Janela de auditoria e hardening pós-Ciclo 5 (`Issue #7`)** (+ correção de eventuais bugs reportados no playtest manual do Diretor).
- **Engenheiro, Criativo e Assets:** todos em **standby** (0 colisão de arquivos).
- **Tarefa atual:** Fazer `git pull origin main` (`37b851e`, CI verde) e auditar/endurecer os 34 arquivos adicionados/alterados no Ciclo 5 (`6f2da22` → `37b851e`) + achados do Diretor:
  - `systems/world/` (`world_types.gd`, `world_clock.gd`, `world_state_manager.gd`, `world_atmosphere_applier.gd`)
  - `systems/localization/localization_manager.gd` + `locales/ui_strings.csv` + `locales/*/narrative.json`
  - `systems/save/save_schema_migrator.gd`, `systems/save/save_slot_data.gd` (cadeia `v1 → v2 → v3 → v4`)
  - `systems/dialogue/dialogue_engine.gd`, `systems/input/unified_input.gd` (`KEY_L`)
  - `ui/world_hud.gd`, `ui/game_hud.gd`, `scenes/main.gd`

## Contexto importante que você precisa saber
- **Checklist de pontos sensíveis para auditoria (além de eventuais achados do Diretor):**
  1. **Save v4 & `WorldStateManager.import_state()` fail-closed:** payloads corrompidos (`locale` desconhecido, `district_6 != CORRUPTED`, `district_1` inválido, `act_number <= 0`, `night_cycles_elapsed` negativo/fracionário, `district_seeds` inválidos) não podem mutar estado vivo nem deixar o `MainScene` parcialmente restaurado no quick-load (`F6`/`F9`).
  2. **Relógio 4 blocos & Descanso Voluntário (`WorldClock` + `WorldStateManager`):** validação de `location_id` inválido em `rest_at_hub()`, comportamento quando `district_1` entra em `CORRUPTED` (Bar fechado vs Motel aberto), `advance_blocks(<= 0)` fail-closed, e garantia de que `WARNING → CORRUPTED` exija `>= 1` ciclo noturno completo.
  3. **Localização Híbrida (`LocalizationManager` + `locales/*`):** recargas repetidas (`load_all`) sem duplicar/vazar objetos `Translation` no `TranslationServer`, normalização consistente `pt-BR`/`pt_BR` e `jp`/`ja`, JSON corrompido ou valor não-String rejeitado fail-closed, e fallback exato `ativo → en → pt-BR → "[MISSING:" + key + "]"`.
  4. **`WorldHUD` + `MainScene` + `WorldAtmosphereApplier`:**
     - Todos os botões do `WorldHUD` com `focus_mode = Control.FOCUS_NONE`;
     - Guardas contra ações disparadas com modal fechado (`WorldHUD` fechado), bloqueio durante combate (`PLAYER_TURN`/`ENEMY_TURN`/`VICTORY`/`DEFEAT`) e diálogo ativo, bloqueio de `ESC` com modal aberto (`d70522c`), limpeza completa ao fechar/quick-load (`7bec73c`);
     - Reaproveitamento do `WorldEnvironment` em `WorldAtmosphereApplier` sem nós órfãos ao trocar de sala, distrito ou seed procedural;
     - Atualização imediata de rótulos em `GameHUD`/`WorldHUD` ao trocar de idioma em tempo real e após quick-load v4.

## Restrições específicas deste ciclo
- Preservar todos os contratos públicos de `docs/ARCHITECTURE.md` e as regras calibradas de `docs/design/CYCLE5_PACING_AND_L10N.md` / `LEVEL_DESIGN.md` / `ART_DIRECTION.md`.
- Cada fix precisa vir acompanhado de teste de regressão GUT headless (0 falhas, 0 nós órfãos).
- Aguardar `"aprovado"` explícito do Diretor antes de commitar na `main`.

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta previamente (abrir/fechar issues `bug` conforme achados confirmados).

## O que NÃO fazer neste ciclo
- Não iniciar o Ciclo 6 (`#4` Mobile UX / efeitos de baixa Sanidade).
- Não alterar `project.godot`, `docs/design/*`, `assets/`, `assets_manifest.json`, `docs/ASSETS_NEEDED.md` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
