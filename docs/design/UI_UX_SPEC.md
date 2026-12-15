# UI_UX_SPEC.md (v2 — Canon Final: Tempo Real *Sulfur*, PTSD `15→0` & Caderno Unificado) — MUSHI

> **Documento-alvo:** `docs/design/UI_UX_SPEC.md`
> **Versão:** 2.0 Oficial (alinhada a `CANON_MASTER.md` — remove AP/turnos do `CombatHUD`, adiciona HUD de combate tempo real *Sulfur* com recarga manual e arremesso rápido de *Phármakon*, indicador de **Contagem `15→0`**, Tempo Híbrido, overlays dos 2 minigames comunitários e cadeado numérico **`74-09-13`**).

---

## 1. Regras de Ouro da UI (Anti-Slop)

1. **Zero `Label3D` flutuando no mundo 3D:** Toda leitura contextual acontece no **retículo central dinâmico**.
2. **Zero barra permanente de atalhos de debug:** Remover a faixa fixa de teclas da tela; controles ficam no menu `ESC` e em dicas rápidas de 1ª vez (fade de 4s).
3. **Um único menu unificado (`DetectiveNotebookUI`):** `[Tab]` (ou `[J]`/`[I]`/`[M]`/`[K]` direto na aba) abre o **Caderno do Detetive** em papel pautado amarelado (`#E6DEC8`).
4. **Paleta & Tipografia Analógicas Anos 1980:** Papel `#E6DEC8` / `#CBBFA4`, tinta `#1F1D1A`, carimbo/barbante `#8C2D2D`, *gore* `#6B1D24`, *tarashikomi* `#2B4F38`, âmbar `#E09F3E`, fundo noir `#14171A` (90% opaco).

---

## 2. Tela de Exploração & Combate Tempo Real (`GameHUD` Unificado — Sem AP!)

> **Grande ganho do Canon v4:** Como o combate agora é **100% em tempo real estilo *Sulfur***, não existe troca brusca de layout entre "HUD de exploração" e "HUD de turnos com AP". A tela permanece contínua e limpa, ativando apenas o contador de munição e o indicador do alvo sob mira quando em perigo.

```text
+------------------------------------------------------------------------------+
|  [DIA 1 · 17:45 · NORMAL]  Motel da Beira de Estrada                         |  <-- Relógio Híbrido
|                                                                              |      (pausa em diálogos)
|                                                                              |
|                                     ( )                                      |  <-- Retículo dinâmico
|                        [E] Examinar Porta-luvas                              |      (ou Mira FPS .38)
|                                                                              |
| +-------------------------+                                    [ VIEWMODEL ] |  <-- Mão 2D 1º plano
| | HP  [████████░░] 80     |   [1].38 [2]Lanterna [3]Barra      [ (.38 /    ] |      (troca fluida)
| | STM [██████████] 100    |   [4]Kit [Q]Phármakon [C]15→0      [  Lanterna)] |
| | SAN [██████░░░░] 62 · L |   Tambor: ● ● ○ ○ ○ ○  [R]         [           ] |
| +-------------------------+                                                  |
+------------------------------------------------------------------------------+
```

### Elementos da Tela Contínua
* **Canto Superior Esquerdo (Relógio Híbrido & Local):** Exibe `DIA 1 · 17:45` (correndo suavemente durante exploração; ícone de pausa discreto em diálogos/caderno) + nome do local e selo de estado (`NORMAL` / `WARNING` âmbar / `CORROMPIDA` verde-musgo).
* **Canto Inferior Esquerdo (Ficha Policial Analógica — Sem barra de AP):**
  * **HP**, **Stamina** (esquiva/corrida/corpo a corpo) e **Sanidade** (`LÚCIDO` `≥ 50%`, `ACTÉON` `< 50%` com mancha *tarashikomi*, `COLAPSO` `< 30%` com vinheta cardíaca).
  * **Indicador de Hiperoxigenação / Filtro (quando em áreas afetadas):** ícone pequeno de máscara/durabilidade do `Filtro Respiratório`.
* **Base Central (Barra Rápida *Sulfur* — Compacta e Analógica):**
  * Troca instantânea sem pausar: **`[1]` `.38` / Espingarda** · **`[2]` Lanterna (`[F]`)** · **`[3]` Barra de Ferro** · **`[4]` Kit Extração** · **`[Q]` Arremessar/Usar *Phármakon* equipado** (`Soro Corrosivo` / `Isca` / `Tônico`) · **`[C]` Segurar p/ Contagem PTSD `15→0`**.
  * **Tambor Físico do `.38`:** 6 círculos (cheios `●` / vazios `○`) + reserva de cartuchos + prompt `[R] Recarregar` quando vazio (recarga manual com barra circular curta em tempo real).
