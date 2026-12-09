# DIALOGUE_BAR_LOCAL.md — *The Rusty Lantern* (Hub de Interrogatórios) — MUSHI

> **Documento-alvo:** `docs/design/DIALOGUES/bar_local.md`
> **Distrito:** 1 — Rua Principal (*Hub* / *Engawa*)
> **Versão:** 1.0 Oficial (nomes atualizados, fala do Capitão Miller alinhada a `CHARACTERS.md`, limiares unificados `50% / 30%`, papéis diferenciados de Nora Bell e Henry Oakes, e ganchos para o tecido urbano)

---

## 1. Diretrizes da Cena (*Ma*, Áudio & 1ª Pessoa)

* **Enquadramento:** Vista em **1ª pessoa** no balcão de madeira diante dos sprites billboard de **Martha Kowalski**, **Clara Kowalski**, **Xerife Arthur Graves** e **Henry Oakes**, com retrato ilustrado em pixel art no painel de diálogo noir.
* **Ambiente & Som:** Lâmpadas incandescentes âmbar, fumaça densa de tabaco, rádio AM 91.4 chiando ao fundo e telefone de disco no canto do balcão. Na entrada do Xerife, a trilha *dark academia* cai para uma única nota grave de violoncelo (*yohaku* sonoro).
* **Camadas de leitura:**
  1. **[SUPERFICIAL]:** Resposta social/defensiva.
  2. **[PRESSÃO / PROVA]:** Exige apresentar item físico do inventário ou conexão validada no quadro de dedução.
  3. **[SKILL / SANIDADE]:** Intervenções das **12 skills mentais**. `Sanidade ≥ 50%` = lúcida; `Sanidade < 50%` = **Contaminação de Actéon** (tipografia tremida + vinheta sutil); `Sanidade < 30%` = **Colapso**.

---

## 2. Interação 1 — Chegada Noturna (Ato 1 / Pré-Cooperativa)

**Participantes:** John Mercer, Martha Kowalski, Clara Kowalski, Xerife Arthur Graves.
**Estado:** Noite / Normal.

### 2.1 Entrada no Bar e Primeiro Contato
*O sino metálico da porta toca seco. Martha limpa um copo com pano encardido. Clara organiza garrafas no canto, observando John pelo reflexo do vidro.*

* **JOHN:** Boa noite. Estou procurando uma mulher chamada Emily Vance. Cabelos ruivos, trabalha na estação da Hesperia Agroquímica. Ela me escreveu há alguns dias.
* **CLARA** *(deixa uma garrafa bater forte na prateleira)*: Ninguém da Hesperia desce até a rua desde que os caminhões começaram a subir a serra à noite...
* **MARTHA** *(corta a filha com olhar rígido)*: Vá para os fundos, Clara. *(para John, voz seca)* Não conhecemos nenhuma Emily, forasteiro. Se precisa dormir, o *Pinecrest Motel* na entrada ainda tem quarto. Aqui dentro você bebe ou vai embora.

#### Ramificação A — Abordagem Inicial

| Opção | Condição / Skill | Reação | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Autoridade Policial:** *"Já lidei com muita gente tentando esconder o óbvio. Onde ela está?"* | `Voz de Distintivo` | **MARTHA:** *"Aqui quem manda é a tranca da porta e o xerife Graves, não o seu sobretudo."* Recusa vender café ou passar informações. | **Hostilidade do Bar (+1)**. |
| **[2] Tom Conciliador:** *"Não quero problema com a cidade. Só preciso saber se ela está segura."* | `Zumbido de Colmeia` | **MARTHA** *(hesita meio segundo, olhando para a porta)*: *"Ninguém fica seguro fazendo perguntas em Ashpine, moço. Beba e pegue a estrada antes da neblina fechar."* | Mantém **Hostilidade neutra**; libera o telefone de disco e o quarto dos fundos depois. |
| **[3] Mostrar `Carta Amassada de Emily`** | Item no inventário | **JOHN** *(pousa o envelope no balcão)*: *"Ela pediu minha ajuda."* **MARTHA** *(recua a mão como se o papel queimasse)*: *"Guarde isso antes que alguém veja a letra."* | Reduz desconfiança de **Clara**, que decide arriscar a pista. |
| **[4] Pedir Uísque (*Anti-Phármakon / Letes*)** | `+15 Estabilidade` | John vira o copo; o calor firma as mãos, mas uma linha no bloco de notas borra. | **`+15 Estabilidade Temporária` / Apaga 1 conexão recente** no quadro; Martha relaxa brevemente. |

