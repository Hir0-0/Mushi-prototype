# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-10 (Frente C Visuais 26/26 integrados em `1572ed7` — standby aguardando etapa de áudio)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Excelente entrega nas Partes 1 e 2 (Visuais) da Issue [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11):
  - `ffd9ec8` — `weapons/` criada no Drive + manifesto v2.0.0 expandido (46 entradas).
  - `1572ed7` — **26/26 PNGs finais da Demo MVP** integrados em `assets/final/{environment,character,ui,weapons}/` + **5/5 placeholders legados** atualizados (CI verde: 25 scripts, 107/107 testes, 1372 asserts, 0 falhas).
- **Decisão do Diretor:** a etapa do **Lote Áudio CC0** (14 `.ogg` obrigatórios + 1 opcional `sfx_step_concrete.ogg`, atualmente `pending` no manifesto) foi **adiada para depois das Frentes A (`#9`) e B (`#10`)** no Engenheiro.
- **Próxima tarefa (quando o Diretor subir os `.ogg` em `MUSHI/02_FINAL/audio/`):** rodar `check_ready` / `integrate_all` com GUT headless verde e fechar a Issue `#11`.

## Restrições específicas deste ciclo
- Manter standby enquanto o chat **Engenheiro** executa a Frente A (`#9`) e a Frente B (`#10`) consumindo os 26 PNGs já instalados em `res://assets/final/`.
- Nunca integrar assets sem CI e suíte GUT headless verdes.

## Referência às issues atribuídas
- **Aberta (pausada só p/ Lote Áudio CC0):** [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11).

## O que NÃO fazer neste ciclo
- Não alterar scripts de jogo (`systems/`, `scripts/`, `scenes/`, `ui/`), `project.godot`, `docs/design/*` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
