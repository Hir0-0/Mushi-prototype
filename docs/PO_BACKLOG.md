# Backlog — Mushi Prototype

*Última atualização: 2026-12-15 (alinhamento Canon Master v4 `807ba07` — plano de 3 Patches)*

Legenda de status: `Concluído` · `Em andamento` · `Pronto` · `Planejado` · `Bloqueado`

---

## Prioridade Alta (agora — Alinhamento Canon v4 & Vertical Slice Ato 1)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| CV4-01 | `[Canon v4 — Patch 1]` Dados, lore, roteiro `demo_ato1_completo.md`, puzzle `84-07-TK` → `74-09-13` (3 discos numéricos), itens de ritual (chiclete/café), `.38` (`2+4` balas), dedução 3 pistas e L10N 5 idiomas | Engenheiro | [#12](https://github.com/Hir0-0/Mushi-prototype/issues/12) | Pronto | **1º na fila (baixa complexidade):** alinha textos/puzzle/dados antes da refatoração de combate. |
| CV4-02 | `[Canon v4 — Patch 2 / Frente B]` Refatoração Combate Tempo Real estilo *Sulfur* (sem turnos/AP: recarga `[R]`, corpo a corpo, esquiva Stamina, `[Q]` *Phármakon*, extração `[E]`, PTSD `[C]` `15→0`, *gore* `#6B1D24`) + Redesign UI/UX v2.0 (`DetectiveNotebookUI` 4 abas, retículo `80×16`, viewmodels `vm_*`, retratos `por_*`, shader Bayer 4×4) | Engenheiro | [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) | Planejado | **2º na fila (alta complexidade):** depende de `CV4-01` (`#12`). |
| CV4-03 | Hardening pós-Patch 2 (combate tempo real *Sulfur*, PTSD `15→0`, `DetectiveNotebookUI`, retículo, viewmodels, shader Bayer 4×4 e retrocompatibilidade v4) | Bug Fix | — (abrir `bug` se houver achados) | Planejado | Janela dedicada obrigatória após a grande refatoração do Patch 2 (`#10`). |
| CV4-04 | `[Canon v4 — Patch 3]` Tempo Híbrido (tick tempo real pausável + saltos), Cena 1 no Sedã, novos interiores **Motel Hub (Quarto 4 + Minigame 1)** e **Delegacia (3 rotas)**, **Minigame 2** no Bar e evolução da trilha para **Entrada das Minas Abandonadas** (vagonetas + Estágio 3 + Casulo) | Engenheiro | [#13](https://github.com/Hir0-0/Mushi-prototype/issues/13) | Planejado | **3º na fila (média/alta complexidade):** depende de `CV4-02` + `CV4-03`. |

---

## Prioridade Média (próximo)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| CV4-05 | Hardening final da Vertical Slice pós-Patch 3 (Tempo Híbrido, 5 áreas, 3 rotas Delegacia, Minigames 1–2 e combate das Minas + Casulo) | Bug Fix | — | Planejado | Após conclusão e playtest do Patch 3 (`#13`). |
| DM-06 | `[Demo MVP — Frente C (Áudio)]` Integração dos 15 áudios CC0 `.ogg` (14 obrigatórios + 1 opcional `sfx_step_concrete.ogg`) em `MUSHI/02_FINAL/audio/` e fechamento da Issue `#11` | Assets | [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11) | Bloqueado | Adiado para após a Vertical Slice (Patches 1–3); aguarda upload dos `.ogg` em `MUSHI/02_FINAL/audio/`. |

---

## Prioridade Baixa (futuro — Ciclo 6 & Atos 2–3)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-11 | `[Mobile/UX]` Joystick virtual visual dinâmico e botões touch no `GameHUD` | Engenheiro | [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) | Planejado | Ciclo 6 (Polimento e Mobile UX). |
| PO-12 | `[Ciclo 6]` Expansão dos 15 locais restantes de Ashpine (Atos 2–3), 4 Finais e verificação de exportação PC/Android | Engenheiro | — | Planejado | Após Vertical Slice Ato 1 validada. |

---

## Bloqueados
| ID | Tarefa | Bloqueado por | Ação necessária |
|----|--------|---------------|-----------------|
| DM-06 | Integração do Lote Áudio CC0 (15 `.ogg`) — fechamento da Issue `#11` | Decisão do Diretor de deixar áudio para depois + upload em `MUSHI/02_FINAL/audio/` | Após Patches 1–3 + Bug Fix, Diretor subir os `.ogg` CC0 em `MUSHI/02_FINAL/audio/` e acionar `integrate_all` no chat Assets. |

---

## Concluídos (Histórico)
| ID | Tarefa | Chat | Issue / Commits | Status |
|----|--------|------|-----------------|--------|
| C1-01 | `[Ciclo 1]` MVP Base Jogável (Godot 4.7.2, FPS, salas, HUD, input unificado, save multi-slot, GUT + CI) | Engenheiro | `9c51a2c` → `4231aa9` | Concluído |
| C2-01 | `[Ciclo 2]` Combate stub 1vN por AP com mira FPS e pontos fracos | Engenheiro | [#1](https://github.com/Hir0-0/Mushi-prototype/issues/1) (`59a29d3` → `65d5f97`) | Concluído |
| A1-01 | Catalogação inicial de placeholders, manifesto e sincronização com Google Drive | Assets | `bf22774` | Concluído |
| BF-01 | Rodada de hardening pós-Ciclo 2 (8 correções) | Bug Fix | `833782d` → `40cbc95` | Concluído |
| PO-01 | Pipeline fail-closed de migração de schema no `SaveManager` (`v1 -> v2`) | Engenheiro | [#5](https://github.com/Hir0-0/Mushi-prototype/issues/5) (`993735d`, `3305b1c`) | Concluído |
| PO-02 | `[Ciclo 3]` Investigação, 12 skills mentais, dedução e motor de diálogo stub | Engenheiro | [#2](https://github.com/Hir0-0/Mushi-prototype/issues/2) (`a00f7eb` → `f6feee4`) | Concluído |
| BF-02 | Rodada de hardening pós-Ciclo 3 + playtest (5 fixes incl. `F6` quick-load) | Bug Fix | `52300e2` → `9326118` | Concluído |
| PO-04 | `[Ciclo 4]` Geração procedural metroidvania por seed, encontros, loot, inventário e save v3 | Engenheiro | [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) (`ba8d9a4` → `9aae90a`) | Concluído |
| A2-01 | Atualização do manifesto pós-Ciclo 4 | Assets | `1565830` | Concluído |
| BF-03 | Rodada de hardening pós-Ciclo 4 (10 fixes) | Bug Fix | `e0c7c3f` → `1207f92` | Concluído |
| CC-00 | `[Ciclo Criativo 0]` Publicação dos 10 documentos oficiais de design em `docs/design/` | Criativo / Design | `cc797c6` | Concluído |
| PO-08 | Alinhamento de `assets_manifest.json`, `docs/ASSETS_NEEDED.md`, `ASSETS_SYNC.md` e Drive ao padrão pixel art retrô | Assets | [#8](https://github.com/Hir0-0/Mushi-prototype/issues/8) (`b7d5f1c`) | Concluído |
| PO-06 | `[Combate & Skills]` Equipamentos + *Phármakon*, Carapaça & Exposição, Stamina 1ª pessoa, Sanidade `50%/30%` e 12 Skills Contaminadas | Engenheiro | [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) (`60da5c6` → `ad985a2`) | Concluído |
| PO-09 | Rodada de hardening pós-Issue `#6` (5 fixes) | Bug Fix | `7449c09` → `0a9ce0c` | Concluído |
| CC-01 | `[Ciclo Criativo 1]` 4 plantas `ROOMS/` do Ato 1, 2 diálogos `DIALOGUES/` e calibração `CYCLE5_PACING_AND_L10N.md` | Criativo / Design | `92d2c8b` | Concluído |
| PO-07 | `[Ciclo 5]` Estados do Mundo (Relógio 4 blocos + 6 Distritos `NORMAL → WARNING → CORROMPIDA` + matriz 2×2) e Localização Híbrida (5 idiomas) + save v4 | Engenheiro | [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) (`6f2da22` → `37b851e`) | Concluído |
| PO-14 | Rodada de hardening pós-Ciclo 5 (4 fixes) | Bug Fix | `1d65a40` → `d3f4d88` | Concluído |
| EC-01 | `[Etapa Criativa 01]` Blueprint da Demo MVP (`DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`, `UI_UX_SPEC.md`, `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`) | Criativo / Design | `fcc1d4f` | Concluído |
| DM-01 | `[Demo MVP — Frente C Visuais]` Pasta `weapons/` no Drive, manifesto v2.1.0 e integração de **26/26 PNGs finais + 5/5 legados** | Assets | [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11) (`ffd9ec8`, `1572ed7`) | Concluído *(issue aberta só p/ áudio)* |
| DM-02 | `[Demo MVP — Frente A]` `InteractiveDoor3D`, 4 salas-âncora reais com 26 PNGs, Lanterna `[F]`, *headbob*, corte *yohaku*, puzzle Cooperativa e fluxo Ato 1 | Engenheiro | [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9) (`bf41649`) | Concluído |
| CV4-00 | `[Consolidação Canon Master v4]` 17 arquivos oficiais em `docs/design/` (`CANON_MASTER.md`, `ENREDO_3_ATOS_COMPLETO.md`, `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` v2.0, `UI_UX_SPEC.md` v2.0, `DIALOGUES/demo_ato1_completo.md`) | Criativo / Design | `807ba07` | Concluído |
