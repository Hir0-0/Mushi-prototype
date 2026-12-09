# GDD — MUSHI (working title)

> **Alinhamento Criativo:** Este GDD resume os pilares oficiais do projeto e aponta para a documentação criativa detalhada em [`docs/design/`](design/CREATIVE_CYCLES.md) (`NARRATIVE_BIBLE.md`, `CHARACTERS.md`, `GAMEPLAY.md`, `ITEMS_AND_SYNTHESIS.md`, `LEVEL_DESIGN.md`, `ART_DIRECTION.md`).

## 1. Fantasia central
Um ex-detetive de 35 anos (**John Mercer**), corroído pela culpa e pelo alcoolismo, fica preso em uma cidade montanhesa isolada e analógica no final dos anos 1980 (**Ashpine**). Um **esporo fúngico fóssil do Carbonífero**, despertado pela **Hesperia Agroquímica**, transforma a infraestrutura urbana em floresta úmida e os habitantes em insetos humanoides. Ele investiga cenas, interroga sobreviventes, testa pistas no quadro de dedução, extrai espécimes, sintetiza compostos *phármakon* e sobrevive a perigos enquanto os distritos da cidade se corrompem.

## 2. Loop principal
Explorar (1ª pessoa / Metroidvania) → investigar/interrogar/deduzir → coletar/extrair espécimes (campo ou contenção em combate) → enfrentar infectados (1vN por AP + Stamina + Mira FPS) → voltar ao Hub (Bar Local / *Pinecrest Motel* / Mercearia / Posto Médico) → descansar (avança Dia↔Noite) + sintetizar *phármakon* em bancada → evoluir skills / abrir gating → repetir enquanto distritos se corrompem.

## 3. Loop secundário
Gerenciar inventário persistente, resolver puzzles analógicos/narrativos/mecânicos (obrigatórios e opcionais), interagir com a teia de NPCs recorrentes e moradores cotidianos do Hub, e executar os dois sistemas temáticos oficiais (substituindo pesca e culinária genéricas):
- **Coleta e Extração de Campo / Combate** (`GAMEPLAY.md` §3): colheita ambiental (sensível a Dia/Noite e estado do distrito) e extração ativa de espécimes em hospedeiros atordoados com `Kit de Extração`.
- **Síntese de *Phármakon*** (`GAMEPLAY.md` §4 & `ITEMS_AND_SYNTHESIS.md`): preparo de reagentes, filtros, tônicos e antídotos na Bancada do Bar e na Bancada da Hesperia, sempre com escassez competitiva e custo colateral obrigatório (lei do *phármakon* / *Ma*).

## 4. Estrutura de progressão
Campanha contínua (estilo *Silent Hill*), **sem runs**. Progressão narrativa em 3 atos com save persistente (`SaveManager` com migração versionada). Roguelike entra apenas como **arquitetura híbrida** (`LEVEL_DESIGN.md` §4):
- **Salas-Âncora Autorais** para hubs, espaços dramáticos e puzzles narrativos.
- **Zonas Mutáveis Procedurais** (`systems/roguelike/`) em distritos no estado **Corrompida** (geração determinística por seed de corredores metroidvania do *Labirinto de Dédalo*).
- Encontros periódicos determinísticos e loot procedural dentro das zonas mutáveis.
- Evolução permanente de skills, equipamentos analógicos e provas físicas persistentes.

## 5. Pilares de gameplay

### 5.1 Investigação (Disco Elysium-like)
- Coleta de pistas: objetos investigáveis em 1ª pessoa, interrogatórios com provas físicas, interjeições passivas das 12 skills e dedução manual.
- **12 skills mentais contaminadas** em 4 pilares × 3 skills (`GAMEPLAY.md` §5):
  - **Intelecto (*O Cálculo na Ruína*):** Rastro de Micélio, Taxonomia da Praga, Memória de Cinza
  - **Psique (*O Espelho da Culpa*):** Faro de Matilha, Zumbido de Colmeia, Voz de Distintivo
  - **Físico (*A Carne no Limiar*):** Fôlego de Subsolo, Couraça e Osso, Sede Química
  - **Motor (*O Gesto e a Retícula*):** Reflexo de Lanterna, Mão Cirúrgica, Passo de Sombra
- Skills afetam **diálogo + combate/extração + investigação/puzzle**, e passam a **mentir/superdiagnosticar** abaixo de `50%` de Sanidade (*Actéon*).
- Sistema de **dedução manual** (quadro analógico de papel, alfinetes e barbante, sem auto-solve): o jogador cruza provas físicas e hipóteses manualmente; beber álcool (*Anti-Phármakon* / *Rio Letes*) alivia o tremor da mira mas apaga 1–2 conexões recentes.
- Escolhas com ramificação real (Camadas 1 e 2 de pressão com provas físicas) + consequências reais na teia de NPCs e na estabilidade do `Soro Reverso`.

### 5.2 Combate (1vN, Sem Grid, 1ª Pessoa)
- **1vN em espaço 3D contínuo em 1ª pessoa (sem grid)**, apenas o protagonista é controlável.
- **Ação por ação** com **AP** (pool base 4 AP/turno) + **Stamina** integrada ao reposicionamento em 1ª pessoa, golpes contundentes, evasão em terreno *Sandô* e contenção/extração.
- **Mira em primeira pessoa (FPS)** sem *vertex jitter* para disparos precisos (`Revólver .38`) em pontos fracos e glândulas expostas.
- **Barra de Equipamentos + Compostos *Phármakon*** (substitui deckbuilding genérico): `Lanterna Analógica`, `Barra de Ferro`, `Revólver .38`, `Kit de Extração`, `Recarregar / Firmar Fôlego` e compostos preparados no inventário (`Soro Corrosivo de Quitina`, `Isca de Ressonância`, `Tônico de Lúcido Despertar`).
- **Sistema de Carapaça & Exposição** (substitui fraqueza elemental genérica — `GAMEPLAY.md` §7.3): **Balístico**, **Contundente**, **Corrosivo**, **Ressonância** e **Foto-exposição**.
- **Extração Ativa em Combate:** atordoar/conter hospedeiros sem destruí-los permite extrair espécimes de pureza alta em curto alcance (`2 AP + Stamina`).
- Início de combate: encontros fixos, zonas de perigo/patrulhas procedurais e investigação barulhenta (ex.: vibração de cabos *Aracne* ou tiros noturnos).

