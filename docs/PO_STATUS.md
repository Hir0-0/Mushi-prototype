# Status do Projeto — Atualizado em 2026-12-09

## Visão geral
- **Fase atual:** **Janela de Hardening pós-Issue `#6` (Chat Bug Fix)** → próximo marco: **Ciclo 5 (`Issue #7` — Estados do Mundo + Localização Híbrida)**
- **% concluído por ciclo:** Ciclos 1–4: **100%** | Ciclo Criativo 0 (`docs/design/`): **100%** | Alinhamento Assets (`#8`): **100%** | Alinhamento Combate & 12 Skills (`#6`): **100%** | Ciclo 5 (`#7`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `ad985a2`, run `48365620180` — 26s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit da atualização dos docs de PO pós-`#6`/`#8` abrindo a janela do Bug Fix)

---

## Chats operacionais

### Bug Fix *(ATIVO AGORA)*
- **Em andamento:** **Janela de auditoria e hardening pós-Issue `#6`** (+ correção de eventuais bugs observados no teste manual do Diretor).
- **Concluído recente:** 10 fixes pós-Ciclo 4 (`e0c7c3f` → `1207f92`).
- **Foco desta janela (`docs/handoffs/bugfix.md`):** `scripts/sanity_rules.gd`, `scripts/player_controller.gd` (stamina em combate), `systems/combat/*` (Carapaça/Exposição, extração ativa, munição `.38`, rebote *Phármakon*, alcance `<= 3.5m`), `systems/investigation/mental_skills.gd` (12 skills contaminadas + aliases legados), `systems/dialogue/*`, `ui/combat_hud.gd`, `ui/game_hud.gd`, `ui/investigation_hud.gd` e `scenes/main.gd`.
- **Bloqueado por:** Nada.

### Engenheiro
- **Em andamento:** **Standby** durante a janela de hardening do Bug Fix para evitar colisão em `scenes/main.gd`, `systems/combat/`, `scripts/player_controller.gd` e `ui/`.
- **Concluído recente:** **Issue `#6` concluída e fechada** (`60da5c6` → `ad985a2`, CI verde `48365620180`): `SanityRules` (`50%/30%`), barra de 5 Equipamentos + compostos *Phármakon*, sistema de Carapaça & Exposição, extração ativa em combate, Stamina no movimento livre 1ª pessoa (`PLAYER_TURN`), 12 skills contaminadas com retrocompatibilidade v1/v2/v3 e 3 novas suítes GUT.
- **Próximo na fila:** **Issue `#7` (Ciclo 5 — Estados do Mundo + Localização Híbrida)** após fechamento da rodada de Bug Fix.
- **Bloqueado por:** Janela de hardening do Bug Fix (serialização intencional).

### Assets
- **Em andamento:** **Standby.**
- **Concluído recente:** **Issue `#8` concluída e fechada** (`b7d5f1c`, CI verde `48361421390`, `MUSHI/00_MANIFEST/` sincronizado no Drive com padrão retrô pixel art `nearest-neighbor` `128×128`/`64×64` + billboards 2D).
- **Bloqueado por:** Upload de arte final em `MUSHI/02_FINAL/` no Google Drive pelo Diretor.

---

## Aprovações pendentes com o Diretor
1. **Commit da atualização dos docs de PO pós-`#6`/`#8`** (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*.md`) — chat **PO** — *risco se não aprovar:* handoffs na `main` ficam apontando para `#6`/`#8` ainda abertas em vez da janela ativa do Bug Fix e do próximo marco `#7`.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 5 docs de PO atualizados na `main` (opcional: pode disparar a mensagem do Bug Fix já com eventuais achados do teste manual, ou após o commit dos handoffs).
2. **Bug Fix** executar auditoria/hardening pós-`#6` + eventuais achados do teste manual do Diretor, com testes GUT de regressão e CI verde.
3. **Após Bug Fix concluir**, disparar o **Engenheiro** para a proposta técnica REA do **Ciclo 5 (`Issue #7`)**.

---

## Riscos e conflitos
- **Serialização em `scenes/main.gd` e `systems/combat/`:** manter o chat **Engenheiro** em standby enquanto o **Bug Fix** executa o hardening pós-`#6`.
- **Áreas sensíveis recém-alteradas em `#6`:** acumulador de Stamina em `PlayerController` sob troca de turno/modal/quick-load, rebote `-1 AP` do `Tônico de Lúcido Despertar` combinado com `< 30%` de Sanidade, alcance 3D real em `Barra de Ferro` / `Kit de Extração`, limpeza de `steady_aim` / munição `.38` no reinício de combate e aliases legados das 12 skills.
