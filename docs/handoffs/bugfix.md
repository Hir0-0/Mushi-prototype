# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-15 (Canon Master v4 — standby aguardando Patch 2 `#10`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** 0 issues `bug` abertas (CI verde em `807ba07`).
- **Por que não rodar janela agora sobre a Frente A (`bf41649`):** o Canon Master v4 (`807ba07`) vai alterar o puzzle `84-07-TK` → `74-09-13` no **Patch 1 (`#12`)** e refatorar completamente combate (turnos/AP → tempo real *Sulfur*) + HUD no **Patch 2 (`#10`)**. Rodar hardening antes dessas mudanças geraria retrabalho descartável.
- **Próximas janelas dedicadas:**
  1. **Janela 1 — Pós-Patch 2 (`#10`):** auditoria profunda do novo Combate Tempo Real *Sulfur* (recarga `[R]`, esquiva Stamina, `[Q]` *Phármakon*, extração `[E]`, PTSD `[C]` `15→0`), `DetectiveNotebookUI` 4 abas, retículo `80×16`, viewmodels, shader Bayer 4×4 e retrocompatibilidade de saves v1–v4.
  2. **Janela 2 — Pós-Patch 3 (`#13`):** auditoria final da Vertical Slice completa (Tempo Híbrido, 5 áreas, 3 rotas da Delegacia, Minigames 1–2 e combate das Minas + Casulo).

## Restrições específicas deste ciclo
- Não editar nem commitar arquivos enquanto o Engenheiro executa os Patches `#12` e `#10` (ou acionar antes somente se surgir bug bloqueante).

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta no momento.

## O que NÃO fazer neste ciclo
- Não iniciar features (`#12`, `#10`, `#13`, `#4`) nem tarefas de assets (`#11`).
- Não alterar `project.godot`, `docs/design/*`, `assets/`, `assets_manifest.json` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
