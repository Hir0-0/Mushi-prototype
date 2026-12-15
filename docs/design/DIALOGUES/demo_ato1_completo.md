# DIALOGUES: Roteiro Completo da Vertical Slice (Ato 1) — MUSHI

> **Documento-alvo:** `docs/design/DIALOGUES/demo_ato1_completo.md`
> **Escopo:** Vertical Slice Jogável do Ato 1 (25–40 min) — 5 Áreas: **Carro do Detetive**, **Motel da Beira de Estrada (*Hub*)**, **Bar Local**, **Delegacia** e **Galpão da Cooperativa (`74-09-13`) / Entrada das Minas Abandonadas**.
> **Base Canônica:** `CANON_MASTER.md`, `ENREDO_3_ATOS_COMPLETO.md`, `GAMEPLAY.md` (v4 — *Sulfur*), `CHARACTERS.md` (v4 — nomes preservados da `main`) e `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`.

---

## 0. Convenções para Engine / L10N

* **`[PASSIVA — Skill (id)]`:** Intervenção automática se o nível atingir o limiar.
* **`[TESTE ATIVO — Skill (id)]`:** Opção clicável com rolagem/custo explícito.
* **`[CONTAMINADA — Sanidade < 50%]`:** Substitui ou acompanha a voz lúcida com paranoia (*Actéon*).
* **`[PTSD: 15→0]` vs. `[UÍSQUE / LETES]`:** Contar `15→0` consome segundos em *yohaku* sonoro e preserva o **Quadro de Dedução**; beber uísque dá **+15 Estabilidade Temporária**, mas apaga **1 a 2 conexões recentes**.
* **Tempo Híbrido:** Pausa durante leitura/diálogos; avança em tempo real na exploração e em blocos ao trocar de local, entrar em estabelecimentos ou concluir minigames (avançando de **Normal — Dia** no fim de tarde chuvoso para **Normal — Noite**).

---

## CENA 1 — Carro do Detetive (Estrada Única de Ashpine)
**Estado:** Fim de Tarde Chuvoso (**Normal — Dia**).
**Participantes:** John Mercer + 12 skills.
**Objetivo:** Apresentar `Carta Amassada de Emily`, `Revólver .38` (**2 balas no tambor**), chicletes e tutorial de **PTSD (`15→0` vs. Álcool)**.

### 1.1 Abertura no Sedã
*Chuva batendo no para-brisa. Limpador rangendo lento. Neblina branca engolindo a placa: **"BEM-VINDO A ASHPINE — POP. 412"**. Rádio do carro só em estática.*

* **JOHN** *(tirando um chiclete do bolso do sobretudo marrom e mascando com força)*: Cinco horas de serra para achar uma estrada sem saída e um rádio morto.
* **[PASSIVA — `Memória de Cinza` (`ash_memory`)]:** *O envelope no banco do passageiro está amassado nos cantos. A caligrafia de Emily treme na última linha — exatamente como a sua mão quando você deixou a capital.*
* **[PASSIVA — `Reflexo de Lanterna` (`lantern_reflex`)]:** *Há poeira esverdeada seca nos pneus dianteiros antes mesmo da placa da cidade. Isso não é lama comum de carvão.*

John pega a **`Carta Amassada de Emily`** no banco:
> *"John — não sei se você ainda lê o que eu mando. A Hesperia não está só analisando solo aqui em cima. Eu achei algo nas minas velhas que não devia ter acordado. Se eu parar de responder, não confie no xerife. Venha sozinho. — E."*

* **[TESTE ATIVO — `Rastro de Micélio` (`mycelium_trail`, Fácil)]:** *Examinar o papel da carta de perto.*
  * **Sucesso:** *«A tinta não borrou com chuva — borrou com suor frio. E o carimbo postal tem seis dias de atraso porque a estrada única esteve fechada ou controlada.»* (Adiciona pista **`clue_delayed_postmark` — `Carta com Atraso Postal`**).
  * **Falha:** *«É só papel barato de laboratório. Você já leu isso vinte vezes no caminho.»*

### 1.2 Crise de PTSD (As Botas Infantis na Lama)
*Ao abrir o porta-luvas para pegar o **`Revólver .38`** (apenas **2 balas no tambor**), a lanterna ilumina por um segundo um par de botas infantis pequenas largado no acostamento lamacento — lixo comum da estrada, mas o pulso de John dispara.*

