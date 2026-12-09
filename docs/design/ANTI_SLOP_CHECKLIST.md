# ANTI_SLOP_CHECKLIST.md — Auditoria Criativa & Regras de Ouro — MUSHI

> **Documento-alvo:** `docs/design/ANTI_SLOP_CHECKLIST.md`
> **Função:** Guardião vivo contra "AI slop", feature solta, colcha de retalhos e deriva de escopo. Rodar este checklist antes de aprovar qualquer novo documento, personagem, sala ou handoff ao PO.

---

## 1. Os 12 Princípios Inegociáveis

1. **Fantasia central é lei:** Toda feature, arte, fala e sala reforça *"um ex-detetive preso em uma cidade analógica dos anos 1980 infectada por um fungo fóssil que transforma a cidade em floresta e as pessoas em insetos"*.
2. **Referência com intenção:** Nenhuma referência entra sem responder *o que pegamos emprestado, por quê e como só funciona em MUSHI*.
3. **Profundidade > quantidade:** Preferir poucos sistemas profundamente costurados a dezenas de mecânicas soltas. Para adicionar algo, apontar o que sai.
4. **Coesão arte + narrativa + mecânica:** Paleta, som, tema e regra mecânica falam a mesma língua (*Ma*, *Phármakon*, *Letes*).
5. **Constraint-driven:** Projeto conduzido por 1 Diretor + chats de IA em Godot, 1ª pessoa + cenários low-poly pixel art + sprites billboard.
6. **Justificativa em uma frase:** Toda ideia precisa responder *"isso existe porque ___"*. Resposta vaga = corte.
7. **Iteração, não acumulação:** Fonte única de verdade. Atualizar o doc existente; zero tabelas duplicadas entre arquivos.
8. **Kill your darlings:** Ideia querida que não serve ao jogo morre.
9. **Discordar com argumento:** Sem bajulação; toda fragilidade é apontada antes de virar código ou asset.
10. **Silêncio é ouro:** Documento curto e denso vale mais que parede de texto genérica.
11. **Teste do fungo e da cidade:** Se removermos o fungo, os insetos e a investigação e a ideia continuar funcionando igual, ela é decorativa — reformular ou cortar.
12. **Voz intencional:** Variações de tom (noir seco, melancolia *dark academia*, horror psicológico, respiro cotidiano) são planejadas e documentadas.

---

## 2. Checklist Operacional (Rodar em Toda Proposta)

- [ ] **Conexão sistêmica:** A proposta conversa com pelo menos dois pilares existentes (ex.: investigação + sanidade; extração + combate)?
- [ ] **Teste do fungo e da cidade (Princípio 11):** A mecânica, fala ou sala deixaria de fazer sentido sem a praga fúngico-entomológica?
- [ ] **Justificativa de referência:** Toda referência citada em `REFERENCES.md` explica *o que* e *por quê*?
- [ ] **Arco com consequência:** Todo personagem principal muda o estado do mundo, do hub, de uma pista ou de um final?
- [ ] **Sala com propósito:** Toda sala em `ROOMS/` cumpre a regra do *Ma* (*engawa*, *sandô* ou *yohaku*), possui narrativa ambiental e evita existir só para "ter mais conteúdo"?
- [ ] **Voz específica:** Os diálogos soam como cidade montanhesa isolada dos anos 1980 sob praga (nunca RPG genérico ou "mitologia de toga")?
- [ ] **Escopo viável:** Respeita 1ª pessoa + sprites billboard + cenários low-poly pixel art e divisão por Fases/Atos?
- [ ] **Sem promessa vazia:** Nenhum sistema foi criado apenas "para fazer sentido no futuro"?
- [ ] **Sem duplicação:** O conteúdo vive em um único documento-mestre sem tabelas copiadas em outro arquivo?
- [ ] **Limiares unificados:** Usa exclusivamente `Sanidade < 50%` (Contaminado / *Actéon*) e `Sanidade < 30%` (Colapso)?

---

## 3. Log de Auditorias Criativas

### Auditoria v1 — 2026-12-09 (Fundação de `docs/design/`)
Decisões de corte, costura e alinhamento fechadas com o Diretor antes de consolidar os 8 rascunhos preliminares:

| Alerta Encontrado | Decisão Aplicada | Status |
| :--- | :--- | :--- |
| Pesca e culinária soltas no `GDD.md` | Convertidas em **Coleta/Extração de espécimes** + **Síntese de Reagentes/Antídotos (*Phármakon*)** | Resolvido |
| 12 skills copiadas de *Disco Elysium* | Reescritas para o universo fúngico-entomológico com estado lúcido (`≥ 50%`) e contaminado (`< 50%`) | Resolvido |
| Choque visual/câmera (3ª pessoa 3D vs. FPS + billboard já implementado) | Mantido **FPS 1ª pessoa + cenários low-poly pixel art (`64×64`/`128×128`) + sprites billboard** | Resolvido |
| Excesso de subsistemas no combate (deck + elemental + grid) | Cortados deck genérico, elemental genérico e grid de células; substituídos por **Equipamentos + *Phármakon*** e **Carapaça/Exposição** em combate livre 1ª pessoa com **Stamina** integrada | Resolvido |
| Ciclo 4 (gerador procedural) ausente do Level Design | Integrado nas **zonas mutáveis do Labirinto de Dédalo** (distritos em estado *Corrompida* e subsolo), mantendo salas-âncora autorais | Resolvido |
| Sci-fi pulp ("meteoro interdimensional" / "Empresa de DNA") | Trocado por **esporo fóssil pré-histórico do Carbonífero** + **Hesperia Agroquímica**; solidão/colmeia elevada a motor real de Emily | Resolvido |
| Sobreposição Locutora/Arquivista e Apicultor/Zelador + falta de NPCs cotidianos | Papéis diferenciados (Locutora = frequência AM ao vivo do enxame; Apicultor = mentor simbiótico); adicionados **4 NPCs cotidianos** (Motel, Mercearia, Posto Médico, Posto da Estrada); 12 recorrentes escalonados em 3 Fases | Resolvido |
| Nomes literais (`Sila`, `Céfalo`) + furo na ligação do Ex-Chefe + duplicação entre docs | Todos os personagens batizados com nomes anos 80; fala do Ex-Chefe alinhada; docs deduplicados e limiares travados em `50% / 30%` | Resolvido |
