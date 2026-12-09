# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-09 (pós-Ciclo 4, pós-Bug Fix `1207f92` e pós-Ciclo Criativo 0 `cc797c6`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Pronto para proposta técnica REA.** Ciclo 4 (`#3`) concluído, endurecido pelo Bug Fix (`e0c7c3f` → `1207f92`, CI verde) e os 10 documentos oficiais de design foram publicados em `docs/design/` (`cc797c6`).
- **Ordem confirmada pelo Diretor/PO:**
  1. **Tarefa atual — Issue [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) (revisada pelo Ciclo Criativo 0):** `[Combate & Skills] Equipamentos + Phármakon, Carapaça & Exposição, Stamina, Sanidade 50%/30% e 12 Skills Contaminadas`.
     - *Por que antes do Ciclo 5?* Estabiliza os nomes oficiais das 12 skills contaminadas, as ações de Equipamento/*Phármakon*, Carapaça & Exposição e limiares de Sanidade (`50%/30%`) antes de traduzirmos toda a UI e diálogos para 5 idiomas no Ciclo 5.
  2. **Próxima na fila — Issue [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — Ciclo 5:** `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.

## Contexto importante que você precisa saber
- **Documentos oficiais obrigatórios de leitura (`docs/design/` — commit `cc797c6`):**
  - `docs/design/GAMEPLAY.md` (§§2, 3.2, 4, 5 e 7) — fonte oficial para `#6`:
    - **Corte de deckbuilding genérico e fraqueza elemental genérica.**
    - **Barra de Equipamentos Analógicos + Compostos *Phármakon*** (sem pilha de compra/descarte): `Lanterna Analógica` (1 AP Foto-exposição), `Barra de Ferro` (2 AP + Stamina Contundente), `Revólver .38` (2 AP Balístico Mira FPS), `Kit de Extração` (2 AP + Stamina em alvo Atordoado), `Recarregar / Firmar Fôlego` (1 AP) e *Phármakon* do inventário (`Soro Corrosivo`, `Isca de Ressonância`, `Tônico de Lúcido Despertar`).
    - **Carapaça & Exposição (5 tipos):** Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição.
    - **Stamina em combate 1ª pessoa (sem grid):** reposicionamento/recuo, golpes contundentes e extração.
    - **Sanidade unificada:** `≥ 50%` Lúcido · `30%–49%` Contaminado (*Actéon*) · `< 30%` Colapso (`-1 AP` por turno).
    - **12 Skills Contaminadas:** Intelecto (`Rastro de Micélio`, `Taxonomia da Praga`, `Memória de Cinza`), Psique (`Faro de Matilha`, `Zumbido de Colmeia`, `Voz de Distintivo`), Físico (`Fôlego de Subsolo`, `Couraça e Osso`, `Sede Química`), Motor (`Reflexo de Lanterna`, `Mão Cirúrgica`, `Passo de Sombra`). Preservar retrocompatibilidade com saves v1/v2/v3!
  - `docs/design/LEVEL_DESIGN.md` (§§2–5) e `docs/design/ART_DIRECTION.md` (§3) — fonte oficial para `#7` (Ciclo 5):
    - **Relógio por Ações/Transições:** 4 blocos (`Manhã`/`Tarde` = `DIA`, `Anoitecer`/`Madrugada` = `NOITE`), avança `+1 bloco` em transição entre distritos e ações maiores + descanso voluntário no Bar Local / *Pinecrest Motel*.
    - **Estado `NORMAL`/`CORROMPIDA` independente por distrito** (6 distritos; Distrito 6 nasce `CORROMPIDA`), aplicando paletas hex e *distance fog* de `ART_DIRECTION.md` §3 (~18m / ~10m / ~6m).
    - **Integração com `systems/roguelike/`:** zonas mutáveis de distritos em `CORROMPIDA` alimentadas pelo gerador procedural do Ciclo 4.
- **10 novos fixes do Bug Fix pós-Ciclo 4 (`e0c7c3f` → `1207f92`) — faça `git pull origin main` antes de planejar:**
  - Rebuild 3D de sala procedural no quick-load (`e0c7c3f`), rejeição de seeds `<= 0` (`7fffd54`), retomada da masmorra ao reentrar (`2a24ad3`), validação dupla `required_item_id`/`consume_item_id` (`92ac993`), cleanup de `RoguelikeHUD` (`dbfc8d7`, `d2c45ab`), guardas de navegação e combate (`ec77b43`, `30f60a6`), rejeição de receitas duplicadas (`b1d44b7`) e prefixo `[LOOT]` (`1207f92`).

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de enviar a **proposta de plano técnico** e receber aprovação do Diretor/PO.
- **Evitar colisão com chat Assets (`#8`):** enquanto o chat Assets executa `#8`, **NÃO editar `docs/ASSETS_NEEDED.md` nem `assets_manifest.json`** (documente apenas `docs/ARCHITECTURE.md` e `docs/ROADMAP.md` ao final).
- **CI e Regressão:** suíte GUT headless completa verde (0 falhas, 0 órfãos), preservando `test_room`, `secondary_room`, retrocompatibilidade de saves e os 10 fixes até `1207f92`.

## Referência às issues atribuídas
- **Prioridade Alta (ordem recomendada):**
  1. [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) — `[Combate & Skills] Equipamentos + Phármakon, Carapaça & Exposição, Stamina, Sanidade 50%/30% e 12 Skills Contaminadas`.
  2. [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não editar `project.godot`, `assets_manifest.json`, `assets/placeholders/*`, `docs/ASSETS_NEEDED.md` (em uso pelo chat Assets em `#8`) nem `docs/PO_*` / `docs/handoffs/*`.
- Não introduzir grid tático no combate (o combate é 100% 1ª pessoa contínuo sem grid) nem timer em tempo real no relógio do Ciclo 5.
