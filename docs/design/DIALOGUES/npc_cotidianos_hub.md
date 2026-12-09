# DIALOGUES: NPCs Cotidianos do Hub (Tecido Urbano) — MUSHI

> **Arquivo:** `docs/design/DIALOGUES/npc_cotidianos_hub.md`
> **Distrito:** 1 — Rua Principal (`ashpine_main_street`)
> **Função:** Falas curtas, secas e reativas aos **4 estados do mundo do Ciclo 5** (`day_normal`, `night_normal`, `day_corrupted`, `night_corrupted`) para os 4 NPCs cotidianos de `CHARACTERS.md` §5.
> **Regra Anti-Slop:** Econômicos (1–3 falas por estado, baixo custo de localização nos 5 idiomas), nunca soam como "lojistas de RPG", cada um ancora uma função sistêmica e uma pista real da cidade.

---

## 1. Helen Park — Recepcionista do *Pinecrest Motel*

* **ID do NPC:** `npc_helen_park` | **Local:** Recepção do *Pinecrest Motel* (`[D1]`)
* **Serviço:** **Descanso Voluntário (Quarto 4)** — funciona mesmo se Martha fechar o Bar.
* **Pista Exclusiva:** `clue_motel_guestbook` (*Livro de Hóspedes* com os nomes dos 2 auditores da capital desaparecidos — conecta a Walter Finch no Cemitério).

### Falas por Estado do Mundo

| Estado (`state_filter`) | Chave JSON (`dlg_*`) | Fala & Comportamento | Ação / Gancho |
| :--- | :--- | :--- | :--- |
| **`day_normal`** | `dlg_helen_day_normal` | **HELEN:** *"Quarto 4 é o único sem goteira no teto. Deixe a chave no balcão se for subir a serra — os últimos dois homens da capital que dormiram aí não voltaram nem para pagar a diária."* | Libera **Descanso (`Dia → Noite`)** + inspeção do `Livro de Hóspedes`. |
| **`night_normal`** | `dlg_helen_night_normal` | **HELEN** *(olhando pela fresta da persiana)*: *"O xerife passou duas vezes hoje checando placas. Feche bem a trava quando entrar, senhor Mercer. O nevoeiro entra por baixo da porta."* | Libera **Descanso (`Noite → Dia`)**. |
| **`day_corrupted`** | `dlg_helen_day_corrupted` | *(Balcão vazio; tábuas pregadas na janela da recepção. Chave do Quarto 4 pendurada num prego com bilhete tremido.)*<br>**BILHETE:** *"Fui para a casa da minha irmã antes da ponte fechar. Deixei o 4 destrancado. Não beba água da pia. — H."* | **Descanso continua disponível** (garante que o jogador nunca fique travado sem ponto de descanso). |
| **`night_corrupted`** | `dlg_helen_night_corrupted` | *(Recepção às escuras; cheiro úmido de musgo no carpete; o letreiro do motel pisca em curto lá fora.)*<br>**[NARRAÇÃO]:** *O livro de hóspedes ficou aberto na chuva que entra pela fresta. A chave do Quarto 4 ainda espera no gancho.* | Descanso de emergência (`Noite → Dia`); alerta de risco no distrito. |

* **Intervenção de Skill (`ash_memory`):**
  * *Lúcida (`≥ 50%` — `dlg_helen_skill_lucid`):* «A assinatura dos dois auditores tem a mesma caligrafia firme de relatório técnico. Eles deixaram as malas no quarto — não foram embora por vontade própria.»
  * *Contaminada (`< 50%` — `dlg_helen_skill_acteon`):* «Ela sabe exatamente para onde eles foram. Esse quarto vazio é a sua própria cela.»

---

## 2. Sam Delgado — Dono da *Delgado's General Store* (Mercearia)