* **[PASSIVA — `Faro de Matilha` (`pack_scent`)]:** *Pulso a 140. O cheiro de terra molhada e pinheiro é igual ao daquela cabana de caçador há dez anos.*
* **[CONTAMINADA — `Sanidade < 50%`]:** *«Você deixou aquela menina para trás e chegou tarde para Emily também. Sempre chega depois do sangue.»*

| Escolha do Jogador | Efeito Mecânico & Fala |
| :--- | :--- |
| **[1] `[PTSD: 15→0]` Fechar os olhos e contar regressivamente.** | **JOHN** *(voz baixa, mascando o chiclete)*: *«Quinze, quatorze, treze... não é a cabana. É Ashpine. Doze, onze...»* — Consome alguns segundos em *yohaku*; **mantém Sanidade estável (85%)** e preserva 100% da memória. |
| **[2] `[UÍSQUE / LETES]` Virar um gole do frasco de bolso.** | **JOHN** *(engole seco)*: *«Cala a boca, memória.»* — **+15 Estabilidade imediata**, mas **borra a pista `Carta com Atraso Postal`** até ser relida no Motel. |
| **[3] Ignorar o tremor e sair direto para a chuva.** | John sai tenso (**-8 Sanidade inicial**); tremor leve nas interações iniciais. |

*John tranca o sedã e caminha pela neblina até as luzes âmbar do **Pinecrest Motel**.*

---

## CENA 2 — Motel da Beira de Estrada (*Hub* Principal)
**Estado:** Fim de Tarde (**Normal — Dia**).
**Participantes:** John Mercer, **Martha Kowalski (*Ceres*)** *(na recepção antes do turno noturno no Bar)*.
**Objetivo:** Estabelecer o *Hub* (Quarto 4, Quadro de Dedução, Bancada 1, café com 2,5 colheres) e executar o **Minigame Comunitário 1**.

### 2.1 Check-in na Recepção
*Letreiro de neon com o "E" piscando sobre o estacionamento molhado. No balcão de fórmica, Martha anota placas no livro-caixa, fumando sem parar.*

* **MARTHA** *(sem erguer os olhos)*: Quarto 4. Vinte dólares a diária, adiantado. Água quente só até as nove.
* **JOHN** *(pousando a nota)*: John Mercer. Vim de fora pela estrada sul. O movimento anda fraco por aqui?
* **MARTHA** *(para o cigarro a meio caminho)*: Desde que a mineradora fechou e a Hesperia assumiu a serra, quem vem para Ashpine não fica muito tempo. Ou não volta para devolver a chave.
* **[PASSIVA — `Sede Química` (`chemical_thirst`)]:** *Ela fuma dois cigarros seguidos não só por vício — está tentando matar um cheiro doce e ácido que sobe dos ralos do pátio.*

| Opção | Mecânica | Resposta de Martha | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Perguntar sobre Emily diretamente.** | Diálogo comum | *«Não conheço ninguém do laboratório. Eles ficam trancados lá em cima na encosta e descem de caminhão fechado.»* | Resposta fechada; eleva cautela. |
| **[2] Perguntar sobre o cheiro nos ralos e o aquecedor falhando.** | Passiva: `Fôlego de Subsolo` (`subsoil_breath`) | *«O filtro de ar do aquecedor entupiu com essa poeira verde da montanha. Se entende de ferramenta, tem carvão e pano nos fundos. Eu pago com café fresco e sossego.»* | **Libera Minigame Comunitário 1 (Vedação do Filtro do Motel).** |
| **[3] Mostrar distintivo antigo / pressionar.** | Teste Ativo: `Voz de Distintivo` (`badge_voice`) | **Sucesso:** *«Guarde isso antes que o xerife Graves veja. Se quiser saber quem sumiu, apareça no Bar mais tarde — mas não diga que mandei.»*<br>**Falha:** *«Quarto 4, no fim do corredor. Não incomode os hóspedes que não existem.»* | Sucesso antecipa confiança; falha fecha diálogo extra no Motel. |

