# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-07*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Excelente rodada de hardening pós-Ciclo 2 concluída (8 commits de `833782d` até `40cbc95`), todas as suítes GUT passando e CI verde na `main`.
- **Bugs abertos atualmente:** 0 issues abertas com label `bug`.
- **Próxima tarefa:** Aguardar acionamento do Diretor/PO caso:
  1. Surja algum bug bloqueante reportado em teste manual no Godot local, ou
  2. O chat Engenheiro conclua o **Ciclo 3** (`#5` + `#2`) e o projeto entre na próxima janela de auditoria/hardening.

## Contexto importante que você precisa saber
- O chat **Engenheiro** será acionado em seguida para implementar `#5` (migração de save `v1 -> v2`) e `#2` (Ciclo 3 — Investigação, 12 skills mentais e diálogo stub).
- Os arquivos que o Engenheiro provavelmente tocará neste ciclo incluem `systems/save/save_slot_data.gd`, `systems/save/save_manager.gd`, `systems/investigation/*`, `systems/dialogue/*`, `scenes/main.gd`, `ui/*` e `tests/*`.

## Restrições específicas deste ciclo
- **Evitar colisão de arquivos:** enquanto o Engenheiro estiver atuando no Ciclo 3, **não commitar** em `scenes/main.gd`, `systems/save/` ou `ui/` sem coordenação explícita do PO.
- Caso um bug bloqueante surja durante o Ciclo 3, o PO pausará/serializará o Engenheiro antes de liberar a correção.
- Toda correção futura deve incluir teste de regressão GUT headless correspondente e manter o CI verde.

## Referência às issues atribuídas
- Nenhuma issue de `bug` aberta no momento.

## O que NÃO fazer neste ciclo
- Não iniciar refatorações preventivas ou features de backlog (`#2`, `#3`, `#4`, `#5`, `#6` são responsabilidade do chat Engenheiro).
- Não editar arquivos de `assets/` ou `assets_manifest.json` (responsabilidade do chat Assets).
- Não alterar contratos públicos documentados em `docs/ARCHITECTURE.md` sem aprovação do PO.