* **[FARO DE MATILHA CONTAMINADO — Se `Sanidade < 50%`]:** *«Ela não está protegendo a menina. Está olhando para o seu bolso porque sabe que você trouxe a culpa da capital. Force o balcão.»* *(Aviso visual: hipótese contaminada sem prova).*

### 2.2 A Chave & Chegada do Xerife Arthur Graves
*Enquanto Martha se vira para ajustar o rádio AM, Clara passa atrás de John rumo aos fundos e deixa cair um molho de chaves com etiqueta de papel cartão: `COOPERATIVA - ARQUIVO`.*

* **CLARA** *(sussurro rápido)*: Veja os arquivos antigos perto da delegacia. Antes que ele volte.

*A porta abre com estrondo do sino. O **XERIFE ARTHUR GRAVES** entra sacudindo a chuva do chapéu. Silêncio absoluto.*

* **XERIFE GRAVES** *(encarando o sobretudo marrom)*: Placa de fora do condado. E postura de quem ainda acha que carrega distintivo. Eu sei quem você é, John Mercer. O Capitão Miller trocou ofícios comigo sobre o seu afastamento.
* **JOHN:** Então sabe que eu não desisto fácil. Emily me escreveu pedindo ajuda e sumiu. O que está acontecendo em Ashpine?
* **XERIFE GRAVES:** Esta é uma cidade arruinada pela falência agrícola e por aquela estação da Hesperia lá em cima. O último problema de que precisamos é um ex-policial instável caçando fantasmas — vá dormir no motel da estrada e amanhã de manhã volte para a capital.
* **MARTHA** *(apressada)*: Ele estava só de passagem, Arthur.
* **JOHN** *(recolhe discretamente as chaves do chão)*: Todo mundo aqui mente mal demais. Nos vemos por aí, xerife.

---

## 3. Interação 2 — Retorno Pós-Cooperativa (Com `Fichas dos Desaparecidos`)

**Gatilho:** John retorna ao Bar após resolver o puzzle da Cooperativa.

### 3.1 Interrogatório de Martha Kowalski
*O bar está vazio. Clara esfrega os ouvidos perto do rádio desligado.*

* **JOHN:** Eu estive no galpão da cooperativa, Martha. Não é só a Emily. Há dezenas de nomes — agricultores, clientes da mercearia do Sam, gente que passou pelo posto da enfermeira Ruth e simplesmente sumiu.
* **MARTHA** *(para o pano; a voz falha)*: Abaixe a voz. Pelo amor de Deus, abaixe a voz.

#### Ramificação B — Pressão sobre Martha

| Opção | Condição / Prova | Revelação | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Mostrar Sobrenome Familiar** | `Zumbido de Colmeia` + leu todas as `Fichas` | **JOHN:** *"Tem um Kowalski na terceira pasta. Eu sinto muito."* **MARTHA** *(desaba na banqueta)*: *"Meu irmão subiu para checar os poços do vale há três semanas... Os caminhões da Hesperia despejavam tambores perto da nascente toda quinta à noite. O Arthur assinava a passagem na estrada."* | **Sucesso:** Libera pista `Despejo nos Poços do Vale` (Distrito 3) e mantém Bar + **Bancada 1** + **Quarto de Descanso** abertos. |
| **[2] Ameaçar Usando Clara** | `Voz de Distintivo` (sem prova contra ela) | **MARTHA** *(tranca a caixa registradora)*: *"Saia do meu bar, Mercer. Agora."* | **Falha Crítica:** Bar fecha à noite (perda do descanso local e da Bancada 1 — jogador fica dependente do *Pinecrest Motel* de Helen); Clara foge para a encosta no Ato 2. |
| **[3] Perguntar pelos Caminhões** | `Código de Lote Hesperia` | **MARTHA:** *"Começou quando a cooperativa quebrou. Fale com o Roy no posto da estrada — é ele quem lava aquela lama verde dos pneus."* | Pista parcial; aponta para Roy Dawson (Posto da Estrada) e o Vale Agrícola. |

### 3.2 Conversa Privada com Clara — Fundos do Bar
**Condição:** Bar continua aberto.

* **CLARA** *(escondendo os antebraços sob a manga longa)*: Você foi até lá, não foi? À noite o zumbido parece vir debaixo do assoalho, chamando pelo nome da gente.
* **[REFLEXO DE LANTERNA + TAXONOMIA DA PRAGA — `Sanidade ≥ 50%`]:** *Pupilas dilatadas sob a lâmpada âmbar; poeira pálida presa na barra do avental (Estágio 1→2).*
* **[TAXONOMIA DA PRAGA CONTAMINADA — `Sanidade < 50%`]:** *«Ela já é parte do enxame. Não é mais a menina do balcão — é uma isca.»* *(Alarme falso paranoico).*

