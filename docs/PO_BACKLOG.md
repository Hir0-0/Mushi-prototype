# Backlog — Mushi Prototype

*Última atualização: 2026-12-09 (pós-Ciclo 5 `#7` `37b851e` — janela Bug Fix)*

Legenda de status: `Concluído` · `Em andamento` · `Pronto` · `Planejado` · `Bloqueado`

---

## Prioridade Alta (agora)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-14 | Auditoria e hardening pós-Ciclo 5 (`systems/world/*`, `LocalizationManager`, `locales/*`, `WorldHUD`, `SaveSchemaMigrator` v4 e `scenes/main.gd` + achados do playtest) | Bug Fix | — (abrir issues `bug` conforme achados) | Em andamento | Janela ativa agora com Engenheiro, Criativo e Assets em standby. |

---

## Prioridade Média (próximo)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| CC-02 | `[Ciclo Criativo 2]` Módulos procedurais de bioma, salas-âncora dos Atos 2–3 e revisão de assets (`CREATIVE_CYCLES.md` §4) | Criativo / Design | — | Pronto | Próxima etapa criativa opcional antes ou após o Ciclo 6 (decisão do Diretor). |
| PO-11 | `[Mobile/UX]` Joystick virtual visual dinâmico e botões touch no `GameHUD` | Engenheiro | [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) | Pronto | Ciclo 6 (Polimento e Mobile UX). |
| PO-12 | `[Ciclo 6]` Efeitos visuais/sonoros de baixa Sanidade (`< 50%` *Actéon* / `< 30%` Colapso) e verificação de exportação PC/Android | Engenheiro | — (abrir no início do Ciclo 6) | Planejado | Ancorado em `ART_DIRECTION.md` §4.3. |
| PO-10 | Integração dos 5 assets finais de ambiente e ícone do projeto (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker` em `128×128` pixel art; `project_icon` `512×512`) | Assets | — | Bloqueado | Manifesto já alinhado (`#8`); aguarda upload de arte final em `MUSHI/02_FINAL/` pelo Diretor. |

---

## Prioridade Baixa (futuro)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-13 | Catalogação e substituição de sprites billboard 2D de NPCs/inimigos, ícones `64×64` (12 skills, equipamentos, *phármakon*) e UI analógica anos 1980 | Assets | — | Bloqueado | Aguarda introdução de slots/placeholders em `assets/` e produção de arte final no Drive. |

---

## Bloqueados
| ID | Tarefa | Bloqueado por | Ação necessária |
|----|--------|---------------|-----------------|
| PO-10 | Integração dos 5 placeholders catalogados (`assets_manifest.json`) | Arte final ausente em `02_FINAL/` no Google Drive | Diretor subir arquivos finais (`128×128` pixel art / `512×512` ícone) em `MUSHI/02_FINAL/` e acionar `check_ready` no chat Assets. |
| PO-13 | Sprites billboard 2D e ícones `64×64` | Elementos ainda são procedurais via código (`docs/ASSETS_NEEDED.md` §2) | Engenheiro introduzir slots/arquivos placeholder em `assets/` e Assets rodar `update_manifest`. |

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
| PO-09 | Rodada de hardening pós-Issue `#6` (5 fixes: Stamina accum reset, `CombatHUD` cleanup, marcador *Actéon* ativo, rebote AP/`max_sanity`/distância e sync HUDs) | Bug Fix | `7449c09` → `0a9ce0c` | Concluído |
| CC-01 | `[Ciclo Criativo 1]` 4 plantas `ROOMS/` do Ato 1, 2 diálogos `DIALOGUES/` e calibração `CYCLE5_PACING_AND_L10N.md` | Criativo / Design | `92d2c8b` | Concluído |
| PO-07 | `[Ciclo 5]` Estados do Mundo (Relógio 4 blocos + 6 Distritos `NORMAL → WARNING → CORROMPIDA` + matriz 2×2 + integração `systems/roguelike/`) e Localização Híbrida (5 idiomas, CSV + JSON) + save v4 | Engenheiro | [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) (`6f2da22` → `37b851e`) | Concluído |
