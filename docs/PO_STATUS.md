# Status do Projeto — Atualizado em 2026-12-09

## Visão geral
- **Fase atual:** **Transição para Ciclo Criativo 1 (`docs/design/ROOMS/` + `DIALOGUES/`) + Ciclo 5 (`Issue #7` — Estados do Mundo & Localização Híbrida)** (Issue `#6` + Hardening Bug Fix `0a9ce0c` 100% concluídos)
- **% concluído por ciclo:** Ciclos 1–4: **100%** | Ciclo Criativo 0: **100%** | Assets `#8`: **100%** | Combate/Skills `#6` + Hardening: **100%** | Ciclo Criativo 1: **0%** | Ciclo 5 (`#7`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `0a9ce0c`, run `48372095930` — 18s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 0 (decisão confirmada pelo Diretor: **Opção B sequencial** — Ciclo Criativo 1 primeiro → Ciclo 5 `#7` depois)

---

## Chats operacionais

### Criativo / Design *(ATIVO AGORA — CICLO CRIATIVO 1)*
- **Concluído recente:** Ciclo Criativo 0 (`cc797c6`, 10 documentos em `docs/design/`).
- **Em andamento / Próxima entrega (`docs/design/CREATIVE_CYCLES.md` §3):** **Ciclo Criativo 1** — 4 plantas em `docs/design/ROOMS/` do Ato 1 (`rua_principal_hub.md`, `bar_local.md`, `galpao_cooperativa.md`, `trilha_encosta.md`), diálogos complementares (`npc_cotidianos_hub.md`, `radio_am_e_telefone.md`) e playtest mental do ritmo de `Dia → Noite` + catálogo de strings-base.

### Engenheiro *(STANDBY — PRÓXIMO: CICLO 5 `#7`)*
- **Em andamento:** **Standby** (Opção B sequencial definida pelo Diretor: aguarda publicação do Ciclo Criativo 1 em `docs/design/` antes de propor o plano técnico REA do Ciclo 5 `#7`).
- **Concluído recente:** Issue `#6` (`60da5c6` → `ad985a2`).
- **Próxima entrega:** **Issue `#7` (Ciclo 5)** — Relógio por Ações/Transições (4 blocos + descanso Bar/Motel), estado `NORMAL`/`CORROMPIDA` independente por distrito (6 distritos + paletas/fog `ART_DIRECTION.md` §3 + integração `systems/roguelike/`), Localização Híbrida (`pt-BR`, `en`, `fr`, `jp`, `es` — CSV UI + JSON diálogos/pistas) e migração `v3 -> v4`.

### Bug Fix
- **Em andamento:** **Standby** (0 issues `bug` abertas).
- **Concluído recente:** Rodada de **5 fixes de hardening pós-Issue `#6`** (`7449c09` → `0a9ce0c`), CI verde (`48372095930` — 18s):
  - `7449c09` — reset do acumulador de Stamina ao zerar Stamina e em spawn/quick-load (`PlayerController`).
  - `2128c7e` — limpeza dos labels de turno/log no `CombatHUD` quando combate fica inativo.
  - `8906821` — marcador *Actéon* em testes ativos de diálogo abaixo de 50% de Sanidade (`DialogueEngine`).
  - `f132062` — hardening de rebote AP, `max_sanity` na extração, guarda de distância e reset em `stop_combat`.
  - `0a9ce0c` — sincronização de limiares de sanidade entre HUDs e fail-closed de distância de alvo 3D ausente em `MainScene`.

### Assets
- **Em andamento:** **Standby** (Issue `#8` concluída em `b7d5f1c`; aguarda arte final retrô `128×128`/`64×64` ou billboards 2D em `MUSHI/02_FINAL/`).

---

## Aprovações pendentes com o Diretor
Nada no momento. *(Aguardando conclusão e push do Ciclo Criativo 1 em `docs/design/`.)*

---

## Próximos passos sugeridos
1. **Disparar o Ciclo Criativo 1** no chat Criativo/Design (única frente ativa agora).
2. **Assim que o Ciclo Criativo 1 subir em `origin/main`**, o PO lê `docs/design/ROOMS/`, `DIALOGUES/` e o catálogo de strings-base, atualiza o handoff do Engenheiro e dispara a proposta técnica REA do **Ciclo 5 (`#7`)**.
3. **Manter Engenheiro, Bug Fix e Assets em standby** até o push do Ciclo Criativo 1.

---

## Riscos e conflitos
- **Zero concorrência entre chats:** execução estritamente sequencial (somente Criativo/Design ativo em `docs/design/`).
- **Preservação dos 5 fixes pós-`#6` (`7449c09` → `0a9ce0c`):** registrados no handoff do Engenheiro para o Ciclo 5 (`#7`).
