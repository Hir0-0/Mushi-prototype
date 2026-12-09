# Status do Projeto — Atualizado em 2026-12-09

## Visão geral
- **Fase atual:** **Janela de Hardening pós-Ciclo 5 (`Issue #7`) no Chat Bug Fix** → próximos marcos: **Ciclo Criativo 2** + **Ciclo 6 (Polimento, Mobile UX `#4`, Baixa Sanidade e Assets Finais)**
- **% concluído por ciclo:** Ciclos 1–5 + `#6` + `#8` + Ciclos Criativos 0–1: **100%** | Hardening pós-Ciclo 5 (Bug Fix): **Em andamento** | Ciclo 6: **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `37b851e`, run `48384032100` — 23s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit da atualização dos docs de PO pós-Ciclo 5 abrindo a janela do Bug Fix)

---

## Chats operacionais

### Bug Fix *(ATIVO AGORA — HARDENING PÓS-CICLO 5)*
- **Em andamento:** **Janela de auditoria e hardening pós-Ciclo 5 (`#7`)** (+ correção de eventuais bugs do playtest manual do Diretor).
- **Foco desta janela (`docs/handoffs/bugfix.md`):** `systems/world/*` (`world_types.gd`, `world_clock.gd`, `world_state_manager.gd`, `world_atmosphere_applier.gd`), `systems/localization/localization_manager.gd`, `locales/*`, `systems/save/save_schema_migrator.gd` + `save_slot_data.gd` (migração `v1 → v2 → v3 → v4`), `systems/dialogue/dialogue_engine.gd`, `ui/world_hud.gd`, `ui/game_hud.gd` e `scenes/main.gd`.
- **Demais chats:** Engenheiro, Criativo/Design e Assets em **standby** (zero colisão de arquivos).

### Engenheiro
- **Em andamento:** **Standby** durante a janela de hardening do Bug Fix pós-Ciclo 5.
- **Concluído recente:** **Ciclo 5 (`Issue #7` fechada)** na `main` (`6f2da22`, `0440972`, `37b851e`, CI verde `48384032100`): Relógio determinístico 4 blocos (`MORNING`/`AFTERNOON`/`DUSK`/`LATE_NIGHT`), 6 distritos `NORMAL → WARNING → CORROMPIDA`, Matriz 2×2 via `WorldAtmosphereApplier`, integração `systems/roguelike/`, Localização Híbrida (`pt-BR`, `en`, `fr`, `jp`, `es` — CSV 80 linhas + 5 `narrative.json` + fallback fail-closed), `WorldHUD`, save `v4` e 3 novas suítes GUT.
- **Próximo na fila (após Bug Fix e eventual Ciclo Criativo 2):** **Ciclo 6** (`#4` Mobile UX + Efeitos de Baixa Sanidade `<50%`/`<30%` + exportação PC/Android).

### Criativo / Design
- **Em andamento:** **Standby** (Ciclo Criativo 1 concluído em `92d2c8b`; próximo marco: Ciclo Criativo 2 — módulos procedurais de bioma, salas-âncora Atos 2–3 e revisão de assets).

### Assets
- **Em andamento:** **Standby** (Issue `#8` concluída em `b7d5f1c`; aguarda arte final retrô `128×128`/`64×64` ou billboards 2D em `MUSHI/02_FINAL/`).

---

## Aprovações pendentes com o Diretor
1. **Commit da atualização dos docs de PO pós-Ciclo 5 (`docs(po): close Cycle 5 (#7) in backlog and open post-Cycle 5 Bug Fix window`)** — chat **PO** — *risco se não aprovar:* o chat Bug Fix não verá o handoff atualizado (`docs/handoffs/bugfix.md`) ao dar `git pull origin main`.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 4 docs de PO atualizados na `main`.
2. **Diretor colar a mensagem abaixo no chat Bug Fix** (incluindo eventuais achados do playtest do Ciclo 5) para rodar o hardening pós-Ciclo 5 com testes de regressão GUT headless.
3. **Após Bug Fix encerrar com CI verde**, definir se disparamos o **Ciclo Criativo 2** antes do **Ciclo 6** (Mobile UX `#4`, Efeitos de Baixa Sanidade e Assets Finais).

---

## Riscos e conflitos
- **Zero concorrência ativa:** somente o chat **Bug Fix** atuará agora.
- **Pontos sensíveis do Ciclo 5 (`#7`) para auditoria do Bug Fix:**
  - `WorldStateManager.import_state()` / `SaveSchemaMigrator` v4 com payloads malformados (`district_6 != CORRUPTED`, `act_number` fora de faixa, `night_cycles_elapsed` negativo/fracionário, `locale` inválido, `district_seeds` corrompidos).
  - `WorldClock` + descanso voluntário (`bar_backroom` vs `pinecrest_motel`): validação de `location_id` inválido, comportamento quando Bar está fechado/corrompido, e promoção `WARNING → CORRUPTED` exigindo `>= 1` ciclo noturno completo.
  - `LocalizationManager`: limpeza de `Translation` no `TranslationServer` em recargas repetidas (`load_all`), normalização `pt-BR`/`pt_BR` e `jp`/`ja`, CSV com aspas/vírgulas e fallback fail-closed `[MISSING:key]`.
  - `WorldHUD` + `MainScene`: ações com modal fechado, limpeza ao fechar/quick-load `F6`/`F9`, bloqueio de `[L]` durante combate (`PLAYER_TURN`/`ENEMY_TURN`/`VICTORY`/`DEFEAT`) e diálogo, `ESC` bloqueado com modal aberto, e `WorldAtmosphereApplier` sem nós órfãos ao trocar de sala/seed.
