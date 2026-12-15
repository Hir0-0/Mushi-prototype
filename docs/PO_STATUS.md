# Status do Projeto — Atualizado em 2026-12-15

## Visão geral
- **Fase atual:** **Canon Master v4 — Patch 2 / Frente B em implementação (`Issue #10` — Combate Tempo Real estilo *Sulfur* + Redesign UI/UX v2.0)** (Patch 1 `#12` **100% concluído** em `c220bf5`)
- **% concluído Canon v4:** Patch 1 (`#12`): **100%** | Patch 2 / Frente B (`#10`): **Em implementação (proposta REA aprovada)** | Patch 3 (`#13`): **0%** | Áudio CC0 (`#11`): **Adiado p/ pós-Patch 3**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `c220bf5`, run `49547809551` — 25s; 29 scripts, 119/119 testes, 2161 asserts, 0 falhas, 0 warnings, 0 órfãos)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 0 (proposta arquitetural do Patch 2 / Frente B `#10` aprovada pelo Diretor com as 2 confirmações + 3 ressalvas)

---

## Chats operacionais

### Engenheiro *(ATIVO — IMPLEMENTANDO PATCH 2 / FRENTE B `Issue #10`)*
- **Em andamento:** Implementando o **Patch 2 / Frente B (`Issue #10`)** após aprovação da proposta REA (`CombatManager` tempo real *Sulfur* `step(delta)`, `SanityRules` reload multiplier, `DetectiveNotebookUI` 4 abas com `ui_notebook_paper.png`, `GameHUD` contínuo sem AP + `ui_reticle_sheet.png` + 4 viewmodels `vm_*`, Diálogo Noir com 4 `por_*` + zoom FOV `75°→62°`, `PauseMenuOverlay`, `RetroPostProcessOverlay` Bayer 4×4 headless-safe + 31 suítes GUT).
- **Concluído recente:** **Patch 1 (`#12` fechada)** em `c220bf5` (CI verde `49547809551`: 29 scripts, 119/119 testes).
- **Próximos na fila sequencial:** Janela dedicada de **Bug Fix pós-Patch 2** → **Patch 3 (`#13`)** → Bug Fix pós-Patch 3 → **Áudio CC0 (`#11`)**.

### Bug Fix
- **Em andamento:** **Standby** (0 bugs abertos). Próxima janela dedicada **logo após o Patch 2 (`#10`)** para auditar profundamente o novo combate tempo real *Sulfur* + UI v2.0.

### Assets
- **Em andamento:** **Standby.** Todos os 26/26 PNGs já estão em `res://assets/final/` (`1572ed7`) — os 10 PNGs de UI e Viewmodels entram em cena agora no Patch 2 (`#10`). Issue `#11` aberta apenas para Lote Áudio CC0 pós-Patch 3.

### Criativo / Design
- **Em andamento:** **Standby** (Canon Master v4 concluído em `807ba07`).

---

## Aprovações pendentes com o Diretor
Nada no momento. *(Aguardando relatório final de implementação e log GUT do Patch 2 `#10` no chat Engenheiro.)*

---

## Próximos passos sugeridos
1. **Colar a mensagem de aprovação no chat Engenheiro** (caso ainda não tenha colado) para disparar a implementação do **Patch 2 / Frente B (`#10`)**.
2. **Aguardar retorno do Engenheiro** com diff resumido e log GUT verde (31 scripts) antes de aprovar o commit na `main`.
3. **Na sequência**, abrir a **janela dedicada de Bug Fix pós-Patch 2** antes de avançar ao **Patch 3 (`#13`)**.

---

## Riscos e conflitos
- **Zero concorrência ativa:** somente o chat **Engenheiro** atuará no Patch 2 (`#10`).
- **Porte da refatoração (`#10`):** substituir turnos/AP por tempo real *Sulfur* + unificar 4 HUDs em `GameHUD` contínuo + `DetectiveNotebookUI` é a maior mudança técnica do projeto. Exigir na proposta REA:
  1. Preservação de retrocompatibilidade de saves `v1–v4` (tolerando chaves legadas `ap`/`max_ap` em `PlayerStats.apply_dict()`/`SaveSlotData`);
  2. Lista transparente de quais testes antigos de turnos/AP serão migrados para *Sulfur* mantendo 100% dos demais testes verdes;
  3. Compatibilidade do shader Bayer 4×4 com `gl_compatibility` e `--headless --rendering-driver dummy` (0 warnings/erros no CI);
  4. Todos os sprites `ui_reticle_sheet.png` (`80×16`), `ui_notebook_paper.png`, `por_*.png` e `vm_*.png` renderizados com `TEXTURE_FILTER_NEAREST` e botões com `FOCUS_NONE`.
