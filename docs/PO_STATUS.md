# Status do Projeto — Atualizado em 2026-12-07

## Visão geral
- **Fase atual:** **Início do Ciclo 4 — Geração Procedural (Roguelike Leve) e Inventário (Issue `#3`)** (Ciclo 3 + Playtest + Hardening Bug Fix concluídos)
- **% concluído por ciclo:** Ciclo 1 (MVP Base): **100%** | Ciclo 2 (Combate Stub + Hardening): **100%** | Ciclo 3 (Investigação, 12 Skills, Diálogo, Save v2 + Hardening): **100%** | Ciclo 4 (Procedural & Inventário): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `9326118`, run `47903931271` — 24s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 2 (commit dos docs de PO atualizados para o Ciclo 4 + disparo da proposta técnica do Ciclo 4 `#3` no chat Engenheiro)

---

## Chats operacionais

### Engenheiro
- **Em andamento:** Pronto para iniciar o **Ciclo 4 — Issue `#3`** (`[Ciclo 4] Geração procedural de salas metroidvania, encontros e inventário`), começando pela **proposta de plano técnico REA** antes de codar.
- **Concluído recente:** Etapa 0 (`#5`) + Ciclo 3 (`#2`) concluídos e fechados no GitHub (`993735d` → `f6feee4`).
- **Aguardando aprovação:** Disparo do Diretor para elaborar a proposta técnica do Ciclo 4 (`#3`).
- **Bloqueado por:** Nada.

### Bug Fix
- **Em andamento:** **Standby** (0 issues `bug` abertas; aguarda fechamento do Ciclo 4 ou bug bloqueante).
- **Concluído recente:** Rodada de hardening pós-Ciclo 3 + correção de playtest concluída na `main` (5 commits, `52300e2` → `9326118`):
  - `52300e2` — validação fail-closed de escolhas, ordem de sinais e cleanup em `DialogueEngine`.
  - `7bec73c` — limpeza de widgets de diálogo, marcadores de pistas e feedback ao fechar `InvestigationHUD`.
  - `d70522c` — bloqueio de captura de cursor via `ESC` enquanto modal de investigação estiver aberto.
  - `69ac109` — manter movimento travado e investigação desabilitada durante a tela `VICTORY`/`DEFEAT` do combate.
  - `9326118` — adição do atalho `F6` para quick-load (mantendo `F9`) para evitar conflito com o pause `F9` do editor Godot.
- **Aguardando aprovação:** Nada.
- **Bloqueado por:** Nada.

### Assets
- **Em andamento:** **Standby** aguardando upload de arquivos finais em `MUSHI/02_FINAL/` no Google Drive pelo Diretor (e confirmação do CI verde no `9326118`).
- **Concluído recente:** Catalogação inicial dos 5 placeholders em disco (`bf22774`). Os 6 grupos procedurais via código estão documentados em `docs/ASSETS_NEEDED.md` §2.
- **Aguardando aprovação:** Nada.
- **Bloqueado por:** Arte final ausente em `02_FINAL/` no Google Drive.

---

## Aprovações pendentes com o Diretor
1. **Disparo da proposta técnica do Ciclo 4 (`#3`) no chat Engenheiro** — Diretor → **Engenheiro** — *alternativa:* caso queira puxar `#6` (evolução do combate com deck + 12 skills) antes do Ciclo 4, avise aqui antes de disparar.

---

## Próximos passos sugeridos
1. **Diretor colar a mensagem do Ciclo 4 (`#3`) no chat Engenheiro** para receber a proposta de plano técnico REA (gerador determinístico em `systems/roguelike/`, inventário persistente, migração `v2 -> v3`, integração não-regressiva com `SceneRouter`/`CombatManager`/`DialogueEngine` e plano de testes GUT).
2. **Diretor trazer a proposta do Engenheiro para o chat PO** para revisão técnica antes de aprovar a implementação.
3. **Manter Bug Fix e Assets em standby** durante o Ciclo 4 para evitar colisão em `scenes/main.gd`, `systems/save/` e `ui/`.

---

## Riscos e conflitos
- **Atenção aos 5 novos fixes do Bug Fix (`52300e2` → `9326118`):** o Engenheiro precisa respeitar no Ciclo 4: atalho `F6`/`F9` em `UnifiedInput`/`GameHUD`, bloqueio de `ESC` com modais abertos (`d70522c`), trava durante `VICTORY`/`DEFEAT` (`69ac109`) e limpeza completa de modais ao fechar (`7bec73c`).
- **Evolução de Save (`v2 -> v3`):** persistir inventário e estado/seed procedural no `SaveSlotData` exige estender `SaveSchemaMigrator` para `v2 -> v3` mantendo retrocompatibilidade `v1 -> v2 -> v3` fail-closed.
- **Preservação das salas fixas de regressão:** a geração procedural em `systems/roguelike/` NÃO pode quebrar os contratos de `test_room` e `secondary_room` usados pelos testes dos Ciclos 1, 2 e 3.
- **Serialização em `scenes/main.gd`:** manter **Bug Fix** em standby durante o Ciclo 4.
