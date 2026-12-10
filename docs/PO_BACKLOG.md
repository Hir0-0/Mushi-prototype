# Backlog — Mushi Prototype

*Última atualização: 2026-12-10 (organização da Demo MVP — Frentes A, B e C)*

Legenda de status: `Concluído` · `Em andamento` · `Pronto` · `Planejado` · `Bloqueado`

---

## Prioridade Alta (agora — Demo MVP "Uma Noite em Ashpine")
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| DM-01 | `[Demo MVP — Frente C (Parte 1)]` Criar `weapons/` no Drive e expandir `assets_manifest.json` + `ASSETS_NEEDED.md` + `MUSHI/00_MANIFEST/` para os 26 visuais pixel art + áudios CC0 | Assets | [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11) | Pronto | **Recomendado 1º (passo rápido):** fixa todos os `repo_path` antes da Frente A e libera `02_FINAL/` para upload do Diretor. |
| DM-02 | `[Demo MVP — Frente A]` 4 salas-âncora 3D reais, `InteractiveDoor3D`, iluminação em bolsões, Lanterna (`[F]`), *headbob*, corte *yohaku*, puzzle `84-07-TK` e fluxo Ato 1 | Engenheiro | [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9) | Pronto | Iniciar pela proposta técnica REA preservando regressão de `test_room`/`secondary_room` e fixes até `d3f4d88`. |
| DM-03 | Hardening pós-Frente A (portas, colisões das 4 salas reais, Lanterna `[F]`, puzzle `84-07-TK` e transições) | Bug Fix | — (abrir `bug` se houver achados) | Planejado | Executar após conclusão e playtest da Frente A (`#9`). |
| DM-04 | `[Demo MVP — Frente B]` Redesign UI/UX anos 1980: remover `Label3D`/barra debug, Retículo Dinâmico `16×16`, Caderno do Detetive unificado (4 abas), diálogo noir com retrato, `CombatHUD` com cápsulas AP + viewmodels 2D, overlay `84-07-TK` e shader Bayer 4×4 | Engenheiro | [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) | Planejado | Depende de `DM-02` (`#9`) + `DM-03`. |

---

## Prioridade Média (próximo)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| DM-05 | Hardening pós-Frente B (Caderno unificado, retículo, viewmodels, shader Bayer 4×4 e overlay `84-07-TK`) | Bug Fix | — | Planejado | Após conclusão e playtest da Frente B (`#10`). |
| DM-06 | `[Demo MVP — Frente C (Parte 2)]` Integração dos 26 PNGs pixel art (Gemini) + áudios CC0 a partir de `MUSHI/02_FINAL/` (`check_ready` / `integrate_all`) | Assets | [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11) | Bloqueado | Aguarda `DM-01` + upload dos arquivos finais pelo Diretor em `MUSHI/02_FINAL/`. |
| CC-02 | `[Ciclo Criativo 2]` Módulos procedurais de bioma, salas-âncora dos Atos 2–3 e revisão de assets (`CREATIVE_CYCLES.md` §5) | Criativo / Design | — | Planejado | Após vertical slice da Demo MVP rodando. |

---

## Prioridade Baixa (futuro — Ciclo 6)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-11 | `[Mobile/UX]` Joystick virtual visual dinâmico e botões touch no `GameHUD` | Engenheiro | [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) | Planejado | Ciclo 6 (Polimento e Mobile UX). |
| PO-12 | `[Ciclo 6]` Refinamento de efeitos visuais/sonoros de baixa Sanidade e verificação de exportação PC/Android | Engenheiro | — (abrir no Ciclo 6) | Planejado | Após Demo MVP. |

---

## Bloqueados
| ID | Tarefa | Bloqueado por | Ação necessária |
|----|--------|---------------|-----------------|
| DM-06 | Integração dos 26 visuais pixel art + áudios CC0 da Demo MVP | Conclusão de `DM-01` (`#11` manifesto/pasta `weapons/`) + upload dos arquivos em `MUSHI/02_FINAL/` | Chat Assets concluir `DM-01` e Diretor gerar/subir os PNGs (via prompts de `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`) + OGGs CC0 em `MUSHI/02_FINAL/`. |

---

