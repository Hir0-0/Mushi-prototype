# DIALOGUE_BAR_LOCAL.md (v4 — Canon Final) — Bar Local & Hub do Motel — MUSHI

> **Documento-alvo:** `docs/design/DIALOGUES/bar_local.md`
> **Locais:** Bar Local (*The Rusty Lantern* — *Engawa* Comunitário) + ganchos para o **Motel da Beira de Estrada (*Hub* Principal)**
> **Versão:** 4.0 Oficial — *Nota:* Para o roteiro completo cena a cena das 5 áreas da Vertical Slice do Ato 1 (incluindo Carro, Motel + Minigame 1, Bar + Minigame 2, Delegacia e Cooperativa/Minas), ver `docs/design/DIALOGUES/demo_ato1_completo.md`. Este arquivo detalha também os desdobramentos de Ato 1→2 no Bar.

---

## 1. Diretrizes da Cena (Tempo Híbrido & *Disco Elysium* Skills)

* **Fluxo do Tempo:** Entrar no Bar ou no Motel avança o relógio em bloco; o relógio em tempo real **pausa** durante as falas e leitura de provas, voltando a avançar em blocos ao concluir diálogos longos ou minigames comunitários dentro do ciclo clínico de 3 dias.
* **12 Skills (*Passivas + Testes Ativos*):** Disparam comentários automáticos durante as falas e oferecem testes ativos marcados (`badge_voice`, `hive_hum`, `pack_scent`, `plague_taxonomy`). Em **Sanidade < 50%**, sofrem contaminação paranoica (*Actéon*).
* **PTSD (`15→0`) vs. Álcool (*Letes*):** Em picos de tensão no balcão, John pode optar por **contar regressivamente de 15 a 0** (consumindo alguns segundos em *yohaku* sonoro, mantendo a memória limpa) ou pedir **uísque** (`+15 Estabilidade Temporária`, apagando 1–2 conexões do quadro).

---

## 2. Interação 1 — Chegada Noturna ao Bar Local (Ato 1 / Vertical Slice)

**Participantes:** John Mercer, Martha Kowalski (*Ceres*), Clara Kowalski (*Prosérpina*), Xerife Arthur Graves (*Penteu*).

*John empurra a porta de madeira do The Rusty Lantern mascando chiclete. O sino toca seco. O rádio AM 91.4 chia baixo ao fundo.*

* **JOHN:** Boa noite. Estou procurando Emily Vance. Especialista em fungos, trabalhava na Hesperia Agroquímica. Ela me escreveu antes de sumir.
* **CLARA** *(deixa uma garrafa bater forte na prateleira, nervosa)*: Ninguém do centro de pesquisa desce até aqui desde que os caminhões começaram a subir para as minas antigas...
* **MARTHA** *(corta a filha com olhar rígido)*: Para os fundos, Clara. *(para John, voz seca)* Em Ashpine ninguém faz pergunta sobre a Hesperia, detetive. Beba ou vá para o *Pinecrest Motel* na beira da estrada.

| Opção do Jogador | Mecânica (*Disco Elysium* / Item) | Reação Imediata | Consequência Sistêmica |
| :--- | :--- | :--- | :--- |
| **[1] Pressionar com Autoridade** | Teste Ativo: `Voz de Distintivo` (`badge_voice`) | **MARTHA:** *"Aqui quem manda é o xerife Graves, não um afastado da capital."* | Aumenta hostilidade; fecha acesso a um minigame comunitário inicial. |
| **[2] Tom Conciliador & Café** *(2,5 colheres de açúcar)* | Checagem Passiva: `Zumbido de Colmeia` (`hive_hum`) | **MARTHA** *(hesita vendo o jeito cansado de John mexer o café)*: *"A cidade já sangrou demais com a mineradora por cem anos. Não piore as coisas."* | Mantém confiança neutra; libera **minigame de filtragem/suprimentos** para ajudar o bar. |
| **[3] Mostrar `Carta Amassada` de Emily** | Item no inventário | **MARTHA** *(recua a mão como se o papel queimasse)*: *"Guarde essa letra antes que o segurança da Hesperia ou o xerife vejam."* | Reduz desconfiança de **Clara**; aproxima John dos segredos locais. |
| **[4] Pedir Uísque (*Letes*)** vs. **[Contar `15→0`]** | Manejo de PTSD | Uísque firma a mão mas borra uma anotação no caderno; contar `15→0` acalma o tremor mantendo a lucidez. | Uísque apaga 1 conexão recente no quadro; `15→0` preserva a dedução intacta. |

