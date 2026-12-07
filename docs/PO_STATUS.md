# Status do Projeto — Atualizado em 2026-12-07

## Visão geral
- **Fase atual:** Transição do Ciclo 2 (Concluído + Hardening) para o **Ciclo 3 — Investigação, 12 Skills Mentais e Diálogo Stub**
- **% concluído da fase atual:** Ciclo 1 (MVP Base): **100%** | Ciclo 2 (Combate Stub): **100%** | Ciclo 3 (Investigação/Diálogo): **0%**
- **CI (`GUT Headless Tests` na `main`):** Verde (último commit `40cbc95`)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 2 (commit inicial dos documentos de PO + início/escopo do Ciclo 3 com `#5` + `#2`)

---

## Chats operacionais

### Engenheiro
- **Em andamento:** Nenhuma tarefa ativa na `main` (aguardando direcionamento para Ciclo 3).
- **Concluído recente:**
  - **Ciclo 1 — MVP Base Jogável:** projeto Godot 4.7.2, `PlayerController`, `TestRoomBuilder`, `SceneRouter`, `GameHUD`, `UnifiedInput`, `SaveManager`/`SaveSlotData`, GUT 9.7.1 + CI headless (`9c51a2c` → `4231aa9`).
  - **Ciclo 2 — Combate Stub 1vN + Mira FPS:** domínio de combate (`CombatTypes`, `CombatCard`, `CombatEnemy`), `CombatManager`, `FpsAimCaster`, `EnemyTarget3D`, `CombatHUD`, atalhos de combate, encontro 1v2 e suíte GUT (`59a29d3` → `65d5f97`, issue `#1` fechada).
- **Aguardando aprovação:** Definição da ordem de execução entre `#5` (migração de save v1→v2) e `#2` (Ciclo 3 — Investigação, 12 skills mentais e diálogo stub).
- **Bloqueado por:** Nada.

### Bug Fix
- **Em andamento:** Nenhuma tarefa ativa (zero bugs abertos nas issues).
- **Concluído recente:** Rodada completa de hardening e correção de 8 bugs/edge cases pós-Ciclo 2 na `main`, todos com testes GUT e CI verde:
  - `833782d` — encerrar combate ativo e validar cena no quick-load (`scenes/main.gd`).
  - `524c296` — validar tipos de campos JSON em `SaveSlotData` e `PlayerStats`.
  - `21e587f` — desabilitar foco de teclado nos botões do `CombatHUD` para preservar atalhos `Space`/`Tab`.
  - `75a046e` — fallback para inimigo vivo quando o alvo mirado já está morto.
  - `1743651` — validar inimigos vivos, HP do jogador e entradas nulas em `CombatManager.start_combat`.
  - `79ab1e2` — reiniciar encontro de combate ao pressionar toggle a partir do estado de derrota.
  - `b552f6c` — limpar indicador de mira e controles de combate ao fim ou estado inativo.
  - `40cbc95` — desabilitar colisões de `EnemyTarget3D` sem vínculo, reaplicar cor do corpo e ignorar `enemy_id` vazio.
- **Aguardando aprovação:** Nada.
- **Bloqueado por:** Nada.

### Assets
- **Em andamento:** Standby aguardando envio de arquivos finais em `02_FINAL/` no Google Drive ou novos placeholders criados pelo Engenheiro no Ciclo 3.
- **Concluído recente:**
  - `bf22774` (`feat(assets): catalogar placeholders`) — criação de `assets_manifest.json` e `docs/ASSETS_SYNC.md`, atualização de `docs/ASSETS_NEEDED.md` e sincronização inicial dos 5 placeholders em disco (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker`, `project_icon`) com o Google Drive (`MUSHI/`).
- **Aguardando aprovação:** Nada.
- **Bloqueado por:** Envio de arte final em `02_FINAL/` pelo Diretor (para iniciar integrações) ou criação de novos arquivos de placeholder pelo Engenheiro (para rodar `update_manifest`).

---

## Aprovações pendentes com o Diretor
1. **Commit dos documentos iniciais de PO** (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*.md`) — chat **PO** — risco se não aprovar: os handoffs e o backlog consolidado não ficam versionados na `main` como fonte da verdade para os outros chats.
2. **Disparo do Ciclo 3 com serialização `#5` → `#2`** (ou `#5` como etapa inicial do plano do Ciclo 3) — chat **Engenheiro** — risco se não aprovar: o projeto fica parado entre o Ciclo 2 e o Ciclo 3; pular `#5` antes de alterar `SaveSlotData` no Ciclo 3 pode gerar quebra de retrocompatibilidade de saves.

---

## Próximos passos sugeridos
1. **Diretor aprovar** o commit inicial dos docs de PO (`docs(po): initialize PO status, backlog, and chat handoffs`).
2. **Engenheiro** propor o plano técnico (seguindo REA) para `#5` (`SaveManager` migração v1 → v2) + `#2` (`Ciclo 3` — 12 skills mentais, objetos investigáveis, pistas/dedução e motor de diálogo stub), submetendo à revisão antes de codar.
3. **Assets** (opcional em paralelo, se o Diretor já tiver arte ou quiser packs CC0): checar `02_FINAL/` com `check_ready` caso haja assets enviados no Drive; caso contrário, manter em standby até o Ciclo 3 introduzir novos placeholders em `assets/`.
4. **Bug Fix**: manter em standby enquanto o Engenheiro atua no Ciclo 3; acionar apenas se surgir bug bloqueante ou após o fechamento do Ciclo 3 para rodada de hardening.

---

## Riscos e conflitos
- **Dependência técnica `#5` → `#2`:** o Ciclo 3 (`#2`) exige persistir pistas e progresso das 12 skills em `SaveSlotData`. Recomenda-se resolver `#5` (pipeline de migração v1 → v2) antes ou como primeira etapa da implementação do Ciclo 3, respeitando as validações estritas adicionadas em `524c296`.
- **Contenção em `scenes/main.gd` e `ui/`:** `scenes/main.gd` é o *Composition Root* tocado por Engenheiro e Bug Fix. Serializar: enquanto o Engenheiro implementa o Ciclo 3, o Bug Fix não deve abrir edições paralelas em `scenes/main.gd`.
- **Labels ausentes no GitHub:** as labels `asset` e `needs-discussion` ainda não existem no repositório (apenas `bug`, `feature`, `tech-debt`, `enhancement`, etc.). Criar quando a primeira issue dessas categorias for aberta.
- **Elementos procedurais sem manifesto de assets:** 4 grupos visuais (barras do HUD, mira central, inimigos 3D `EnemyTarget3D`, botões do `CombatHUD`) ainda são 100% código sem arquivo em `assets/`. O chat Assets só poderá integrá-los quando o Engenheiro introduzir arquivos/slots de placeholder para eles.