### 2.2 `[MINIGAME COMUNITÁRIO 1]` — Vedação do Filtro de Carvão (Fundos do Motel)
* **Mecânica tátil:** Alinhar 3 camadas analógicas (tela metálica, carvão moído de mina, pano grosso) e apertar abraçadeiras antes que o pó verde escape da carcaça.
* **Sucesso:**
  * **MARTHA** *(trazendo garrafa térmica e açucareiro)*: *«Fez melhor que o pessoal da prefeitura. Tem café aí. Só não me pergunte por que a água tem esse gosto metálico.»*
  * **JOHN** *(colocando exatamente **duas colheres e meia de açúcar**)*: *«Amargo do jeito que eu preciso.»*
  * **Recompensa:** `+1 Confiança Comunitária (Motel/Bar)`; descanso no Quarto 4 restaura sanidade sem custo extra; libera receita base do **`Filtro Respiratório ("Ramo de Ouro")`** na **Bancada 1**; avança o relógio para **Normal — Noite**.

### 2.3 Quarto 4 — Quadro de Dedução Manual
*Na parede descascada do Quarto 4, John fixa a `Carta Amassada` e o mapa dobrável de Ashpine com alfinetes e barbante.*
* **[PASSIVA — `Rastro de Micélio` (`mycelium_trail`)]:** *«Falta o elo entre os caminhões noturnos e as minas velhas. O Bar e a Delegacia têm os papéis que ligam esses pontos.»*

---

## CENA 3 — Bar Local (*The Rusty Lantern*)
**Estado:** Noite chuvosa (**Normal — Noite**).
**Participantes:** John, **Martha Kowalski**, **Clara Kowalski**, **Xerife Arthur Graves** e **Capitão Frank Miller** (telefone) / **Nora Bell** (rádio AM).

### 3.1 Entrada e Interrogatório Inicial
*John empurra a porta mascando chiclete. Sino seco. Lâmpadas âmbar cortam a fumaça. Clara organiza garrafas observando John pelo reflexo do vidro. Rádio AM 91.4 chia ao fundo.*

* **JOHN:** Boa noite. Estou procurando Emily Vance. Especialista em fungos, trabalhava na Hesperia Agroquímica. Ela me escreveu antes de sumir.
* **CLARA** *(deixa uma garrafa bater forte, nervosa)*: Ninguém do centro de pesquisa desce até aqui desde que os caminhões começaram a subir para as minas antigas...
* **MARTHA** *(corta a filha com olhar rígido)*: Para os fundos, Clara. *(para John, voz baixa)* Em Ashpine ninguém faz pergunta sobre a Hesperia, detetive. Beba seu copo ou volte para o motel.

| Opção | Mecânica | Reação Imediata | Consequência |
| :--- | :--- | :--- | :--- |
| **[1] Pressionar com Autoridade** | Teste Ativo: `Voz de Distintivo` (`badge_voice`) | **Sucesso:** *«Baixe a voz. O xerife Graves entra aqui a qualquer minuto.»*<br>**Falha:** *«Aqui quem manda é a porta trancada e o xerife, não um afastado da capital.»* | Falha eleva hostilidade e fecha Minigame 2 nesta visita. |
| **[2] Tom Conciliador & Empatia** | Passiva: `Zumbido de Colmeia` (`hive_hum`) | **MARTHA** *(vendo o rosto cansado de John)*: *«A cidade já sangrou demais com cem anos de mineradora e com o fechamento do drive-in. Não traga mais sangue para cá.»* | Mantém confiança; abre acesso ao telefone e ao **Minigame 2**. |
| **[3] Mostrar `Carta Amassada`** | Item no inventário | **MARTHA** *(recua a mão)*: *«Guarde isso antes que o segurança da Hesperia ou o xerife vejam a letra dela.»* | Quebra barreira de **Clara**; libera diálogo secreto nos fundos. |
| **[4] Pedir Uísque vs. `[PTSD: 15→0]`** | Manejo de Sanidade | Uísque dá **+15 Estabilidade**, mas apaga 1 conexão no quadro; `15→0` preserva lucidez. | Efeito *Letes* vs. memória intacta. |

* **[PASSIVA — `Faro de Matilha` (`pack_scent`, Sanidade ≥ 50%)]:** *«As pupilas da menina estão dilatadas sob a luz amarela. Ela evita olhar para o copo d'água na pia. Hidrofobia leve ou exposição inicial — Dia 1.»*
* **[CONTAMINADA — `Faro de Matilha` (`Sanidade < 50%`)]:** *«Ela está olhando para o seu bolso porque sabe do caso da capital. Estão te prendendo aqui dentro até o xerife chegar.»*

