# CREATIVE_CYCLES.md — Planejamento de Ciclos Criativos — MUSHI

> **Documento-alvo:** `docs/design/CREATIVE_CYCLES.md`
> **Função:** Alinhar as entregas criativas (`docs/design/`) aos ciclos técnicos do PO (`docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`) e ao pipeline de arte (`docs/ASSETS_NEEDED.md`).

---

## 1. Mapa de Sincronia (Criativo ↔ Técnico)

| Ciclo Técnico (`ROADMAP.md`) | Estado Técnico Atual | Ciclo Criativo Correspondente | Bloqueio / Handoff |
| :--- | :--- | :--- | :--- |
| Ciclos 1–4 + Issues `#6` (Combate/Skills) & `#8` (Manifesto Pixel Art) + Hardening Bug Fix (`0a9ce0c`) | **Concluídos (CI Verde)** | **Ciclo Criativo 0 — Fundação** *(Concluído — `cc797c6`)* | 100% absorvido em `GDD.md`, `#6`, `#8` e `ASSETS_NEEDED.md`. |
| **Ciclo 5 (`Issue #7`)** + Hardening Bug Fix (`d3f4d88`) | **Concluídos (CI Verde)** | **Ciclo Criativo 1 — Salas-Âncora do Ato 1, Diálogos Core & Playtest/L10N** *(Concluído — `92d2c8b`)* | Relógio, distritos, L10N 5 idiomas e Save v4 implementados e endurecidos. |
| **Demo MVP Jogável (Vertical Slice Ato 1)** *(Pré-Ciclo 6 / Prioridade do Diretor)* | **Pronto para fatiamento em issues pelo PO** | **Etapa Criativa 01 — Blueprint da Demo MVP (Mapas Reais, Portas, UI Unificada & Assets/Gemini)** *(Concluída em 2026-12-10)* | **Anti-Slop Total:** elimina cubos 12×12, portas decorativas, `Label3D` flutuante e HUD cinza de debug; entrega specs das 4 salas reais + `UI_UX_SPEC.md` + 26 prompts travados para Gemini. |
| **Ciclo 6** — Polimento Final, Mobile UX (`#4`) e Expansão Ato 2–3 | Planejado | **Ciclo Criativo 2 — Ato 2, Zonas Procedurais & Revisão de Assets** *(Próximo após Demo MVP)* | Aguarda vertical slice da Demo MVP rodando e 1º lote de assets em `02_FINAL/`. |

---

## 2. Ciclo Criativo 0 — Fundação & Auditoria Anti-Slop *(Concluído — `cc797c6`)*
- [x] `ANTI_SLOP_CHECKLIST.md`, `NARRATIVE_BIBLE.md`, `CHARACTERS.md`, `GAMEPLAY.md`, `ITEMS_AND_SYNTHESIS.md`, `LEVEL_DESIGN.md`, `ART_DIRECTION.md`, `REFERENCES.md`, `DIALOGUES/bar_local.md`.

## 3. Ciclo Criativo 1 — Salas-Âncora do Ato 1, Diálogos Core & Playtest/L10N *(Concluído — `92d2c8b`)*
- [x] `ROOMS/` (`rua_principal_hub.md`, `bar_local.md`, `galpao_cooperativa.md`, `trilha_encosta.md`), `DIALOGUES/` (`npc_cotidianos_hub.md`, `radio_am_e_telefone.md`) e `CYCLE5_PACING_AND_L10N.md` (Playtest Mental + 66 chaves L10N).

---

## 4. Etapa Criativa 01 — Blueprint da Demo MVP (Matar o "AI Slop") *(Concluída em 2026-12-10)*

**Objetivo:** Transformar os sistemas já prontos (Ciclos 1–5 + `#6`) em uma **Demo MVP jogável de 15–20 min** (as 4 salas-âncora do Ato 1), com arquitetura baseada em referências reais, portas físicas interativas, UI analógica unificada e pacote fechado de assets finais.

### Entregues em `docs/design/`
- [x] `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` — contrato de **Portas Físicas Interativas (`InteractiveDoor3D`)**, fim da troca de sala por `Tab`, iluminação por bolsões + Lanterna na mão (`[F]`), *headbob*/passos/corte *yohaku*, e especificação 3D real das 4 salas-âncora (*Roslyn WA*, *The Brick Saloon*, *Northern State Hospital*, *Hoh Rain Forest*).
- [x] `UI_UX_SPEC.md` — redesign completo: remoção de `Label3D` flutuante e barra de atalhos fixa, retículo central dinâmico (`16×16`), HUD minimalista anos 1980, **Caderno do Detetive unificado** (4 abas em papel pautado), diálogo noir com retrato, combate com viewmodels em 1º plano e overlay diegético do cadeado `84-07-TK`.
- [x] `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md` — pacote mínimo fechado de **26 assets visuais** (9 texturas `128×128`, 7 billboards `256×256`, 4 retratos `128×128`, 4 viewmodels `256×256`, 2 bases UI) com **Style Lock Prefixes** e prompts prontos para o Gemini + lista de **12 áudios CC0**.
- [x] `REFERENCES.md` atualizado com as 4 referências arquitetônicas reais + UI diegética (*Signalis* / *Silent Hill 2*).

### Sugestão de Fatiamento para o PO (3 Frentes Sequenciais para a Demo MVP)
1. **Frente Técnica A — Mapas Reais, Portas Físicas & Game Feel (Engenheiro):** implementar `InteractiveDoor3D` (substituindo `Tab` de debug), as 4 salas-âncora reais com iluminação em bolsões/mobília low-poly, Lanterna na mão (`[F]`), *headbob* e o puzzle diegético `84-07-TK` (`DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`).
2. **Frente Técnica B — UI Unificada "Caderno do Detetive" & Retículo Dinâmico (Engenheiro):** eliminar `Label3D` flutuantes e barra fixa de debug; unificar os 4 modais no Caderno de 4 abas + HUD analógico + viewmodels 2D + diálogo com retrato (`UI_UX_SPEC.md`).
3. **Frente de Assets — Pacote Fechado da Demo (`02_FINAL/`):** conforme o Diretor gerar/subir os 26 PNGs (via prompts do Gemini) e os 12 áudios CC0 no Drive, o chat Assets integra os slots no manifesto (`DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`).

---

## 5. Ciclo Criativo 2 — Ato 2, Zonas Procedurais & Revisão de Assets *(Planejado)*

- Definir o conjunto de **módulos de sala** e **regras de bioma** para o gerador procedural do Ciclo 4 (`systems/roguelike/`) nos distritos Corrompidos (Vale Agrícola, alas da Hesperia Agroquímica, Subsolo).
- Documentar `ROOMS/` das salas-âncora dos Atos 2 e 3 (Apiários, Central Telefônica, Estação de Bombeamento, Casa de Emily, Núcleo da Cratera).
- Revisar contra `ART_DIRECTION.md` o primeiro lote de sprites billboard e texturas pixel art enviados via chat de Assets.