### 5.3 Sanidade (Limiares Unificados — `GAMEPLAY.md` §2)
- **`≥ 50%` (Lúcido):** 12 skills confiáveis, mira FPS estável, extração em taxa normal.
- **`30% – 49%` (Contaminado / *Actéon*):** skills passam a mentir/superdiagnosticar (tipografia tremida), falsos destaques cromáticos, tremor fino na mira FPS, risco elevado de quebra de agulha na extração e zumbido de asas no áudio.
- **`< 30%` (Colapso):** penalidade de **`-1 AP`** por turno em combate, alucinações visuais/auditivas severas, eventos críticos no Hub e alto risco de conclusões falsas.

### 5.4 Exploração, Estados do Mundo e Puzzles
- Exploração 100% em 1ª pessoa com interação contextual e mapa metroidvania dos **6 distritos** de Ashpine (`LEVEL_DESIGN.md` §§5–6).
- **Relógio por Ações/Transições (Dia ↔ Noite):** 4 blocos táticos (`Manhã`/`Tarde` = **DIA**; `Anoitecer`/`Madrugada` = **NOITE**), avançando em transições entre distritos e ações maiores, mais **descanso voluntário** no Bar Local ou no *Pinecrest Motel* (sem timer estressante em tempo real).
- **Estado `NORMAL` vs. `CORROMPIDA` independente por distrito:** matriz cruzada 2×2 (neblina, paletas hex, NPCs, coleta noturna e ativação das zonas procedurais).
- Inventário persistente com equipamentos, insumos cotidianos, espécimes, compostos *phármakon* e provas físicas analógicas.
- Puzzles analógicos (registros da cooperativa, áudio em fita), narrativos e mecânicos.

### 5.5 Narrativa
- Estrutura em **3 Atos** com ramificações e **3 Finais** (Final A *Despertar do Letes*, Final B *Lobo na Gruta*, Final C *Semente de Prosérpina* — `NARRATIVE_BIBLE.md` §§5–6).
- Teia de **12 personagens recorrentes** + **4 NPCs cotidianos do Hub** com arcos próprios (`CHARACTERS.md`).
- Protagonista fixo: **John Mercer** (ex-detetive afastado da capital).

## 6. Progressão do personagem
Evolução permanente das 12 skills, equipamentos analógicos desbloqueados na exploração, receitas de síntese *phármakon*, provas físicas e atalhos/gating metroidvania (ex.: `Filtro Respiratório "Ramo de Ouro"`, `Cartão Perfurado da Hesperia`).

## 7. Plataformas
PC (Windows/Linux/macOS) e mobile (Android/iOS). Input: mouse/teclado + touch (sem gamepad no MVP). UI responsiva analógica anos 1980 com abstração de input unificada (`UnifiedInput`).

## 8. Localização
`pt-BR`, `en`, `fr`, `jp`, `es`. Híbrido: CSV do Godot (`TranslationServer`) para UI + JSON por idioma para diálogos/pistas.

## 9. Escopo e Ordem de Ciclos
**MVP (Ciclo 1 — Concluído):** movimento FPS em um cômodo, HUD básico (HP/Stamina/Sanidade/AP), cena de teste rodando, save multi-slot stub, input unificado, GUT configurado, CI mínimo (GitHub Actions headless).
**Evolução incremental (ver [`docs/ROADMAP.md`](ROADMAP.md)):** (1) movimento + HUD + cena teste → (2) combate stub → (3) investigação/pistas/12 skills → (4) procedural + inventário → (4.5 / `#6`) realinhamento de combate (Equipamentos + *Phármakon* + Carapaça/Exposição + 12 skills contaminadas + Sanidade `50%/30%`) → (5) estados do mundo (Relógio + Distritos `NORMAL`/`CORROMPIDA`) + localização híbrida → (6) polimento, mobile UX, baixa sanidade e integração de assets finais.

## 10. Direção de Arte, Assets e Placeholders (`ART_DIRECTION.md`)
Estética oficial travada: **FPS 1ª pessoa + cenários 3D low-poly retrô com texturas pixel art `nearest-neighbor` (`128×128` tileable para cenários, `64×64` para props/ícones) + dithering Bayer 4×4 + sprites billboard 2D pixel art (`256×256` ou dedicados)** para personagens e inimigos. Documento [`docs/ASSETS_NEEDED.md`](ASSETS_NEEDED.md) e [`assets_manifest.json`](../assets_manifest.json) mantidos sincronizados com o Google Drive pelo chat **Implementador de Assets**.

## 11. Fluxo de trabalho (chats coordenados pelo PO)
1. **PO:** coordena prioridades, issues, backlog, docs-mestre e handoffs.
2. **Design / Criativo:** mantém a bíblia e especificações em `docs/design/`.
3. **Engenheiro:** implementa mecânicas no repositório seguindo REA e GUT headless.
4. **Implementador de Assets:** mantém o manifesto e substitui placeholders por assets finais via Google Drive.
5. **Bug Fix:** investiga, corrige bugs e executa rodadas de hardening com testes de regressão.