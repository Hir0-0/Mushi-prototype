# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-09 (janela ativa pós-Issue `#6`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Janela de auditoria e hardening pós-Issue `#6`** (+ correção de eventuais bugs reportados no teste manual do Diretor).
- **Engenheiro e Assets:** ambos em **standby**, garantindo 0 colisão de arquivos.
- **Tarefa atual:** Fazer `git pull origin main` (`ad985a2`, CI verde) e auditar/endurecer o código entregue na Issue `#6` (`60da5c6` → `ad985a2`) + achados do playtest do Diretor:
  - `scripts/sanity_rules.gd`
  - `scripts/player_controller.gd` (`stamina_movement_mode` e acumulador decimal de distância → Stamina)
  - `systems/combat/*` (`combat_types.gd`, `combat_card.gd`, `combat_enemy.gd`, `combat_manager.gd`)
  - `systems/investigation/mental_skills.gd` (12 skills contaminadas + aliases legados v1/v2/v3)
  - `systems/dialogue/dialogue_engine.gd`, `systems/dialogue/sample_case_data.gd`
  - `systems/roguelike/item_data.gd`, `systems/roguelike/loot_table.gd`
  - `systems/input/unified_input.gd` (`KEY_5`)
  - `ui/combat_hud.gd`, `ui/game_hud.gd`, `ui/investigation_hud.gd`, `scenes/main.gd`

## Contexto importante que você precisa saber
- **Pontos sensíveis recomendados para checagem (além dos achados do Diretor):**
  1. **Stamina no movimento em combate (`PlayerController` + `scenes/main.gd`):** comportamento quando `stamina` chega a `0`, reset do acumulador decimal ao trocar de turno/sair do combate/quick-load (`F6`/`F9`), e travamento rígido em `ENEMY_TURN`, `VICTORY`, `DEFEAT` e modais abertos (`I`, `M`, `J`, Diálogo).
  2. **Limiares `50%/30%` (`SanityRules`) + Rebote *Phármakon*:** combinação de `Sanidade < 30%` (`-1 AP`) + rebote do `Tônico de Lúcido Despertar` (`-1 AP`), evitando AP máximo `<= 0` ou negativo, e atualização imediata do `GameHUD`/`CombatHUD`/`InvestigationHUD`.
  3. **Carapaça, Postura, Atordoamento, Alcance `<= 3.5m` e Extração Ativa:** `OUT_OF_RANGE` / alvo não atordoado / alvo já extraído não devem consumir AP/Stamina; falha por tremor (`< 50%`) deve aplicar `-12 Sanidade` sem crash se `inventory_manager == null`; `steady_aim` e tambor `.38` (`6/6`) devem resetar corretamente ao reiniciar combate.
  4. **Aliases legados das 12 skills (`MentalSkills`):** carregamento de saves v1/v2/v3 misturando chaves antigas e canônicas, valores inválidos e interjeições *Actéon* (`< 50%`).
  5. **Botões novos do `CombatHUD` (`[1]..[5]`):** todos com `focus_mode = Control.FOCUS_NONE` e cleanup completo ao encerrar combate / quick-load.

## Restrições específicas deste ciclo
- Preservar todos os contratos públicos de `docs/ARCHITECTURE.md` e as regras oficiais de `docs/design/GAMEPLAY.md`.
- Cada fix precisa incluir teste de regressão GUT headless e manter toda a suíte verde (0 falhas, 0 nós órfãos).
- Aguardar `"aprovado"` explícito do Diretor antes de commitar na `main`.

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta previamente (abrir/fechar issues `bug` conforme achados confirmados).

## O que NÃO fazer neste ciclo
- Não iniciar o Ciclo 5 (`#7`) nem `#4` (responsabilidade do Engenheiro).
- Não alterar `project.godot`, `assets/`, `assets_manifest.json`, `docs/ASSETS_NEEDED.md` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