| Opção | Condição | Resposta | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Examinar Sintomas & Alertar** | `Sanidade ≥ 50%` (ou após validação sem viés) | **CLARA** *(recua o braço)*: *"Fui até a cerca perto da casa da Emily com dois amigos mês passado. Só eu voltei. Quando escurece, eu quero subir a trilha."* | Abre objetivo: **Sintetizar `Antídoto Estabilizador`** antes do fim do Ato 2 para salvá-la. |
| **[2] Perguntar pela Rádio AM** | `Zumbido de Colmeia` / ouviu estática | **CLARA:** *"É a Nora Bell, lá da Torre Sul. Ela descobriu que a estática no rádio sobe horas antes da névoa verde engolir um bairro. O xerife mandou ela calar a boca."* | Abre gancho para **Nora Bell** (radar de corrupção do Ciclo 5 + entrevista de Emily). |
| **[3] Ignorar Sintomas** | Nenhuma | **CLARA:** *"Só... não beba água da torneira. E use filtro se subir a encosta."* | Sem diagnóstico; sem `Antídoto` a tempo, Clara some na mata no Ato 2. |

---

## 4. Interação 3 — Confronto com o Xerife Arthur Graves

**Gatilho:** Ato 2, após explorar o Vale ou a Central Telefônica.

* **XERIFE GRAVES** *(tosse seca abafada no lenço)*: Você ainda está rondando por aqui, Mercer. As linhas externas caíram e alguém revirou a cooperativa.

| Opção | Condição / Prova | Desfecho | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Acusar Sem Provas** | Sem `Rolos de Fita da Central` nem `Fichas` | **GRAVES** *(mão no coldre)*: *"Você não tem distintivo nem prova. Se pisar na delegacia, eu te tranco."* | Fecha a delegacia; Graves entra em negação terminal e morre cercado pelo enxame na mata. |
| **[2] Apresentar `Fichas` + `Rolos de Fita da Central`** | Ambos conectados no quadro | **JOHN** *(pousa a fita no balcão)*: *"Sua assinatura nos caminhões noturnos. E sua ordem cortando a central da Evelyn quando ela ligou os nomes."* **GRAVES** *(empalidece; o lenço cai manchado)*: *"Eles juraram que era fertilizante experimental para reerguer o vale... Prometeram verba para o condado. Quando vi o primeiro morador mudando na encosta, já não tinha saída."* | **Quebra a negação:** entrega a chave da Sala de Evidências e protege a Rua Principal em vez de morrer na mata. |
| **[3] Citar os Hóspedes do Motel** | Leu `Livro de Hóspedes` (Helen) + falou com Walter Finch | **GRAVES** *(tenso)*: *"Dois engravatados da capital vieram bisbilhotar o solo e sumiram. O velho Walter abriu a boca demais."* | Alerta crítico: risco de Graves silenciar Walter Finch se John não agir. |

---

## 5. Interação 4 — Henry Oakes, o Apicultor (*Xénia* & Mentor Simbiótico)

**Gatilho:** Disponível durante o **Dia (Estado Normal)** no Ato 1/Ato 2.
*Henry senta-se no canto mais distante com luvas grossas de couro cobrindo antebraços rígidos. Deixa dois potes de mel escuro para Martha.*

* **HENRY:** Não encare muito minhas mãos, Mercer. Quem trabalha na terra por aqui aprende a escutar a mudança em vez de lutar contra ela de olhos fechados.
* **MARTHA:** O Henry ainda traz comida limpa do vale, John. Deixe o velho tomar o café dele.

| Opção | Condição | Resposta | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Respeitar a Hospitalidade (*Xénia*) e Perguntar das Colmeias** | Tom respeitoso (`Zumbido de Colmeia`) | **HENRY:** *"Quando os poços ficaram verdes, achei que ia perder tudo. Então parei de queimar os esporos e observei. As abelhas não morreram — se adaptaram. O que mata nesta cidade não é só o fungo, é o pânico de quem tenta destruí-lo sem entender."* | Libera `Apiários do Vale` sem hostilidade inicial e abre o eixo filosófico do **Final C (Simbiose *Ma*)**. |
| **[2] Mostrar `Esporo Pálido` ou `Resina`** | Item coletado | **HENRY** *(abaixa a voz)*: *"Se precisar da resina pura para fazer filtro ou remédio, nunca mate o hospedeiro a tiros — a membrana estoura. Quebre a postura, contenha o enxame e só então use a seringa."* | Ensina formalmente o loop de **Extração Ativa em Combate** (`Barra de Ferro` → Atordoar → `Kit de Extração`). |
| **[3] Acusá-lo de Contaminar o Vale** | Sem empatia | **HENRY** *(levanta-se rígido)*: *"Você fala igual aos homens da Hesperia. Procure seu caminho sozinho na neblina."* | Henry fecha a cabana no Vale Agrícola. |