### 3.2 `[MINIGAME COMUNITÁRIO 2]` — Triagem de Galões nos Fundos (Com Clara)
*Se John ajudou no Motel ou manteve tom conciliador, Martha pede ajuda para separar galões limpos nos fundos.*
* **Mecânica tátil:** Iluminar cada galão com a lanterna e checar sedimento esverdeado/odor para descartar os contaminados antes de lacrar.
* **CLARA** *(falando baixo enquanto a mãe volta ao balcão)*: Você precisa ver o que tem no galpão da cooperativa antes que queimem tudo. Alguns amigos meus subiram até a cerca das minas semana passada... voltaram falando de zumbidos no sonho.
* **JOHN:** O que aconteceu com eles?
* **CLARA** *(deixando cair o **`Molho de Chaves (COOPERATIVA)`** perto da bota de John)*: O xerife disse que foram para a capital. Mas os sapatos de dois deles ainda estavam na varanda. Pegue isso e vá antes da ronda dele.
* **Recompensa:** `+1 Confiança Comunitária (Clara)`, **`Molho de Chaves (COOPERATIVA)`** e pista **`clue_dream_buzz` (`Jovens com Zumbidos nos Sonhos`)**.

### 3.3 Entrada do Xerife Arthur Graves (*Penteu*)
*Sino bate com força. **XERIFE GRAVES** entra sacudindo a chuva do chapéu. Música cai para uma única nota grave de violoncelo (*yohaku*).*

* **XERIFE GRAVES:** John Mercer. Dez anos afastado por quase espancar um inocente até a morte na capital — e resolveu aparecer em Ashpine?
* **JOHN** *(recolhendo as chaves do chão antes de levantar)*: Aquele homem não era inocente, xerife. Só faltava prova no papel. E pelo jeito aqui em cima também está faltando papelada.
* **XERIFE GRAVES:** Ashpine tem uma estrada só, detetive. A Hesperia trouxe dinheiro quando as minas fecharam e o drive-in morreu. Não preciso de um bêbado com síndrome de herói assustando a cidade. Fique no motel esta noite ou eu mesmo te escolto até a saída da serra.
* **MARTHA** *(rápida)*: Ele já estava saindo, Arthur. Só pediu um café.
* **[PASSIVA — `Voz de Distintivo` (`badge_voice`)]:** *«Tosse seca e ele evita tirar as luvas dentro do bar aquecido. E olhou duas vezes para o telefone de disco antes de falar com você.»*

### 3.4 Telefone de Disco & Rádio AM 91.4
* **CAP. FRANK MILLER (*Tirésias* — telefone):** *«John? Essa linha está horrível... O que você foi fazer nessa cidade de mina velha?»*
  * **Opção A (Contar verdade — Emily + Hesperia):** *«Escuta bem, garoto. O nome da Hesperia já apareceu em relatórios fechados aqui na capital e mandaram arquivar. Quando a carta dela passou pela triagem, deixaram você subir porque ninguém lá fora quer abrir esse túmulo. Se cavar fundo demais, não vão mandar reforço — vão fechar a estrada.»* (Desbloqueia **`clue_capital_omission`**).
  * **Opção B (Minimizar):** *«Não minta para quem te tirou da sarjeta, John. Se der merda aí em cima, eu não vou saber a tempo.»*
* **RÁDIO AM 91.4 (Nora Bell — *Cassandra*):** *«...para quem ainda escuta na praça: o ar perto da encosta e das minas está pesado demais — oxigênio alto demais. Não são falhas de safra... alguém desligou o...»* *(zumbido agudo corta a transmissão).*

### 3.5 Retorno Opcional ao Bar (Pós-Cooperativa, com `Fichas dos Desaparecidos`)
* **JOHN** *(mostrando as fichas em voz baixa)*: Tem um sobrenome igual ao seu na terceira pasta, Martha. Sinto muito.
* **MARTHA** *(desaba na banqueta)*: Meu irmão subiu para checar o canal perto do pátio industrial há duas semanas... O xerife assina os papéis dos caminhões da Hesperia toda quinta à noite. Se a Clara começar a falar dos sonhos com asas... não deixe ela subir até as minas.
* **Recompensa:** Pista **`clue_thursday_trucks`** e aliança reforçada contra o **Final 4**.