* **Centro — Retículo Dinâmico (`16×16` px `Nearest-Neighbor`):**
  * Ponto neutro → muda para **Porta**, **Cadeado**, **Olho/Pista**, **Fala**, **Mão/Coleta** ou **Mira FPS** (que oscila em `Sanidade < 50%` e pisca âmbar ao alinhar em **Olhos Compostos** ou **Glândula**).
  * *Feedback de Extração em Tempo Real:* Ao aproximar de um inimigo atordoado com o `Kit`, exibe arco circular de `[Segurar E] Extrair Icor` em tempo real.
* **Overlay de Contagem PTSD (`15→0`):** Ao segurar `[C]` (ou escolher `[PTSD: 15→0]` em diálogo), números datilografados grandes e translúcidos descem discretamente no centro-superior (`15... 14... 13...`), o áudio recua em *yohaku* e a vinheta/tremor de mira cedem sem apagar pistas.

---

## 3. O "Caderno do Detetive" Unificado (`DetectiveNotebookUI`)

Abre com `[Tab]` (ou `[J]`/`[I]`/`[M]`/`[K]` direto na aba), **pausando o relógio híbrido**:
1. **Aba 1 — Quadro de Dedução (`[J]`):** Pistas físicas/químicas à esquerda + mesa de combinação com alfinetes e barbante vermelho à direita. Conexões apagadas por uísque (*Letes*) aparecem como **mancha borrada de tinta/álcool**.
2. **Aba 2 — Pasta & Inventário (`[I]`):** Grade `4×4` de ícones `64×64` (**Equipamentos** | **Provas** | **Espécimes/Insumos** | ***Phármakon***), mostrando custo colateral em vermelho e atalho para equipar no slot `[Q]`. Na **Bancada 1 do Motel**, abre direto a lista de receitas de síntese.
3. **Aba 3 — Mapa de Ashpine & Comunidade (`[M]`):** Mapa em papel dobrado dos 20 locais (destacando os 5 abertos na Demo e zonas bloqueadas), status `NORMAL/WARNING/CORROMPIDA`, **termômetro de Confiança Comunitária** (Motel/Bar, Delegacia, etc.) e **seletor de Idioma** (`pt-BR`, `en`, `fr`, `jp`, `es`).
4. **Aba 4 — As 12 Vozes (`[K]`):** 4 colunas com os 12 nomes canônicos, níveis e selo `LÚCIDA` vs. **`CONTAMINADA — ACTÉON`** (`< 50%`).

---

## 4. Diálogo Noir em 1ª Pessoa (Com Passivas + Testes Ativos)

* Câmera em 1ª pessoa olhando para o sprite billboard do NPC (leve zoom `75° → 62°`, relógio pausado).
* **Terço Inferior:** Retrato `128×128` em moldura polaroid à esquerda + nome em âmbar `#E09F3E` + falas curtas + até 4 opções numeradas indicando claramente **`[TESTE ATIVO — Voz de Distintivo]`**, **Item** ou **`[PTSD: 15→0]` vs. `[UÍSQUE]`**.
* **Coluna Lateral de Vozes (*Disco Elysium*):** Checagens passivas entram em cartão estreito colorido por pilar; abaixo de `50%` Sanidade ganham borda *tarashikomi* e aviso **`[ACTÉON]`**.

---

## 5. Overlays Diegéticos Táteis da Demo (Puzzle & 2 Minigames Comunitários)

1. **Cadeado da Cooperativa (`74-09-13`):** Overlay metálico com **3 discos numéricos clicáveis (`[74]` · `[09]` · `[13]`)**, bilhete rasgado ao lado (*"Ano do acidente da mineradora / Lote noturno Hesperia / Trabalhadores sem baixa"*) e som metálico por giro.
2. **Minigame Comunitário 1 (Filtro de Carvão do Motel):** Overlay simples de bancada com 3 camadas arrastáveis/clicáveis em ordem (`Tela Metálica` → `Carvão de Mina` → `Pano Grosso`) + 2 travas de abraçadeira antes que a barra de poeira verde encha.
3. **Minigame Comunitário 2 (Triagem de Galões do Bar):** Sequência rápida de 4–5 galões sobre a mesa dos fundos; o jogador aponta a lanterna (mouse/touch) através do plástico para detectar sedimento verde e clicar em **`[Aprovar Limpo]`** ou **`[Descartar Contaminado]`**.
