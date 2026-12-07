# Backlog — Mushi Prototype

*Última atualização: 2026-12-07*

Legenda de status: `Concluído` · `Em andamento` · `Pronto` · `Planejado` · `Bloqueado`

---

## Prioridade Alta (agora)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-01 | Pipeline de migração de schema no `SaveManager` (`v1 -> v2`) | Engenheiro | [#5](https://github.com/Hir0-0/Mushi-prototype/issues/5) | Pronto | Pré-requisito recomendado antes de persistir pistas/skills no Ciclo 3; preservar validações de `524c296`. |
| PO-02 | `[Ciclo 3]` Investigação, 12 skills mentais, dedução e motor de diálogo stub | Engenheiro | [#2](https://github.com/Hir0-0/Mushi-prototype/issues/2) | Pronto | Próximo marco do `ROADMAP.md` (`systems/investigation/`, `systems/dialogue/`). Depende de `PO-01` para persistência retrocompatível. |

---

## Prioridade Média (próximo)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-03 | `[Combate]` Pilha de compra/descarte do deck leve + feedback visual/sonoro de ponto fraco + modificadores das 12 skills | Engenheiro | [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) | Planejado | Parte dos modificadores mentais depende de `PO-02` (Ciclo 3). |
| PO-04 | `[Ciclo 4]` Geração procedural de salas metroidvania (seed determinística), encontros periódicos e inventário | Engenheiro | [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) | Planejado | Em `systems/roguelike/`. Executar após conclusão e hardening do Ciclo 3. |
| PO-05 | Integração dos 5 assets finais de ambiente e ícone do projeto (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker`, `project_icon`) | Assets | — | Bloqueado | Aguarda upload dos arquivos finais pelo Diretor em `02_FINAL/` no Google Drive. |

---

## Prioridade Baixa (futuro)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-06 | `[Ciclo 5]` Localização híbrida (CSV UI + JSON diálogos em `pt-BR`, `en`, `fr`, `jp`, `es`) e estados do mundo (dia/noite, normal/corrompida) | Engenheiro | — (abrir no início do Ciclo 5) | Planejado | Previsto no `ROADMAP.md` após Ciclo 4. |
| PO-07 | `[Mobile/UX]` Joystick virtual visual dinâmico e botões touch no `GameHUD` | Engenheiro | [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) | Planejado | Ciclo 6 (Polimento e Mobile UX). |
| PO-08 | `[Ciclo 6]` Efeitos visuais/sonoros de baixa Sanidade e verificação de exportação PC/Android | Engenheiro | — (abrir no Ciclo 6) | Planejado | Previsto no `ROADMAP.md`. |
| PO-09 | Catalogação e substituição de assets dos Ciclos 2–4 (inimigos, ícones das 12 skills, pistas, retratos, SFX) | Assets | — | Bloqueado | Aguarda introdução de arquivos placeholder em `assets/` pelo Engenheiro e arte final no Drive. |

---

## Bloqueados
| ID | Tarefa | Bloqueado por | Ação necessária |
|----|--------|---------------|-----------------|
| PO-05 | Integração dos 5 placeholders catalogados (`assets_manifest.json`) | Arte final ausente em `02_FINAL/` no Google Drive | Diretor subir arquivos finais em `MUSHI/02_FINAL/` (ou decidir usar packs CC0) e acionar `check_ready` no chat Assets. |
| PO-09 | Assets de combate/investigação (inimigos, skills, pistas, SFX) | Elementos ainda são 100% procedurais via código | Engenheiro introduzir slots/arquivos placeholder em `assets/` quando pertinente, e então rodar `update_manifest` no chat Assets. |

---

## Concluídos (Histórico)
| ID | Tarefa | Chat | Issue / Commits | Status |
|----|--------|------|-----------------|--------|
| C1-01 | `[Ciclo 1]` MVP Base Jogável (Godot 4.7.2, FPS, salas, HUD, input unificado, save multi-slot, GUT + CI) | Engenheiro | `9c51a2c` → `4231aa9` | Concluído |
| C2-01 | `[Ciclo 2]` Combate stub 1vN por AP com mira FPS e pontos fracos | Engenheiro | [#1](https://github.com/Hir0-0/Mushi-prototype/issues/1) (`59a29d3` → `65d5f97`) | Concluído |
| A1-01 | Catalogação inicial de placeholders, manifesto e sincronização com Google Drive | Assets | `bf22774` | Concluído |
| BF-01 | Rodada de hardening pós-Ciclo 2 (8 correções em save, combat manager, HUD, main e alvos 3D) | Bug Fix | `833782d` → `40cbc95` | Concluído |