---

## CENA 4 — Delegacia de Ashpine (*Rotas Immersive Sim*)
**Estado:** Noite (**Normal — Noite**).
**Objetivo:** Obter **`Autorizações da Estrada Única`**, **`Ofício Disciplinar`** e **4 cartuchos extras de `.38`**.

### 4.1 Três Rotas de Acesso
1. **Rota A — Janela Lateral dos Fundos (`Passo de Sombra` / `shadow_step`):** Contorna o beco enevoado, força a trava sem ruído e entra direto na sala de evidências.
2. **Rota B — Recepção / Persuasão (`Voz de Distintivo` / `badge_voice`, Médio):**
   * **JOHN:** *«O xerife Graves mandou pegar os registros da estrada de quinta-feira para checar uma placa de fora.»*
   * **Sucesso:** Policial auxiliar entrega a chave da sala de evidências.
   * **Falha:** Auxiliar tranca a porta e aciona o rádio — forçando fuga rápida pelos fundos.
3. **Rota C — Força Bruta (com `Barra de Ferro`):** Arromba o armário metálico, elevando o alerta policial na rua.

### 4.2 Sala de Evidências
1. **Pasta 1 — `Autorizações da Estrada Única` (`clue_precinct_truck_permits`):** Assinadas pelo **Xerife Graves** e carimbadas pelo **Chefe de Segurança da Hesperia**, liberando carga biológica lacrada para as **Minas Abandonadas** entre 23h e 03h.
   * **[PASSIVA — `Rastro de Micélio` (`mycelium_trail`)]:** *«Eles estão usando os túneis antigos das minas como extensão do laboratório.»*
2. **Pasta 2 — `Ofício Disciplinar: John Mercer`:** Cópia do afastamento de 10 anos com bilhete grampeado do Chefe de Segurança: *"Se o ex-detetive aparecer procurando a Dra. Emily, contenham na estrada. Não deixem chegar ao laboratório."*
   * **[PASSIVA — `Memória de Cinza` (`ash_memory`)]:** *«Eles já sabiam que você vinha. E a carta dela tinha seis dias de atraso.»*
   * **Escolha de PTSD:** Ao ver a foto do caso antigo anexada, escolher **`[PTSD: 15→0]`** ou **`[UÍSQUE / LETES]`**.
3. **Gaveta de Apreensões:** **+4 cartuchos extras de `.38`** (somando 6 tiros no tambor para o combate das Minas).

---

## CENA 5 — Galpão da Cooperativa (`74-09-13`) & Entrada das Minas Abandonadas
**Estado:** Noite avançada — transição inicial para **Corrompida — Noite** na boca das minas.
**Participantes:** John Mercer e **Primeiro Infectado em Estágio 3 (Ex-Trabalhador das Minas)**.

### 5.1 Galpão da Cooperativa Agrícola (*O Arquivo de Dédalo*)
*Destrancado com `Molho de Chaves (COOPERATIVA)`. Interior silencioso (*yohaku*): tratores com musgo pálido nos motores, sacos rasgados e 3 mesas sob o cone da lanterna.*

* **[PASSIVA — `Taxonomia da Praga` (`plague_taxonomy`)]:** *«O mofo nesses motores não é bolor de umidade. São hifas rígidas crescendo em direção às caixas de metal.»*
* **Puzzle dos 3 Registros (Código Canônico: `74-09-13`):**
  1. *Recorte de Jornal Local:* Data do acidente misterioso que fechou a mineradora e menção ao objeto pré-Carbonífero nas escavações (**Ano: `74`**).
  2. *Guia de Entrega Química Hesperia:* Código do lote noturno enviado para as minas (**Lote: `09`**).
  3. *Livro de Ponto Agrícola:* Trabalhadores que não assinaram saída na última quinzena (**Total: `13`**).
* Ao alinhar **`74-09-13`**, o arquivo abre revelando as **`Fichas dos Desaparecidos`** (*"febre, olhos vermelhos, aversão à água e ruídos noturnos"* — **Ciclo Clínico de 3 Dias**).
* Na bancada lateral, John coleta a **`Barra de Ferro Enferrujada`** e o **`Kit de Extração de Esporos`**.

