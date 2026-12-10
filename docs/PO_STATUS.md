# Status do Projeto — Atualizado em 2026-12-10

## Visão geral
- **Fase atual:** **Demo MVP Jogável ("Uma Noite em Ashpine") — Transição para Frente A (`Issue #9` — Engenheiro)** (Frente C Visuais `26/26` + `5/5` legados **100% integrados** em `1572ed7`; Lote Áudio CC0 adiado para etapa posterior por decisão do Diretor)
- **% concluído Demo MVP:** Frente C Visuais (`#11` Parte 1 + Visuais): **100%** (31/46 integrados; 15 `.ogg` adiados) | Frente A (`#9` — Salas Reais + Portas + Game Feel): **0% (pronto para proposta REA)** | Frente B (`#10` — UI/UX + Caderno + Viewmodels): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `1572ed7`, run `48616672747` — 31s; 25 scripts, 107/107 testes, 1372 asserts, 0 falhas)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit dos docs de PO atualizados registrando os 26 visuais integrados e liberando o disparo da Frente A `#9` no Engenheiro)

---

## Chats operacionais

### Engenheiro *(PRONTO PARA DISPARO — FRENTE A `Issue #9`)*
- **Em andamento:** Pronto para iniciar a **Proposta Técnica REA da Frente A (`Issue #9`)** já consumindo os **26 PNGs pixel art finais em `res://assets/final/`** (texturas `128×128` com `TEXTURE_FILTER_NEAREST` + sprites billboard `256×256` em `character/` e `environment/`), com ganchos de áudio silenciosos para os 15 `.ogg` (`res://assets/final/audio/`) adiados para depois.
- **Fila sequencial:**
  1. **Frente A (`#9`):** `InteractiveDoor3D`, 4 salas-âncora 3D reais, bolsões `SpotLight3D`, Lanterna `[F]`, *headbob*, corte *yohaku*, puzzle `84-07-TK` e fluxo Ato 1 até Barreira de Miasma.
  2. *(Hardening Bug Fix pós-Frente A)*
  3. **Frente B (`#10`):** Redesign UI/UX anos 1980, remoção de `Label3D`/barra debug, retículo dinâmico `ui_reticle_sheet.png` (`80×16`), Caderno Unificado (`ui_notebook_paper.png`), retratos `por_*.png` (`128×128`), viewmodels `vm_*.png` (`256×256`), overlay `84-07-TK` e shader Bayer 4×4.

### Assets
- **Concluído recente:**
  - `ffd9ec8` — Frente C Parte 1: criação de `weapons/` no Drive, expansão do manifesto v2.0.0 (46 entradas) e sincronização de `MUSHI/00_MANIFEST/`.
  - `1572ed7` — Frente C Parte 2 (Visuais): **26/26 PNGs finais da Demo MVP** integrados em `assets/final/{environment,character,ui,weapons}/` + **5/5 placeholders legados** atualizados em `assets/placeholders/` (CI verde: 107/107 testes).
- **Em andamento:** **Standby** (Issue `#11` permanece aberta apenas para o Lote Áudio CC0 — 15 `.ogg` — que o Diretor deixou para depois das Frentes A e B).

### Bug Fix
- **Em andamento:** **Standby** (0 bugs abertos; próxima janela após a Frente A `#9`).

### Criativo / Design
- **Em andamento:** **Standby** (Etapa Criativa 01 concluída em `fcc1d4f`; Ciclo Criativo 2 após a Demo MVP).

---

## Aprovações pendentes com o Diretor
1. **Commit da atualização dos docs de PO pós-integração visual (`docs(po): record 26 Demo MVP visuals integrated and prepare Frente A (#9)`)** — chat **PO** — *risco se não aprovar:* o chat Engenheiro não verá em `docs/handoffs/engenheiro.md` a confirmação de que todos os 26 PNGs finais já estão em `res://assets/final/` e que o áudio ficará em modo silencioso seguro até o fim.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 4 docs de PO atualizados na `main`.
2. **Diretor colar a mensagem da Frente A (`#9`) no chat Engenheiro** para receber a proposta técnica REA (já usando os 26 PNGs reais em `res://assets/final/`).
3. **Diretor trazer a proposta da Frente A (`#9`) aqui no PO** para revisão antes de aprovar a codificação.
4. **Sequência restante (1 chat por vez):** Frente A (`#9`) → Bug Fix → Frente B (`#10`) → Bug Fix → Lote Áudio CC0 no chat Assets (fechando `#11`).

---

## Riscos e conflitos
- **Zero concorrência ativa:** Assets volta para standby; somente o **Engenheiro** atuará na Frente A (`#9`).
- **Filtro `Nearest-Neighbor` obrigatório nas 26 artes finais:** garantir na proposta da Frente A (`#9`) que todos os `StandardMaterial3D` das 4 salas e todos os `Sprite3D` billboard configurem explicitamente `texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST` (sem blur/mipmaps borrados, conforme `ART_DIRECTION.md` §2).
- **Áudio CC0 adiado (15 `.ogg` ausentes em disco):** garantir que o sistema de passos/portas/lanterna/ambiências use `ResourceLoader.exists("res://assets/final/audio/...")` com degradação silenciosa (0 erros/warnings no GUT headless e no playtest local) até o Diretor subir os `.ogg` no Drive.
- **Compatibilidade dos 107 testes GUT existentes:** preservar `test_room` e `secondary_room` no `SceneRouter` e propor explicitamente a estratégia da cena inicial da Demo (`ashpine_main_street`) + migração da tecla `Tab`.
