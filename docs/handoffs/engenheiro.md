# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-09 (pós-hardening `#6` `0a9ce0c` — pronto para Ciclo 5 `#7`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby (Opção B sequencial).** Hardening pós-`#6` do Bug Fix concluído em `0a9ce0c` (CI verde `48372095930`). O Diretor optou por concluir primeiro o **Ciclo Criativo 1** (`docs/design/ROOMS/` + `DIALOGUES/` + ritmo `Dia → Noite` + strings-base) antes de iniciar a proposta técnica REA do **Ciclo 5 (`Issue #7`)**.
- **Próxima tarefa (após push do Ciclo Criativo 1):**
  - **Issue [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — Ciclo 5:** `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.

## Contexto importante que você precisa saber
- **5 novos fixes do Bug Fix pós-`#6` na `main` (`7449c09` → `0a9ce0c`) — faça `git pull origin main` antes de planejar:**
  - `7449c09` — reset do acumulador de Stamina ao zerar Stamina e em spawn/quick-load (`scripts/player_controller.gd`).
  - `2128c7e` — limpeza de labels de turno/log no `CombatHUD` quando combate fica inativo.
  - `8906821` — marcador *Actéon* em testes ativos de diálogo abaixo de 50% de Sanidade.
  - `f132062` — hardening de rebote AP, `max_sanity` na extração, guarda de distância e reset em `stop_combat`.
  - `0a9ce0c` — sincronização de limiares de sanidade entre HUDs e fail-closed de distância 3D ausente em `MainScene`.
- **Especificações criativas oficiais para o Ciclo 5 (`#7`):**
  - `docs/design/LEVEL_DESIGN.md` (§§2–5):
    - **Relógio por Ações/Transições (sem timer em tempo real):** 4 blocos (`Manhã`/`Tarde` = `DIA`; `Anoitecer`/`Madrugada` = `NOITE`), avança `+1 bloco` em transição entre distritos distintos e ações maiores (combate completo, síntese complexa, exploração de ala procedural) + **descanso voluntário** no Bar Local ou *Pinecrest Motel* (avança para próxima troca de período `Dia ↔ Noite`, recupera Stamina 100%, HP parcial, estabiliza erosão leve de Sanidade e aumenta pressão de corrupção).
    - **Estado `NORMAL` vs. `CORROMPIDA` independente por distrito** (6 distritos oficiais; Distrito 6 nasce `CORROMPIDA`; demais começam `NORMAL`).
    - **Integração com `systems/roguelike/`:** zonas mutáveis de distritos em estado `CORROMPIDA` alimentadas pelo `DungeonGenerator` do Ciclo 4, girando seed apenas ao mudar estado do distrito ou em nova onda noturna.
  - `docs/design/ART_DIRECTION.md` (§3):
    - **Matriz cruzada 2×2** (`Dia/Normal`, `Noite/Normal`, `Dia/Corrompida`, `Noite/Corrompida`) aplicando paletas hex, iluminação e *distance fog* oficiais (~18m / ~10m / ~10m / ~6m).
  - **Localização Híbrida (`pt-BR`, `en`, `fr`, `jp`, `es`):**
    - CSV para strings de UI (`TranslationServer` do Godot) + JSON por idioma para diálogos/pistas + seletor de idioma em tempo real (`FOCUS_NONE`) com fallback seguro.
  - **Migração de Save fail-closed `v3 -> v4`:**
    - Estender `SaveSchemaMigrator` (`v1 -> v2 -> v3 -> v4`) e `SaveSlotData` para persistir relógio (dia/bloco), estado `NORMAL`/`CORROMPIDA` dos 6 distritos e idioma selecionado, preservando 100% da retrocompatibilidade v1/v2/v3.
  - *(Nota: o chat Criativo/Design pode rodar o Ciclo Criativo 1 em paralelo em `docs/design/` — zero conflito de arquivos.)*

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico** e receber aprovação do Diretor/PO.
- **Preservar regressão:** manter `test_room`, `secondary_room`, todos os contratos dos Ciclos 1–4 + `#6` e todos os fixes até `0a9ce0c` verdes no GUT headless (0 falhas, 0 órfãos).
- **Atenção `project.godot`:** se o `TranslationServer` CSV exigir registro de traduções compiladas em `project.godot` ou carregamento dinâmico via código, sinalize explicitamente na proposta técnica (preferir carregamento via código em GDScript para evitar mexer em `project.godot`!).

## Referência às issues atribuídas
- **Ativa:** [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não introduzir timer em tempo real no relógio.
- Não editar `docs/design/*`, `assets_manifest.json`, `assets/placeholders/*`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