### 5.2 Conexão no Quadro de Dedução Manual
*Jogador conecta manualmente:* `Carta Amassada de Emily` + `Autorizações da Estrada Única` + `Fichas dos Desaparecidos`.
* **Conclusão Desbloqueada (`deduction_mines_origin`):** *"Os desaparecidos não foram para a capital. Os caminhões da Hesperia levaram moradores e cargas biológicas para as **Minas Abandonadas** — onde Emily despertou o fungo."*
* **JOHN** *(conferindo o tambor do `.38`)*: *«Chega de papel. Agora é lá embaixo.»*

### 5.3 Entrada das Minas Abandonadas (*O Limiar do Averno*)
*Trilha tomada por raízes e névoa esverdeada rente ao chão. Vagonetas enferrujadas bloqueiam metade dos trilhos.*
* **[PASSIVA — `Fôlego de Subsolo` (`subsoil_breath`)]:** *«O ar aqui dentro está quente e pesado — oxigênio demais. Cada respiração arde na garganta. Sem filtro, ninguém aguenta muito tempo nesse túnel.»*
* **[PASSIVA — `Zumbido de Colmeia` (`hive_hum`)]:** *«Tem algo respirando atrás da vagoneta tombada. Não é um respirar humano — parece madeira seca estalando junto com chiado de asa.»*

### 5.4 Encontro com o Primeiro Infectado em Estágio 3 (*Ruptura Física*)
*A lanterna revela um ex-trabalhador curvado sobre uma caixa de ferramentas tentando repetir o gesto de apertar uma chave inglesa — mas a pele de suas costas e ombros rasgou de dentro para fora em **hexoplacas quitinosas pálidas** sujas de sangue fresco (`#6B1D24`). As pupilas romperam-se em **olhos compostos** refletindo o facho.*

* **INFECTADO ESTÁGIO 3** *(voz rasgada, metade humana, metade estalo de mandíbula)*: *«...o ar... está limpo... lá embaixo... ela disse... não dói mais...»*
* **[PASSIVA — `Taxonomia da Praga` (`plague_taxonomy`)]:** *«Estágio 3 — ruptura física pré-casulo. Atirar direto nas hexoplacas do tórax desperdiça bala. Mire nos olhos compostos ou dissolva a carapaça primeiro!»*
* **[CONTAMINADA — `Mão Cirúrgica` (`surgical_hand`, Sanidade < 50%)]:** *«Atire agora! Esvazie o tambor antes que essa coisa te toque! Você não pode hesitar como naquela cabana!»*

### 5.5 `[COMBATE OBRIGATÓRIO EM TEMPO REAL — ESTILO SULFUR]`
* Sem turnos e sem AP: o infectado avança em investidas bruscas entre vagonetas e pilares. John usa esquiva lateral (*strafe* com Stamina), `Barra de Ferro` para quebrar investidas, `Soro Corrosivo` arremessável (se sintetizado no Motel) para derreter hexoplacas com *gore* localizado e `.38` com **recarga manual sob pressão** mirando nos olhos compostos ou juntas expostas.

### 5.6 Gancho Final da Demo (*Cliffhanger do Ato 1*)
*O infectado cai sobre os trilhos entre estalos úmidos e icor escuro. No fundo do túnel, raízes bioluminescentes formam um corredor descendo para as galerias profundas — onde um **casulo translúcido** pulsa suavemente na escuridão.*

* **[TESTE ATIVO — `Mão Cirúrgica` (`surgical_hand`, Opcional)]:** *Usar o `Kit de Extração` na glândula dorsal exposta.*
  * **Sucesso:** Extrai a primeira amostra viva de **`Icor Quitinoso`** (*"Isso não veio de nenhuma fábrica comum. Emily... o que você acordou aqui embaixo?"*).
  * **Falha / Ignorar:** Glândula rompe (`-10 Sanidade`), forçando recuo para a boca da mina.

*John segura o ombro ferido, masca o resto do chiclete encarando o túnel escuro:*
* **JOHN:** *«Não é um caso de desaparecimento. E você ainda está viva lá dentro, Emily.»*

*(Corte seco para tela preta — **yohaku** sonoro: nota sustentada de violoncelo seguida pelo zumbido distante de centenas de asas sob a terra. **FIM DA DEMO — ATO 1**).*
