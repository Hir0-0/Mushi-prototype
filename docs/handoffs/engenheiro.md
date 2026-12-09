# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-09 (pós-Ciclo Criativo 1 `92d2c8b` — Ciclo 5 `#7` liberado)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Ciclo 5 (`Issue #7`) liberado para proposta técnica REA.** Todos os outros chats (Criativo, Bug Fix e Assets) estão em **standby** (execução sequencial limpa).
- **Tarefa atual (Prioridade Alta):**
  - **Issue [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — Ciclo 5:** `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.

## Contexto importante que você precisa saber
- **Documentos oficiais calibrados no Ciclo Criativo 1 (`92d2c8b` — leitura obrigatória antes de planejar):**
  - `docs/design/CYCLE5_PACING_AND_L10N.md` (documento-chave do Ciclo 5!)
  - `docs/design/LEVEL_DESIGN.md` (§§2–5 calibradas)
  - `docs/design/ART_DIRECTION.md` (§3 — paletas hex & distance fog da matriz 2×2)
  - `docs/design/DIALOGUES/npc_cotidianos_hub.md` e `docs/design/DIALOGUES/radio_am_e_telefone.md` (exemplos reais de chaves `dlg_*` e boletins `WARNING` da Rádio AM).
- **Especificações calibradas que o Ciclo 5 (`#7`) precisa atender:**
  1. **Relógio de 4 Blocos por Ações/Transições (sem timer em tempo real):**
     - Blocos: `MORNING` / `AFTERNOON` (**DIA**) e `DUSK` / `LATE_NIGHT` (**NOITE**) → volta para `MORNING` do dia seguinte.
     - **`0 blocos`:** mover-se entre interiores do mesmo distrito, ler pistas, usar Quadro de Dedução ou dialogar.
     - **`+1 bloco`:** transição entre distritos distintos, resolução de combate completo (1vN), sessão de bancada de síntese (*Phármakon*) ou exploração de ala procedural (`systems/roguelike/`).
     - **Descanso Voluntário (Bar Local ou *Pinecrest Motel*):** pula para a próxima troca de período (`Dia → DUSK` ou `Noite → MORNING`), recupera Stamina 100%, HP parcial, estabiliza erosão leve de Sanidade e avança pressão de corrupção.
  2. **Estado por Distrito em 3 Estágios (`NORMAL` → `WARNING` → `CORROMPIDA`):**
     - 6 distritos independentes; **Distrito 6** nasce permanentemente `CORROMPIDA`; **Distrito 1 (Hub)** permanece `NORMAL` durante o Ato 1.
     - **Trava anti-frustração:** nenhum distrito periférico vira `CORROMPIDA` sem antes passar 1 ciclo noturno em `WARNING` (anunciado na Rádio AM por Nora Bell).
     - **Matriz 2×2 (`ART_DIRECTION.md` §3):** aplicar paletas hex, luz e *distance fog* (~18m Dia/Normal, ~10m Noite/Normal e Dia/Corrompida, ~6m Noite/Corrompida).
  3. **Integração com `systems/roguelike/` (`LEVEL_DESIGN.md` §4):**
     - Zonas mutáveis dos distritos em estado `CORROMPIDA` alimentadas pelo `DungeonGenerator` do Ciclo 4, girando a seed do distrito apenas quando muda de estado ou após nova onda noturna.
  4. **Localização Híbrida (`pt-BR`, `en`, `fr`, `jp`, `es` — `CYCLE5_PACING_AND_L10N.md` §§2–3):**
     - **CSV (`res://locales/ui_strings.csv` → `TranslationServer`):** incluir integralmente as **66 chaves-base** catalogadas nos 5 idiomas (seguindo as notas culturais de `CYCLE5_PACING_AND_L10N.md` §2.2).
     - **JSON por idioma (`res://locales/<lang>/narrative.json`):** diálogos (`dlg_*`), boletins AM, pistas, deduções e variantes *Actéon* (`< 50%`) nos 5 idiomas.
     - **Fallback fail-closed:** `idioma_ativo → en → pt-BR → "[MISSING:" + key + "]"`.
     - **Seletor de idioma em tempo real** no HUD (botões com `FOCUS_NONE`) preservando os contratos de `GameHUD`/`CombatHUD`/`InvestigationHUD`/`RoguelikeHUD`.
  5. **Migração de Save fail-closed `v1 → v2 → v3 → v4`:**
     - Persistir dia/bloco do relógio, estado `NORMAL`/`WARNING`/`CORROMPIDA` dos 6 distritos, distrito ativo e idioma selecionado em `SaveSlotData`/`SaveSchemaMigrator`, mantendo 100% da retrocompatibilidade v1/v2/v3.
- **5 fixes pós-`#6` do Bug Fix (`7449c09` → `0a9ce0c`) já estão na `main`:** faça `git pull origin main` e preserve todas as garantias (reset acumulador de Stamina, limpeza `CombatHUD`, marcador *Actéon* ativo, rebote AP/`max_sanity`/distância e sync HUDs).

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico** e receber aprovação do Diretor/PO.
- **Carregamento dinâmico de CSV/JSON:** preferir carregar `res://locales/ui_strings.csv` no `TranslationServer` (ou wrapper puro) via código GDScript sem alterar `project.godot`, mantendo 100% testável em `--headless --rendering-driver dummy`.
- **CI e Regressão:** suíte GUT headless completa verde (0 falhas, 0 órfãos), cobrindo **100% de paridade de chaves nas 5 colunas do CSV e nos 5 arquivos JSON**, fallback fail-closed `[MISSING:key]`, relógio, `NORMAL → WARNING → CORROMPIDA`, matriz 2×2, integração `systems/roguelike/`, migração `v1 → v2 → v3 → v4` e regressão de Ciclos 1–4 + `#6` + `0a9ce0c`.

## Referência às issues atribuídas
- **Ativa:** [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não introduzir timer em tempo real no relógio.
- Não quebrar `test_room`, `secondary_room` nem qualquer contrato público dos Ciclos 1–4 + `#6`.
- Não editar `project.godot`, `docs/design/*`, `assets_manifest.json`, `assets/placeholders/*`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
