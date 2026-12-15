# Status do Projeto — Atualizado em 2026-12-15

## Visão geral
- **Fase atual:** **Canon Master v4 — Início do Patch 2 / Frente B (`Issue #10` — Combate Tempo Real estilo *Sulfur* + Redesign UI/UX v2.0)** (Patch 1 `#12` **100% concluído** em `c220bf5`)
- **% concluído Canon v4:** Patch 1 (`#12`): **100%** | Patch 2 / Frente B (`#10`): **0% (pronto para proposta técnica REA)** | Patch 3 (`#13`): **0%** | Áudio CC0 (`#11`): **Adiado p/ pós-Patch 3**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `c220bf5`, run `49547809551` — 25s; 29 scripts, 119/119 testes, 2161 asserts, 0 falhas, 0 warnings, 0 órfãos)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit da atualização dos docs de PO pós-Patch 1 `#12` liberando o disparo da proposta técnica REA do Patch 2 `#10` no chat Engenheiro)

---

## Chats operacionais

### Engenheiro *(PRONTO PARA DISPARO — PATCH 2 / FRENTE B `Issue #10`)*
- **Concluído recente:** **Patch 1 (`#12` fechada)** em `c220bf5` (CI verde `49547809551`): cadeado `74-09-13` (3 discos numéricos + dica falsa `"76"` em `< 50%`), roteiro Ato 1 v4 (`act1_demo_data.gd`), itens de ritual (`chewing_gum`, `coffee_cup`), `.38` (`2+4`), dedução de 3 pistas (`deduction_mines_origin`) + efeito *Letes* (diálogo e inventário) e 100% paridade L10N nos 5 idiomas (29 scripts, 119/119 testes).
- **Tarefa atual (Alta Complexidade — `docs/handoffs/engenheiro.md`):** **Proposta Técnica REA do Patch 2 / Frente B (`Issue #10`)** — refatoração de `systems/combat/` de turnos/AP para **Combate Tempo Real estilo *Sulfur*** (tiro/recarga manual `[R]`, corpo a corpo, esquiva Stamina, `[Q]` *Phármakon*, extração segurando `[E]`, contagem PTSD `[C]` `15→0`, *gore* `#6B1D24`) + **Redesign UI/UX v2.0** (sem AP, zero `Label3D`/barra debug, Retículo `ui_reticle_sheet.png`, Viewmodels `vm_*.png`, Caderno `DetectiveNotebookUI` 4 abas com `ui_notebook_paper.png`, Diálogo Noir com `por_*.png` e shader Bayer 4×4).
- **Próximos na fila sequencial:** Janela dedicada de **Bug Fix pós-Patch 2** → **Patch 3 (`#13`)** → Bug Fix pós-Patch 3 → **Áudio CC0 (`#11`)**.

### Bug Fix
- **Em andamento:** **Standby** (0 bugs abertos). Próxima janela dedicada **logo após o Patch 2 (`#10`)** para auditar profundamente o novo combate tempo real *Sulfur* + UI v2.0.

### Assets
- **Em andamento:** **Standby.** Todos os 26/26 PNGs já estão em `res://assets/final/` (`1572ed7`) — os 10 PNGs de UI e Viewmodels (`ui_reticle_sheet.png`, `ui_notebook_paper.png`, `por_*.png`, `vm_*.png`) entram em cena agora no Patch 2 (`#10`). Issue `#11` aberta apenas para Lote Áudio CC0 pós-Patch 3.

### Criativo / Design
- **Em andamento:** **Standby** (Canon Master v4 concluído em `807ba07`).

---

## Aprovações pendentes com o Diretor
1. **Commit da atualização dos docs de PO pós-Patch 1 (`docs(po): close Patch 1 (#12) and prepare Patch 2 / Frente B (#10) handoff`)** — chat **PO** — *risco se não aprovar:* o chat Engenheiro não puxa o handoff atualizado do Patch 2 (`#10`) ao dar `git pull origin main`.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 3 docs de PO atualizados na `main`.
2. **Diretor colar a mensagem do Patch 2 / Frente B (`#10`) no chat Engenheiro** para receber a **Proposta Técnica Arquitetural REA** (etapa crítica, dado o porte da refatoração *Sulfur* + UI v2.0).
3. **Diretor trazer a proposta do Patch 2 (`#10`) aqui no PO** para revisão técnica aprofundada antes de liberar a implementação.

---

## Riscos e conflitos
- **Zero concorrência ativa:** somente o chat **Engenheiro** atuará no Patch 2 (`#10`).
- **Porte da refatoração (`#10`):** substituir turnos/AP por tempo real *Sulfur* + unificar 4 HUDs em `GameHUD` contínuo + `DetectiveNotebookUI` é a maior mudança técnica do projeto. Exigir na proposta REA:
  1. Preservação de retrocompatibilidade de saves `v1–v4` (tolerando chaves legadas `ap`/`max_ap` em `PlayerStats.apply_dict()`/`SaveSlotData`);
  2. Lista transparente de quais testes antigos de turnos/AP serão migrados para *Sulfur* mantendo 100% dos demais testes verdes;
  3. Compatibilidade do shader Bayer 4×4 com `gl_compatibility` e `--headless --rendering-driver dummy` (0 warnings/erros no CI);
  4. Todos os sprites `ui_reticle_sheet.png` (`80×16`), `ui_notebook_paper.png`, `por_*.png` e `vm_*.png` renderizados com `TEXTURE_FILTER_NEAREST` e botões com `FOCUS_NONE`.