* **[FARO DE MATILHA PASSIVO — `pack_scent`, Sanidade ≥ 50%]:** *«As pupilas da menina estão dilatadas, olhos levemente avermelhados e respiração acelerada perto da porta. Sintoma de Dia 1 ou início de Dia 2.»*
* **[FARO DE MATILHA CONTAMINADO — `pack_scent`, Sanidade < 50%]:** *«Ela está olhando para o seu sobretudo porque sabe do caso da garotinha na capital. Estão te armando uma emboscada.»*

### 2.1 A Chave na Correnteza & Chegada do Xerife Arthur Graves
*Enquanto Martha atende o balcão, Clara passa atrás de John rumo aos fundos e deixa cair o **`Molho de Chaves (COOPERATIVA)`**.*
* **CLARA** *(sussurro rápido)*: Veja os arquivos antigos perto da delegacia. Antes que ele volte.

*A porta abre com estrondo do sino. O **XERIFE ARTHUR GRAVES** entra sacudindo a chuva do chapéu. Silêncio absoluto.*
* **XERIFE GRAVES:** John Mercer. Dez anos afastado e resolveu aparecer em Ashpine. A Hesperia trouxe emprego depois que a mineradora faliu e o cinema drive-in fechou. Fique no seu quarto do motel e não mexa nas minas nem no galpão.
* **JOHN** *(recolhendo discretamente as chaves no chão)*: Todo mundo aqui mente mal demais. Nos vemos na delegacia, xerife.

---

## 3. Interação 2 — Retorno com Provas & Minigame Comunitário (Ato 1 → Ato 2)

* **Confiança (*Immersive Sim*):** Ao entregar suprimentos coletados na **Mercearia** (Sam Delgado) ou completar o **minigame de filtragem de água/carvão** para o Bar e o Motel, **Martha Kowalski** quebra o silêncio: revela o despejo noturno da Hesperia próximo à fonte d'água e aponta o contato do **Minerador Antigo** e do **Descendente dos Povos Originários**.
* **Diagnóstico de Clara:** Se John aplicar `Taxonomia da Praga` (`plague_taxonomy` — Teste Ativo) e entregar um `Antídoto Estabilizador` antes do **Dia 3**, impede que Clara entre em ruptura física (hexoplacas) e casulo — mantendo a rede comunitária viva contra o **Final 4 (*Cinzas sem Testemunha*)**.

---

## 4. Interação 3 — Confronto com o Xerife Arthur Graves (*Penteu*)

* **Sem Provas:** Confrontar Graves sem as `Fichas dos Desaparecidos` e os `Rolos de Fita da Central` (Evelyn Weaver) leva-o a lacrar a **Delegacia** e marchar sozinho rumo ao Bosque, morrendo cercado por castas insetoides.
* **Com Provas Validadas no Quadro:** Graves quebra a negação, admite os acordos com o **Chefe de Segurança da Hesperia** e libera a sala de evidências da Delegacia (espingarda local e munição `.38` para o combate em tempo real estilo *Sulfur*).

---

## 5. Interação 4 — Telefone de Disco & Rádio AM 91.4 (Ato 1–2)

* **Telefone para o Capitão Frank Miller (*Tirésias*):** Contar a verdade sobre *Athropodaceae Insectaria* e a Hesperia revela a **`Omissão da Capital`** (deixaram a carta de Emily chegar a um ex-detetive afastado há 10 anos como bode expiatório); mentir provoca bloqueio armado tardio na estrada única.
* **Rádio AM 91.4 (Nora Bell — *Cassandra*):** Transmissões à meia-noite alertam sobre a **hiperoxigenação** e quais setores entram em `WARNING`, além de dar o gancho da **`Fita Master`** provando que Emily lidera o projeto voluntariamente (preparando a virada do Ato 2: Emily como **Rainha da Colmeia**).