---

## 6. Interação 5 — Dispositivos Analógicos do Bar

### 6.1 Telefone de Disco — Capitão Frank Miller (*Tirésias*)
**Disponibilidade:** Ato 1 e início do Ato 2 (antes do corte total das linhas).

* **CAP. MILLER (no fio, com chiado):** *"John? Essa linha está quase morta. O que você encontrou aí em Ashpine?"*

| Escolha | Resposta (Alinhada a `CHARACTERS.md`) | Consequência no Ato 3 |
| :--- | :--- | :--- |
| **[A] Contar a Verdade (Esporos + Hesperia + Emily)** | **CAP. MILLER** *(silêncio pesado)*: *"Então os boatos no conselho estadual eram reais... Escute bem, John: a Hesperia já tinha pressionado a capital para enterrar qualquer inquérito. Quando a carta da Emily passou pela triagem e chegou às suas mãos, eles deixaram você subir a serra porque queriam um ex-detetive desacreditado para levar a culpa se algo vazasse. Saia antes que fechem a estrada."* | Desbloqueia a peça `Omissão da Capital` no quadro de dedução (eixo Édipo) e prepara protocolo sanitário correto no Ato 3. |
| **[B] Minimizar ("Só um desaparecimento local")** | **CAP. MILLER:** *"Não minta para quem te tirou da sarjeta, garoto. Se você não me der fatos claros, não consigo segurar uma quarentena armada às cegas."* | Quarentena estadual fecha a serra às cegas, bloqueando evacuação segura no Ato 3. |

### 6.2 Rádio AM 91.4 — Boletim ao Vivo de Nora Bell (*Cassandra*)
**Disponibilidade:** À noite (ou sempre que um distrito estiver a 1 ciclo de virar *Corrompida*).
* **NORA BELL (entre estática crescente):** *"...aqui é Nora na 91.4. O ruído na faixa baixa saltou três pontos ao norte do vale — vocês conhecem esse zumbido. Quem ainda estiver perto dos poços, feche as janelas antes da madrugada; a névoa vai virar antes do amanhecer. Não é falha de safra, é..."* *(guincho metálico corta o sinal).*
* **CLARA** *(olhando para o dial iluminado)*: Toda vez que o zumbido entra no rádio dela, um pedaço da cidade amanhece tomado.

---

## 7. Interação 6 — Estado de Colapso no Bar (`Sanidade < 30%`)

**Gatilho:** John entra no *The Rusty Lantern* com **Sanidade < 30%**.

* **Efeito Visual/Sonoro:** A lâmpada âmbar pulsa no ritmo do coração; estática de fita e zumbido de asas ecoam dentro do próprio sobretudo.
* **[RASTRO DE MICÉLIO CONTAMINADO]:** *«A etiqueta nas chaves da menina tem a mesma caligrafia dos relatórios de Emily. Elas estão te conduzindo para uma emboscada.»*
* **[VOZ DE DISTINTIVO CONTAMINADA]:** *«O xerife sabe do seu afastamento porque o caso da capital nunca acabou. Você veio terminar o que começou.»*
* **[SEDE QUÍMICA CONTAMINADA]:** *«Uma dose no balcão e sua mão para de tremer no gatilho do .38. Ninguém pensa direito com essa dor.»*
* **Escolhas no Balcão:**
  * *Beber Uísque (`Anti-Phármakon / Letes`):* `+15 Estabilidade Temporária`, mas **apaga 1 a 2 conexões recentes** do quadro de dedução.
  * *Usar `Tônico de Lúcido Despertar`:* `+35 Sanidade` e silencia a paranoia sem apagar memórias (`-1 AP` no 1º turno se houver combate imediato).
  * *Descansar no Quarto dos Fundos (ou no `Pinecrest Motel`):* Avança `Noite → Dia` e estabiliza Sanidade base (avançando 1 ciclo na pressão da cidade).
