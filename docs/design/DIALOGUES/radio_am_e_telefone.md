# DIALOGUES: Rádio AM 91.4 (Nora Bell) & Telefone de Disco (Cap. Frank Miller) — MUSHI

> **Arquivo:** `docs/design/DIALOGUES/radio_am_e_telefone.md`
> **Dispositivos:** `obj_bar_am_radio` e `obj_bar_rotary_phone` (em `rusty_lantern_bar`, além do telefone público na Rua Principal)
> **Função Sistêmica:**
> 1. **Nora Bell (*Cassandra* — Rádio AM 91.4):** Termômetro vivo do **Ciclo 5** — avisa 1 ciclo antes qual distrito vai transitar de `NORMAL → CORROMPIDA` (`WARNING`) e quando a `Flora Noturna` abre, diferenciando-a totalmente da Arquivista (Evelyn Weaver).
> 2. **Capitão Frank Miller (*Tirésias* — Telefone de Disco):** Eixo moral e institucional da capital; revela a **`Omissão da Capital`** (alinhada a `CHARACTERS.md`: deixaram a carta de Emily chegar a John) e determina o protocolo de quarentena do Ato 3.

---

## 1. Rádio AM 91.4 — Boletins ao Vivo de Nora Bell (`npc_nora_bell`)

> **Regra de disparo:** Sintonizar o rádio à **Noite** (ou após um gatilho investigativo) toca automaticamente o boletim correspondente ao estado atual do mundo, sem exigir que o jogador adivinhe frequências obscuras.

### 1.1 Boletim 1 — Chegada / Noite 1 (`dlg_radio_night1_intro`)
* **Condição:** Ato 1, antes de abrir o arquivo da Cooperativa (`Distrito 1 = NORMAL`).
* **NORA BELL (entre chiado quente de válvula AM):**
  *"...aqui é Nora Bell na 91.4, última voz acordada na Torre Sul. O xerife mandou dizer que o nevoeiro é só inversão térmica da serra. Quem mora perto dos poços sabe que inversão térmica não tem cheiro doce nem faz a agulha do transmissor vibrar depois da meia-noite. Fiquem longe da antiga cooperativa — as linhas telefônicas de lá já começaram a chiar."*
* **Skill (`hive_hum`):**
  * *Lúcida (`≥ 50%` — `dlg_radio_n1_skill_lucid`):* «Abaixo da voz dela há um pulso rítmico constante na faixa baixa. Não é defeito de antena — é ressonância biológica.»
  * *Contaminada (`< 50%` — `dlg_radio_n1_skill_acteon`):* «Ela está transmitindo o seu nome entre a estática. A cidade inteira sabe que você chegou.»

### 1.2 Boletim 2 — Alerta Preditivo de Corrupção (`dlg_radio_warning_district`) *(Template Modular do Ciclo 5)*
* **Condição:** Dispara sempre que **qualquer distrito** entra em estado `WARNING` (1 ciclo antes de virar `CORROMPIDA`).
* **Variante Cooperativa (`district_2` — pós-Puzzle das Fichas):**
  *"...atenção na 91.4: o ruído na faixa baixa saltou três pontos perto da Cooperativa e da Central Telefônica. Quem ainda tiver coisa para buscar naquele quarteirão, vá antes do próximo ciclo virar — a névoa verde está subindo pelos bueiros."*
* **Variante Vale Agrícola (`district_3`):**
  *"...sinal falhando na linha oeste. O zumbido dos apiários do velho Henry dobrou de intensidade depois que escureceu. Os poços do vale vão virar antes do amanhecer — ninguém desça sem filtro no rosto."*
* **Variante Trilha da Encosta (`district_4` — Avisa Abertura de `Flora Noturna`!):**
  *"...quem estiver olhando para a serra de dentro do bar vai ver o brilho pálido sob as árvores. A mata da encosta acordou. As pétalas claras abrem quando o ar fica pesado assim — mas não joguem luz direta nelas nem façam barulho."*
* **Variante Rua Principal (`district_1` — Terço final do Ato 2):**
  *"...estão chegando no asfalto da rua principal. Martha, Sam, Helen — tranquem as portas com pano molhado agora. O sinal da Torre Sul não vai segurar mais uma noite..."*

### 1.3 Boletim 3 — Gravação da Entrevista Antiga de Emily (`dlg_radio_emily_interview`)
* **Condição:** Disponível no início do Ato 2 (após visitar a Trilha da Encosta ou falar com Clara sobre a Torre Sul).
* **NORA BELL:** *"Antes de cortarem minha energia, escutem o que a própria doutora da Hesperia disse no meu estúdio em abril passado — quando ainda fingiam que era só agronomia..."*
* **VOZ DE EMILY VANCE (em fita antiga, calma e hipnótica):** *"...o problema da humanidade nunca foi o clima, Nora. Foi a fragilidade do indivíduo isolado. No Carbonífero a biosfera não competia consigo mesma em silêncio — ela respirava como um só organismo. Se pudermos adaptar o hospedeiro em vez de implorar para o ambiente perdoá-lo, ninguém mais fica para trás."*
* **Consequência:** Desbloqueia a pista **`clue_emily_interview_tape`** no quadro de dedução (prova de que Emily não foi sequestrada; racionalizou o medo do abandono em ciência).

