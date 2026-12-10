# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-10 (pós-hardening Ciclo 5 `d3f4d88` — standby)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Excelente rodada de 4 fixes pós-Ciclo 5 concluída (`1d65a40` → `d3f4d88`, CI verde `48544984120` em 25s), 0 issues `bug` abertas.
- **Próxima tarefa:** Aguardar o chat **Engenheiro** concluir a **Frente A da Demo MVP (`Issue #9`)** para executar a janela de auditoria/hardening pós-Frente A (portas `InteractiveDoor3D`, 4 salas reais, Lanterna `[F]`, *headbob*, puzzle `84-07-TK` e transições).

## Contexto importante que você precisa saber
- Todos os seus 4 fixes pós-Ciclo 5 (`1d65a40` → `d3f4d88`) foram registrados no handoff do Engenheiro como contratos de regressão obrigatórios.
- O projeto está agora na fase **Demo MVP Jogável ("Uma Noite em Ashpine")**, fatiada sequencialmente em `#11` (Assets manifesto/Drive), `#9` (Engenheiro Frente A), hardening Bug Fix, `#10` (Engenheiro Frente B) e hardening Bug Fix.

## Restrições específicas deste ciclo
- Não editar nem commitar arquivos enquanto Assets (`#11`) e Engenheiro (`#9`) estiverem ativos.

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta no momento.

## O que NÃO fazer neste ciclo
- Não iniciar features (`#9`, `#10`, `#4`) nem manifesto de assets (`#11`).
- Não alterar `project.godot`, `docs/design/*`, `assets/`, `assets_manifest.json` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