* **ID do NPC:** `npc_sam_delgado` | **Local:** Mercearia na Rua Principal (`[D3]`)
* **Serviço:** Fornece insumos cotidianos de síntese (**`Pano & Carvão`**, **`Pilhas D`**, **`Frascos de Vidro`**, **`Café & Ervas`**, **`Ácido de Bateria`**).
* **Pista Exclusiva:** `clue_delgado_stop_orders` (lista de fazendas do Vale que pararam de comprar mantimentos em ordem cronológica — confirma a rota da contaminação dos poços).

### Falas por Estado do Mundo

| Estado (`state_filter`) | Chave JSON (`dlg_*`) | Fala & Comportamento | Ação / Gancho |
| :--- | :--- | :--- | :--- |
| **`day_normal`** | `dlg_sam_day_normal` | **SAM** *(limpando pó de uma prateleira meio vazia)*: *"Carvão de filtro, pilha D e café forte ainda tenho no estoque velho. Comida fresca acabou semana passada — nenhuma família do vale desceu para comprar desde que a água dos poços ficou turva."* | Libera acesso aos **insumos de síntese** + pista `clue_delgado_stop_orders`. |
| **`night_normal`** | `dlg_sam_night_normal` | *(Porta trancada com placa "FECHADO" virada; silhueta de Sam apagando a luz do fundo.)*<br>**[NARRAÇÃO]:** *O toque de recolher do xerife fechou o comércio até o amanhecer.* | Incentiva planejamento do ciclo **Dia vs. Noite** (comprar insumos de dia!). |
| **`day_corrupted`** | `dlg_sam_day_corrupted` | **SAM** *(Estágio 1→2; tosse seca, mangas compridas, olheiras fundas)*: *"Leve o que sobrou na caixa de baixo, detetive. Não adianta guardar estoque se ninguém mais sente fome de comida de verdade..."* | Último lote limitado de insumos (`Pano & Carvão`, `Pilhas D`). |
| **`night_corrupted`** | `dlg_sam_night_corrupted` | *(Vitrine quebrada; manchas tarashikomi no balcão. Sam, já em Estágio 2 avançado, organiza repetitivamente três latas vazias na mesma prateleira sem olhar para John.)*<br>**SAM** *(voz raspada, com leve estalo seco)*: *"Quinta-feira... caminhão da serra... prateleira limpa..."* | **Impacto narrativo puro (*Mirmidões*):** nenhum estoque restante; mostra a perda da cidade na prática. |

* **Intervenção de Skill (`plague_taxonomy`):**
  * *Lúcida (`≥ 50%` — `dlg_sam_skill_lucid`):* «Quitinização incipiente nos punhos sob o avental. Ele repete o gesto do balcão para se segurar à própria memória.»
  * *Contaminada (`< 50%` — `dlg_sam_skill_acteon`):* «Ele já está no Estágio 4. Atire antes que ele pule o balcão.» *(Falso alarme — Sam é inofensivo).*

---

## 3. Ruth Carter — Enfermeira do Posto Médico da Serra

* **ID do NPC:** `npc_ruth_carter` | **Local:** Posto Médico (`[D4]`)
* **Serviço:** Recuperação básica de **HP**, entrega de **`Água Filtrada & Bandagens`** (solvente do `Antídoto Estabilizador`) e leitura clínica inicial.
* **Pista Exclusiva:** `clue_clinic_records` (*Prontuários* de moradores com tosse seca e placas nos antebraços "transferidos" para a Hesperia).

### Falas por Estado do Mundo