### 1.4 Sinal Perdido (`dlg_radio_signal_lost`)
* **Condição:** Se o jogador ignorou os alertas de Nora e não estabilizou a Torre Sul no Ato 2.
* **ÁUDIO:** Apenas estática branca cortada por estalos rítmicos de quitina. O jogador perde os avisos antecipados de `WARNING` para os demais distritos.

---

## 2. Telefone de Disco — Ligações com Capitão Frank Miller (`npc_frank_miller`)

> **Regra de disponibilidade:** O telefone de disco funciona no **Ato 1** e no **início do Ato 2** (enquanto Evelyn Weaver / a Central Telefônica ainda mantém linhas externas oscilando). Após o corte total no Ato 2, tirar o fone do gancho produz apenas chiado mudo.

### 2.1 Ligação 1 — Chegada em Ashpine (`dlg_phone_call_1`)
* **Gatilho:** Ato 1, antes de resolver a Cooperativa (após liberar acesso ao telefone no Bar ou usar o telefone público da Rua Principal).
* **CAP. MILLER (com chiado distante):** *"Mercer? Essa linha está quase morta. Você devia estar em licença médica na capital, não enfiado em Ashpine atrás de uma carta velha."*
* **Opções de John:**
  * **[1] *"Emily me pediu ajuda, Frank. A cidade inteira está escondendo algo."*** (`dlg_phone_c1_opt1`)
    * **MILLER:** *"Eu recebi ligação do xerife Graves ontem perguntando por que um detetive afastado estava subindo a serra. Ouça bem: sem prova no papel, você é só um bêbado invadindo jurisdição alheia. Ache algo concreto e me ligue antes que essa linha caia de vez."*
  * **[2] *"Só precisava confirmar se ela estava viva."*** (`dlg_phone_c1_opt2`)
    * **MILLER:** *"Você não foi atrás dela por generosidade, John. Foi porque ainda está tentando pagar a conta do que fez naquela sala de interrogatório. Não se mate aí em cima."*

### 2.2 Ligação 2 — Pós-Cooperativa: A Revelação da `Omissão da Capital` (`dlg_phone_call_2`)
* **Gatilho:** Após obter as **`Fichas dos Desaparecidos`** na Cooperativa (`coop_archive_shed`).
* **CAP. MILLER:** *"John? Consegui segurar a ligação por mais dois minutos. O que você achou nesse galpão?"*

| Escolha do Jogador | Chave JSON | Resposta de Frank Miller (Alinhada a `CHARACTERS.md`) | Consequência Sistêmica |
| :--- | :--- | :--- | :--- |
| **[A] Contar a Verdade Completa** *(Esporos + Hesperia + Emily + Fichas)* | `dlg_phone_c2_truth` | **MILLER** *(silêncio longo na linha)*: *"Então os boatos no conselho estadual eram reais... Escute bem, John: a Hesperia já tinha pressionado a capital há meses para enterrar qualquer inquérito sobre a serra. Quando a carta da Emily passou pela triagem e chegou às suas mãos, eles **deixaram** você subir — porque queriam um ex-detetive desacreditado para levar a culpa se o escândalo vazasse. Saia dessa cidade antes que fechem a estrada."* | **Desbloqueia `clue_capital_omission`** (`Omissão da Capital`) no quadro de dedução + seta flag `quarantine_protocol = "medical"` (prepara evacuação correta no Ato 3). |
| **[B] Minimizar / Mentir** *("Só um despejo irregular local, eu resolvo sozinho.")* | `dlg_phone_c2_lie` | **MILLER:** *"Não minta para quem te tirou da sarjeta, garoto. Se você me esconder o tamanho do buraco, o estado vai mandar uma quarentena armada às cegas quando as linhas morrerem."* | Seta flag `quarantine_protocol = "armed_lockdown"` (bloqueia evacuação segura no Ato 3; aproxima do Final B). |

* **Skill (`badge_voice`):**
  * *Lúcida (`≥ 50%` — `dlg_phone_c2_skill_lucid`):* «A voz dele vacilou quando falou da triagem da carta. Miller sabia que estavam te usando — e mesmo assim deixou você vir.»
  * *Contaminada (`< 50%` — `dlg_phone_c2_skill_acteon`):* «Ele está gravando a ligação para entregar ao xerife Graves. Desligue agora.»

### 2.3 Ligação 3 — Corte das Linhas (`dlg_phone_call_3_cut`)
* **Gatilho:** Ato 2, logo após o primeiro distrito periférico virar `CORROMPIDA` (ou após o encontro na Central Telefônica).
* **CAP. MILLER (voz engolida por estática e zumbido elétrico):** *"John?! Os cabos do condado estão caindo um por um — se você ainda consegue me ouvir, não confie na estrada principal, a ordem de bloqueio já saiu do..."* *(estalo seco, linha muda).*
* **Efeito:** Encerra permanentemente o telefone externo, consolidando o isolamento total de Ashpine para o Ato 2–3.
