# Status do Projeto — Atualizado em 2026-12-09

## Visão geral
- **Fase atual:** **Alinhamento Pós-Ciclo 4 & Pós-Ciclo Criativo 0** → preparando **Issue `#8` (Assets — paralelo)** + **Issue `#6` revisada (Combate *Phármakon* / Carapaça / 12 Skills)** → **Ciclo 5 (`#7` — Estados do Mundo + Localização)**
- **% concluído por ciclo:** Ciclo 1 (MVP Base): **100%** | Ciclo 2 (Combate Stub + Hardening): **100%** | Ciclo 3 (Investigação/Diálogo/Save v2 + Hardening): **100%** | Ciclo 4 (Procedural/Inventário/Save v3 + Hardening): **100%** | Ciclo Criativo 0 (`docs/design/`): **100%** | Alinhamento `#6` / Ciclo 5 (`#7`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `cc797c6`, run `48356070767` — 22s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 0 (ordem confirmada pelo Diretor: `#8` Assets em paralelo + Engenheiro em `#6` → `#7`)

---

## Chats operacionais

### Engenheiro
- **Em andamento:** Pronto para iniciar a **proposta técnica REA da Issue `#6` revisada** (ordem confirmada pelo Diretor: **`#6` → `#7` Ciclo 5**, evitando retrabalho de chaves de localização nos 5 idiomas).
- **Concluído recente:** **Ciclo 4 (`#3` fechada)** na `main` (`ba8d9a4` → `9aae90a`) — `SaveSchemaMigrator` v3, `DungeonGenerator` determinístico + BFS, `EncounterDirector`, `LootTable`, `InventoryManager`, `ProceduralRoomBuilder`, `RoguelikeHUD`, suítes GUT e docs.
- **Aguardando aprovação:** Nada no momento (enviará proposta técnica REA de `#6` para validação do PO/Diretor).
- **Bloqueado por:** Nada.

### Bug Fix
- **Em andamento:** **Standby** (0 issues `bug` abertas).
- **Concluído recente:** Rodada de **10 fixes pós-Ciclo 4** (`e0c7c3f` → `1207f92`), todos com CI verde (`48145485164`): rebuild 3D no quick-load, rejeição de seed `<= 0`, retomada da masmorra ao reentrar, validação dupla de itens em diálogos, cleanup de `RoguelikeHUD`, guardas de navegação, validação de inimigos/receitas duplicadas e prefixo `[LOOT]` no baú 3D.
- **Aguardando aprovação:** Nada.
- **Bloqueado por:** Nada.

### Assets
- **Em andamento:** **Pronto para ação imediata em paralelo (`Issue #8`)** — atualizar `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e `MUSHI/00_MANIFEST/` (Google Drive) do padrão antigo `1024×1024 PBR` para o padrão oficial de `docs/design/ART_DIRECTION.md` (**pixel art retrô `nearest-neighbor` `128×128` tileable para cenários, `64×64` para props/ícones e sprites billboard 2D pixel art** para personagens/inimigos).
- **Concluído recente:** `1565830` (`docs(assets): atualizar manifest`).
- **Aguardando aprovação:** Nada (aguarda disparo do Diretor no chat Assets).
- **Bloqueado por:** Nada (CI verde em `cc797c6`).

### Criativo / Design *(chat satélite)*
- **Concluído recente:** **Ciclo Criativo 0** publicado em `origin/main` (`cc797c6`, 10 documentos oficiais em `docs/design/`). Próximo marco criativo: **Ciclo Criativo 1** (`docs/design/ROOMS/` do Ato 1 + diálogos do Hub + base de strings).

---

## Aprovações pendentes com o Diretor
Nada no momento. *(Aguardando retorno do chat Assets em `#8` e proposta técnica REA do chat Engenheiro em `#6`.)*

---

## Próximos passos sugeridos
1. **Disparar Issue `#8` no chat Assets** (em paralelo, sem colisão de arquivos) para atualizar `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e `MUSHI/00_MANIFEST/` no Google Drive para pixel art `nearest-neighbor` (`128×128`/`64×64` + billboards 2D).
2. **Disparar proposta técnica REA da Issue `#6` no chat Engenheiro** (ordem confirmada `#6` → `#7`).
3. **Revisar a proposta de `#6` no chat PO** antes de liberar a implementação; manter **Bug Fix** em standby até o fechamento de `#6`.

---

## Riscos e conflitos
- **Retrabalho de Localização (5 idiomas) vs. `#6`:** localizar UI e diálogos no Ciclo 5 (`#7`) antes de concluir `#6` (nomes das 12 skills contaminadas, barra Equipamentos + *Phármakon*, Carapaça/Exposição e Sanidade `50%/30%`) geraria retrabalho nas tabelas CSV/JSON. Priorizar `#6` antes de `#7` elimina esse risco.
- **Divisão limpa de arquivos (Engenheiro vs. Assets):** durante `#8`, o chat **Assets** edita apenas `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e o Google Drive (`MUSHI/00_MANIFEST/`). O chat **Engenheiro** NÃO deve editar `docs/ASSETS_NEEDED.md` nem `assets_manifest.json` enquanto `#8` estiver em andamento, evitando conflito de merge.
- **Retrocompatibilidade de saves ao renomear 12 skills (`#6`):** os IDs salvos em `SaveSlotData.skills` (`logic`, `empathy`, etc.) devem ser preservados ou mapeados via `SaveSchemaMigrator` para não quebrar saves v2/v3 existentes.
- **Serialização em `scenes/main.gd`:** manter **Bug Fix** em standby durante a próxima entrega do **Engenheiro**.