## Concluídos (Histórico)
| ID | Tarefa | Chat | Issue / Commits | Status |
|----|--------|------|-----------------|--------|
| C1-01 | `[Ciclo 1]` MVP Base Jogável (Godot 4.7.2, FPS, salas, HUD, input unificado, save multi-slot, GUT + CI) | Engenheiro | `9c51a2c` → `4231aa9` | Concluído |
| C2-01 | `[Ciclo 2]` Combate stub 1vN por AP com mira FPS e pontos fracos | Engenheiro | [#1](https://github.com/Hir0-0/Mushi-prototype/issues/1) (`59a29d3` → `65d5f97`) | Concluído |
| A1-01 | Catalogação inicial de placeholders, manifesto e sincronização com Google Drive | Assets | `bf22774` | Concluído |
| BF-01 | Rodada de hardening pós-Ciclo 2 (8 correções em save, combat manager, HUD, main e alvos 3D) | Bug Fix | `833782d` → `40cbc95` | Concluído |
| PO-01 | Pipeline fail-closed de migração de schema no `SaveManager` (`v1 -> v2`) | Engenheiro | [#5](https://github.com/Hir0-0/Mushi-prototype/issues/5) (`993735d`, `3305b1c`) | Concluído |
| PO-02 | `[Ciclo 3]` Investigação, 12 skills mentais, dedução e motor de diálogo stub | Engenheiro | [#2](https://github.com/Hir0-0/Mushi-prototype/issues/2) (`a00f7eb` → `f6feee4`) | Concluído |
| BF-02 | Rodada de hardening pós-Ciclo 3 + playtest (5 fixes incl. `F6` quick-load) | Bug Fix | `52300e2` → `9326118` | Concluído |
| PO-04 | `[Ciclo 4]` Geração procedural metroidvania por seed, encontros, loot, inventário e save v3 | Engenheiro | [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) (`ba8d9a4` → `9aae90a`) | Concluído |
| A2-01 | Atualização do manifesto pós-Ciclo 4 | Assets | `1565830` | Concluído |
| BF-03 | Rodada de hardening pós-Ciclo 4 (10 fixes em quick-load v3, seed, diálogo, `RoguelikeHUD`, navegação e `[LOOT]`) | Bug Fix | `e0c7c3f` → `1207f92` | Concluído |
| CC-00 | `[Ciclo Criativo 0]` Publicação dos 10 documentos oficiais de design em `docs/design/` | Criativo / Design | `cc797c6` | Concluído |
| PO-08 | Alinhamento de `assets_manifest.json`, `docs/ASSETS_NEEDED.md`, `ASSETS_SYNC.md` e Drive (`00_MANIFEST/`) ao padrão pixel art retrô (`128×128`/`64×64` + billboards 2D) | Assets | [#8](https://github.com/Hir0-0/Mushi-prototype/issues/8) (`b7d5f1c`) | Concluído |
| PO-06 | `[Combate & Skills]` Equipamentos + *Phármakon*, Carapaça & Exposição, Stamina 1ª pessoa, Sanidade `50%/30%` e 12 Skills Contaminadas | Engenheiro | [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) (`60da5c6` → `ad985a2`) | Concluído |
| PO-09 | Rodada de hardening pós-Issue `#6` (5 fixes) | Bug Fix | `7449c09` → `0a9ce0c` | Concluído |
| CC-01 | `[Ciclo Criativo 1]` 4 plantas `ROOMS/` do Ato 1, 2 diálogos `DIALOGUES/` e calibração `CYCLE5_PACING_AND_L10N.md` | Criativo / Design | `92d2c8b` | Concluído |
| PO-07 | `[Ciclo 5]` Estados do Mundo (Relógio 4 blocos + 6 Distritos `NORMAL → WARNING → CORROMPIDA` + matriz 2×2 + integração `systems/roguelike/`) e Localização Híbrida (5 idiomas, CSV + JSON) + save v4 | Engenheiro | [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) (`6f2da22` → `37b851e`) | Concluído |
| PO-14 | Rodada de hardening pós-Ciclo 5 (4 fixes: validação v4, `advance_blocks <= 0`/Bar fechado, `load_all` transacional/cleanup `TranslationServer`, guarda de idioma em combate/diálogo e refresh `GameHUD`) | Bug Fix | `1d65a40` → `d3f4d88` | Concluído |
| EC-01 | `[Etapa Criativa 01]` Blueprint da Demo MVP (`DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`, `UI_UX_SPEC.md`, `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`) | Criativo / Design | `fcc1d4f` | Concluído |