| Estado (`state_filter`) | Chave JSON (`dlg_*`) | Fala & Comportamento | Ação / Gancho |
| :--- | :--- | :--- | :--- |
| **`day_normal`** | `dlg_ruth_day_normal` | **RUTH** *(ajustando gaze com mãos cansadas)*: *"Se estiver ferido, sente na maca. E se veio perguntar pelos pacientes com aquela tosse seca e pele endurecida nos braços... a Hesperia recolheu os prontuários semana passada dizendo que era alergia a defensivo. Guardei cópia da triagem na gaveta."* | Restaura HP + entrega `Água Filtrada & Bandagens` + pista `clue_clinic_records`. |
| **`night_normal`** | `dlg_ruth_night_normal` | **RUTH** *(atendendo pela fresta da porta com lanterna)*: *"Só emergência depois das oito, detetive. Deixei bandagens e água filtrada na caixa da entrada — não fique parado perto dos bueiros à noite."* | Entrega rápida de `Bandagens` / cura parcial sem abrir consultório. |
| **`day_corrupted`** | `dlg_ruth_day_corrupted` | **RUTH** *(pálida, pano úmido sobre o nariz e boca)*: *"Não é alergia nenhuma, Mercer. Os esporos estão se alojando no tecido subcutâneo. Se você conseguir estabilizar alguma fórmula lá no bar, eu preciso de uma dose antes de perder a sensibilidade nos dedos."* | Abre opção moral de entregar um `Antídoto Estabilizador` também para Ruth (disputando a `Flora Noturna` finita!). |
| **`night_corrupted`** | `dlg_ruth_night_corrupted` | *(Se recebeu Antídoto):* **RUTH:** *"A febre cedeu. Fique atrás da mesa se o zumbido chegar na rua — ainda tenho gaze limpa."*<br>*(Se NÃO recebeu):* *(Posto vazio, maca tombada, prontuários espalhados sob poeira verde.)* | Consequência direta da economia de *Phármakon*. |

---

## 4. Roy Dawson — Mecânico do Posto da Estrada

* **ID do NPC:** `npc_roy_dawson` | **Local:** Posto da Estrada (extremo Oeste de `ashpine_main_street`)
* **Serviço:** Justifica o **isolamento físico** (sedã de John sem correia/estrada fechada), fornece **`Ácido de Bateria`** no Ato 1 e orienta sobre os caminhões da Hesperia.
* **Pista Exclusiva:** `clue_roy_green_mud` (lama verde de cheiro adocicado nos pneus dos caminhões que saem do Vale toda quinta-feira).

### Falas por Estado do Mundo

| Estado (`state_filter`) | Chave JSON (`dlg_*`) | Fala & Comportamento | Ação / Gancho |
| :--- | :--- | :--- | :--- |
| **`day_normal`** | `dlg_roy_day_normal` | **ROY** *(com o capô do sedã de John aberto)*: *"Seu radiador ferveu na subida da serra e a estrada lá em cima está interditada por queda de barreira, segundo o xerife. Mas os caminhões da Hesperia passam toda quinta à noite e voltam com uma lama verde grudada nos eixos que corrói borracha. Se precisar de ácido de bateria velho, tem ali perto do tambor."* | Entrega `Ácido de Bateria` + pista `clue_roy_green_mud`. |
| **`night_normal`** | `dlg_roy_night_normal` | **ROY** *(fechando a garagem com cadeado)*: *"Eu não fico nessa estrada depois que a névoa fecha, chefe. Se quiser pegar alguma coisa no porta-luvas do seu carro, faça rápido."* | Permite checar o sedã (`Revólver .38` pós-Cooperativa). |
| **`day_corrupted`** | `dlg_roy_day_corrupted` | **ROY** *(jogando ferramentas na caçamba do guincho)*: *"O mato engoliu o acostamento em dois dias. Vou tentar furar a barreira pela estrada velha antes que escureça — pegue o resto das baterias se quiser."* | Última coleta de `Ácido de Bateria`; anuncia saída iminente. |
| **`night_corrupted`** | `dlg_roy_night_corrupted` | *(Posto abandonado. O guincho está atravessado a dez metros com os faróis acesos na neblina verde e o motor ainda morrendo em marcha lenta. Nenhum sinal de Roy.)* | Pista visual de perigo extremo na saída da cidade. |
