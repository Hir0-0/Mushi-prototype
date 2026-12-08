# Backlog — Mushi Prototype

*Última atualização: 2026-12-07 (organização do Ciclo 4)*

Legenda de status: `Concluído` · `Em andamento` · `Pronto` · `Planejado` · `Bloqueado`

---

## Prioridade Alta (agora)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-04 | `[Ciclo 4]` Geração procedural de salas metroidvania (seed determinística), encontros periódicos, tabela de loot e inventário persistente (incl. migração `v2 -> v3` no `SaveSchemaMigrator`) | Engenheiro | [#3](https://github.com/Hir0-0/Mushi-prototype/issues/3) | Pronto | Próximo marco oficial do `ROADMAP.md` (`systems/roguelike/`). Iniciar pela proposta de plano técnico REA. |

---

## Prioridade Média (próximo)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-05 | Auditoria e hardening pós-Ciclo 4 (procedural, inventário, save v3 e transições em `main.gd`) | Bug Fix | — (abrir issues `bug` conforme achados) | Planejado | Executar após conclusão e playtest do Ciclo 4. |
| PO-06 | `[Combate]` Pilha de compra/descarte do deck leve + feedback visual/sonoro de ponto fraco + modificadores das 12 skills | Engenheiro | [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) | Pronto | Desbloqueado pelo Ciclo 3 (`MentalSkills`). Previsto após Ciclo 4 (ou antes, se o Diretor preferir). |
| PO-07 | Integração dos 5 assets finais de ambiente e ícone do projeto (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker`, `project_icon`) | Assets | — | Bloqueado | Aguarda upload dos arquivos finais pelo Diretor em `MUSHI/02_FINAL/` no Google Drive + CI verde. |

---

## Prioridade Baixa (futuro)
| ID | Tarefa | Chat | Issue | Status | Notas / Dependências |
|----|--------|------|-------|--------|----------------------|
| PO-08 | `[Ciclo 5]` Localização híbrida (CSV UI + JSON diálogos em `pt-BR`, `en`, `fr`, `jp`, `es`) e estados do mundo (dia/noite, normal/corrompida) | Engenheiro | — (abrir no início do Ciclo 5) | Planejado | Previsto no `ROADMAP.md` após Ciclo 4. |
| PO-09 | `[Mobile/UX]` Joystick virtual visual dinâmico e botões touch no `GameHUD` | Engenheiro | [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) | Planejado | Ciclo 6 (Polimento e Mobile UX). |
| PO-10 | `[Ciclo 6]` Efeitos visuais/sonoros de baixa Sanidade e verificação de exportação PC/Android | Engenheiro | — (abrir no Ciclo 6) | Planejado | Previsto no `ROADMAP.md`. |
| PO-11 | Catalogação e substituição de assets dos Ciclos 2–4 (inimigos, ícones das 12 skills, pistas, retratos, módulos de sala, ícones de itens, SFX) | Assets | — | Bloqueado | Aguarda introdução de arquivos placeholder em `assets/` pelo Engenheiro e arte final no Drive. |

---

## Bloqueados
| ID | Tarefa | Bloqueado por | Ação necessária |
|----|--------|---------------|-----------------|
| PO-07 | Integração dos 5 placeholders catalogados (`assets_manifest.json`) | Arte final ausente em `02_FINAL/` no Google Drive | Diretor subir arquivos finais em `MUSHI/02_FINAL/` (ou decidir usar packs CC0) e acionar `check_ready` no chat Assets com CI verde. |
| PO-11 | Assets de combate/investigação/procedural | Elementos ainda são procedurais via código (`docs/ASSETS_NEEDED.md` §2) | Engenheiro introduzir slots/arquivos placeholder em `assets/` quando pertinente, e então rodar `update_manifest` no chat Assets. |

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
| BF-02 | Rodada de hardening pós-Ciclo 3 + playtest (5 fixes: `DialogueEngine`, `InvestigationHUD`, `ESC` em modal, trava em `VICTORY`/`DEFEAT` e atalho `F6` quick-load) | Bug Fix | `52300e2` → `9326118` | Concluído |
