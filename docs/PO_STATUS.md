# Status do Projeto — Atualizado em 2026-12-10

## Visão geral
- **Fase atual:** **Organização da Demo MVP Jogável ("Uma Noite em Ashpine" — Vertical Slice Ato 1)** fatiada em 3 Frentes sequenciais: **Frente C (`#11` — Manifesto/Drive)** · **Frente A (`#9` — 4 Salas Reais + Portas + Game Feel)** · **Frente B (`#10` — Redesign UI/UX + Caderno Unificado + Viewmodels)**
- **% concluído por ciclo:** Ciclos 1–5 + `#6` + `#8` + Hardening pós-Ciclo 5 (`d3f4d88`) + Ciclos Criativos 0–1 + Etapa Criativa 01 (`fcc1d4f`): **100%** | Demo MVP (`#9`/`#10`/`#11`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `fcc1d4f`, run `48560343478` — 19s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 0 (sequência confirmada pelo Diretor: **`#11` Assets Parte 1 → `#9` Engenheiro Frente A → Bug Fix → `#10` Engenheiro Frente B → Bug Fix → `integrate_all` Assets**)

---

## Chats operacionais

### Assets *(ATIVO AGORA — PASSO 1: FRENTE C PARTE 1 `Issue #11`)*
- **Em andamento:** Pronto para executar a **Frente C — Parte 1 (`Issue #11`)**: criar `weapons/` no Drive (`01_PLACEHOLDERS/weapons/` e `02_FINAL/weapons/`), catalogar o pacote fechado da Demo MVP (**26 visuais pixel art + áudios CC0**) em `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e `docs/ASSETS_SYNC.md`, e sincronizar `MUSHI/00_MANIFEST/`.
- **Por que rodar `#11` primeiro (sequencial):** fixa os `repo_path` exatos no manifesto antes da Frente A (`#9`) para que o Engenheiro já aponte os loaders dinâmicos aos caminhos certos, e libera o Drive para o Diretor subir os PNGs gerados no Gemini enquanto o Engenheiro constrói as Frentes A e B.

### Engenheiro *(STANDBY — PASSO 2: FRENTE A `Issue #9`, DEPOIS FRENTE B `Issue #10`)*
- **Concluído recente:** Ciclo 5 (`#7` fechada, `6f2da22` → `37b851e`).
- **Próxima fila sequencial (`docs/handoffs/engenheiro.md`):**
  1. **Frente A — Issue `#9`:** `InteractiveDoor3D`, 4 salas-âncora 3D reais (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail`), iluminação em bolsões, Lanterna (`[F]`), *headbob*, corte *yohaku*, puzzle `84-07-TK` e fluxo Ato 1 até Barreira de Miasma.
  2. *(Hardening Bug Fix pós-Frente A)*
  3. **Frente B — Issue `#10`:** Redesign UI/UX anos 1980, remoção de `Label3D` flutuantes e barra fixa de debug, Retículo Dinâmico (`16×16`), Caderno do Detetive unificado (4 abas), diálogo noir com retrato, `CombatHUD` com cápsulas de AP + viewmodels 2D, overlay tátil `84-07-TK` e shader Bayer 4×4 + vinheta de Sanidade.

### Bug Fix
- **Concluído recente:** Rodada de **4 fixes de hardening pós-Ciclo 5** (`1d65a40` → `d3f4d88`), CI verde (`48544984120` — 25s): validação v4 contra Hub Ato 1/seeds/warning futuros, fail-closed em `advance_blocks <= 0` + fechamento do Bar no Hub corrompido + sync de ala procedural, `LocalizationManager.load_all` transacional + limpeza do `TranslationServer`, e guarda de troca de idioma em combate/diálogo + refresh `GameHUD` no quick-load v4.
- **Em andamento:** **Standby** (0 bugs abertos; próxima janela após a Frente A `#9`).

### Criativo / Design
- **Concluído recente:** **Etapa Criativa 01** (`fcc1d4f`, CI verde `48560343478`): `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`, `UI_UX_SPEC.md`, `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`, `REFERENCES.md` e `CREATIVE_CYCLES.md`.
- **Em andamento:** **Standby** (próximo marco: Ciclo Criativo 2 após a Demo MVP).

---

## Aprovações pendentes com o Diretor
Nada no momento. *(Aguardando conclusão da Parte 1 da Issue `#11` no chat Assets para liberar a proposta REA da Frente A `#9` no chat Engenheiro.)*

---

## Próximos passos sugeridos
1. **Disparar Issue `#11` (Frente C Parte 1) no chat Assets** (única frente ativa agora).
2. **Assim que `#11` Parte 1 commitar na `main`**, disparar a **proposta técnica REA da Frente A (`#9`)** no chat Engenheiro já apontando para os `repo_path` oficiais do manifesto.
3. **Revisar a proposta técnica REA da Frente A (`#9`)** aqui no PO antes de liberar a codificação.

---

## Riscos e conflitos
- **Zero concorrência:** manter execução estritamente sequencial (1 chat ativo por vez).
- **Subpasta `weapons/` ausente no Google Drive (`ASSETS_SYNC.md`):** os 4 viewmodels do Lote 4 (`vm_*.png`) apontam para `02_FINAL/weapons/`; já incluído na Issue `#11` para o chat Assets criar `01_PLACEHOLDERS/weapons/` e `02_FINAL/weapons/`.
- **Divergência de contagem de áudios na §8 de `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`:** o texto cita "12 áudios CC0", mas lista 14 arquivos `.ogg` nos 10 grupos (e `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` §5.3 menciona ainda `concrete` como 4ª superfície de passo). O chat Assets deverá catalogar todos os `.ogg` de forma explícita na `#11`, e a Frente A (`#9`) terá fallback silencioso seguro para qualquer `.ogg` ainda ausente.
- **Transição da tecla `Tab` e sala inicial (`#9` / `#10`):** os testes de regressão dos Ciclos 1–5 esperam `test_room`/`secondary_room` registradas e comportamento estável no `SceneRouter`/`MainScene`. O handoff da Frente A já instrui o Engenheiro a propor explicitamente na proposta técnica REA como manter 100% dos testes dos Ciclos 1–5 verdes enquanto o jogo abre na Demo MVP (`ashpine_main_street`).
