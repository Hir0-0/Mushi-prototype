# CHARACTERS.md — Teia de Personagens & Tecido Urbano — MUSHI

> **Documento-alvo:** `docs/design/CHARACTERS.md`
> **Versão:** 1.0 Oficial (12 recorrentes escalonados em 3 Fases + 4 NPCs cotidianos; papéis de Rádio e Apicultor diferenciados; nomes anos 1980)
> **Nota ao Diretor:** Os nomes próprios propostos abaixo seguem o registro anos 1980 de **John** e **Emily** com ecos discretos aos mitos-base — ajuste qualquer nome que preferir.

---

## 1. Mapa da Teia Relacional (12 Personagens Recorrentes)

Quatro eixos trágicos da mitologia clássica — **laços familiares**, **traição**, **hospitalidade violada (*xénia*)** e **profecia** — operam sob a superfície de Ashpine. Nenhum personagem existe isolado: cada erro no **quadro de dedução manual** repercute em pelo menos dois vínculos.

```
     [7. Cap. Frank Miller] ◄──(ética/omissão)──► [1. John Mercer] ◄──(culpa/abandono)──► [2. Emily Vance]
                                                       │   ▲                                   │   ▲
                               (xénia tensa / bar)     │   │ (triângulo afetivo)               │   │ (traição)
                                                       ▼   ▼                                   ▼   ▼
     [4. Martha Kowalski] ◄──(mãe/filha)──► [5. Clara Kowalski]  [6. Daniel Brooks]     [10. Silvia Reyes]
             │                                     │                     │                      │
             ▼ (medo/submissão)                    ▼ (sinal AM)          ▼ (espionagem)         ▼ (silenciamento)
     [3. Xerife Arthur Graves] ◄──(acobertamento)──┴──────────► [8. Nora Bell (AM)]   [11. Evelyn Weaver]
             │                                                                                  │
             └──────────────(corpos insepultos / vale)──► [12. Walter Finch] ◄──► [9. Henry Oakes] ──┘
```

---

## 2. Escala de Metamorfose em Inseto (Estados do Corpo & Sprites Billboard)

| Estágio | Nome Clínico / *Ma* | Sinais Físicos, Comportamentais e Leitura Visual (Billboard) |
| :--- | :--- | :--- |
| **Estágio 0** | **Humano** | Sem quitina; vulnerável a gases sem `Filtro Respiratório` e sujeito a erosão de sanidade. |
| **Estágio 1** | **Latente** | Olheiras fundas, tosse seca, pupilas dilatadas, atração noturna pelo cheiro dos esporos. |
| **Estágio 2** | **Limiar *Ma* (Quitinização Parcial)** | Placas pálidas nos antebraços/pescoço, ruído seco na voz, lapsos de memória (*Letes*). |
| **Estágio 3** | **Híbrido Instável** | Membros alongados, assimetria corporal, olhos compostos refletindo o feixe da lanterna; oscila entre rotina humana e enxame. |
| **Estágio 4** | **Povo Inseto Completo** | Forma insetoide consolidada em coordenação de colmeia, mas repetindo gestos obsessivos do antigo ofício. |

---

## 3. Escalonamento por Fases (Controle de Escopo)

Para evitar explosão de produção e localização (5 idiomas no Ciclo 5), os 12 recorrentes entram em ondas claras:
- **Fase 1 — Vertical Slice / Ato 1 (5 Core):** John Mercer, Martha Kowalski, Clara Kowalski, Xerife Arthur Graves, Capitão Frank Miller (voz telefônica).
- **Fase 2 — Expansão da Cidade / Início do Ato 2 (4 Personagens):** Nora Bell (Rádio AM), Henry Oakes (Apicultor), Evelyn Weaver (Arquivista/Tecelã), Walter Finch (Zelador).
- **Fase 3 — Complexo & Clímax / Ato 2–3 (3 Personagens):** Daniel Brooks, Silvia Reyes, Emily Vance (presença física no Ato 3; voz/registros desde o Ato 1).

---

## 4. Fichas dos 12 Personagens Recorrentes

### FASE 1 — NÚCLEO DO ATO 1 (VERTICAL SLICE)

#### 1. John Mercer (O Detetive)
* **Papel:** Protagonista (35 anos, ex-detetive afastado da capital, sobretudo marrom gasto).
* **Mito-espelho:** **Édipo** (Cap. XVI) + **Enéias** (Cap. XXXI) + **Actéon** (Cap. IV).
* **Vínculos:** **Emily Vance** (ex-amada abandonada); **Capitão Frank Miller** (elo ético e policial); **Daniel Brooks** (rival afetivo e espelho).
* **Estágio:** **0 → 1 (Condicional).** Em **Sanidade < 50%** ou após abuso de álcool, suas **12 skills mentais** sofrem contaminação paranoica.
* **O que esconde (de si mesmo):** Usa a busca por Emily como penitência pelo afastamento (quase matou um assassino de crianças solto por falta de provas); recorre ao álcool para apagar a culpa.
* **Erro de dedução que piora seu destino:** Tratar a praga apenas como crime externo da Hesperia e ignorar as provas de abandono pessoal — levando ao colapso (**Final B — *Lobo na Gruta***).

#### 2. Martha Kowalski (Dona do Bar *The Rusty Lantern*)
* **Papel:** Proprietária do bar iluminado na Rua Principal; guardiã do *hub* e termômetro do medo local.
* **Mito-espelho:** **Ceres** (Cap. VII, *"Prosérpina"*).
* **Vínculos:** **Clara Kowalski** (filha que tenta silenciar para proteger); **Xerife Graves** (submissão pelo medo); **Henry Oakes** (fornecedor antigo).
* **Estágio:** **0 (Humana Exausta).** Usa tabaco e álcool para mascarar o odor químico da rua.
* **O que esconde:** Viu caminhões da Hesperia despejando tambores nos poços e tem um familiar próximo entre os desaparecidos nas fichas da cooperativa.
* **Erro de dedução:** Pressioná-la usando o nome de Clara diante do Xerife fecha o bar definitivamente à noite (perda do *hub* e da bancada local) e empurra Clara para a encosta.

#### 3. Clara Kowalski (Filha da Dona do Bar)
* **Papel:** Adolescente que trabalha no bar e deixa cair o `Molho de Chaves (COOPERATIVA)` para John.
* **Mito-espelho:** **Prosérpina / Ninfa do Rio Ciano** (Cap. VII).
* **Vínculos:** **Martha Kowalski** (conflito geracional); **John Mercer** (entrega a chave); **Nora Bell** (ouve a rádio AM às escondidas).
* **Estágio:** **1 → 2 (Inicial).** Já inalou névoa perto da encosta ("sementes"); pupilas dilatadas e atração noturna pelo zumbido.
* **O que esconde:** Foi até a cerca próxima à casa de Emily com amigos desaparecidos e já sente impulso físico de caminhar até a mata quando anoitece.
* **Erro de dedução:** Ignorar seus sintomas (`Reflexo de Lanterna` / `Taxonomia da Praga`) ou não sintetizar `Antídoto Estabilizador` antes do fim do Ato 2 faz com que ela desapareça na mata.

#### 4. Xerife Arthur Graves (A Ordem em Negação)
* **Papel:** Autoridade local hostil a forasteiros e fiador do silêncio da cidade.
* **Mito-espelho:** **Penteu** (Cap. XXI, *"Baco"*).
* **Vínculos:** **Martha Kowalski** (intimidação no bar); **John Mercer** (conhece seu afastamento na capital); **Walter Finch** (ordena ocultação de corpos sem registro).
* **Estágio:** **1 (Latente em Negação).** Tosse seca abafada em lenço e manchas sob a farda; evita a mata à noite.
* **O que esconde:** Assinou a liberação dos caminhões noturnos da Hesperia em troca de verba para a delegacia após a falência agrícola.
* **Erro de dedução:** Confrontá-lo sem `Fichas dos Desaparecidos` + `Rolos de Fita de Evelyn`; ele lacra a delegacia, empurra civis em pânico e morre cercado pelo enxame na encosta.

#### 5. Capitão Frank Miller (Ex-Chefe de John — Voz no Telefone)
* **Papel:** Contato policial distante na capital, acessível pelos telefones de disco analógicos.
* **Mito-espelho:** **Tirésias** (Cap. XXIII).
* **Vínculos:** **John Mercer** (figura paterna marcada pelo caso da capital); **Xerife Graves** (trocou ofícios disciplinares sobre John).
* **Estágio:** **0 (Externo à Cidade).**
* **O que esconde:** A Hesperia já pressionara autoridades da capital para abafar qualquer inquérito — e o departamento *deixou* a carta de Emily chegar a John porque queria alguém desacreditado e descartável investigando fora dos registros oficiais.
* **Erro de dedução:** Mentir sobre a gravidade da praga ou ignorar as ligações antes do corte das linhas; a capital aciona quarentena armada às cegas, bloqueando a evacuação no Ato 3.

---

### FASE 2 — EXPANSÃO DA CIDADE (INÍCIO DO ATO 2)

#### 6. Nora Bell (Locutora da Rádio AM 91.4 — *Papel Diferenciado*)
* **Papel:** Operadora da pequena Torre Sul de Rádio AM. **Não é mais uma "colecionadora de fitas"** — ela é a **voz viva e o radar sistêmico da praga**: monitora a interferência eletromagnética/acústica do enxame nas ondas AM em tempo real.
* **Mito-espelho:** **Cassandra** (Cap. XXVI).
* **Vínculos:** **Clara Kowalski** (única ouvinte fiel); **Xerife Graves** (ameaçou lacrar a torre); **Evelyn Weaver** (notou quando os cabos telefônicos começaram a vibrar na mesma frequência do rádio).
* **Estágio:** **1 (Latente).** Isolada na cabine, sofre hipersensibilidade auditiva à ressonância dos esporos.
* **Função única & o que esconde:** Seus boletins noturnos funcionam como **termômetro jogável do Ciclo 5**, antecipando *qual distrito vai corromper* e *onde a Flora Noturna está abrindo*. Esconde também o registro ao vivo de uma entrevista antiga em que Emily defendeu a "adaptação atmosférica" meses antes da praga.
* **Erro de dedução:** Tratar suas transmissões como ruído de `Zumbido de Colmeia` contaminada e não ajudar a estabilizar a torre; ela perde o sinal no Ato 2 e o jogador fica cego para os alertas de corrupção noturna.

#### 7. Henry Oakes (Velho Apicultor do Vale — *Papel Diferenciado*)
* **Papel:** Produtor rural cuja família faliu com a chegada da Hesperia. **Diferenciado do Zelador:** não é informante de crimes/corpos, mas o **mentor pragmático da extração biológica e da simbiose *Ma*** — a única voz da cidade que não vê a mutação apenas como apocalipse.
* **Mito-espelho:** **Baucis e Filêmon** (Cap. VI) + **Aristeu** (Cap. XXIV).
* **Vínculos:** **Martha Kowalski** (entrega mantimentos limpos no bar durante o dia); **Sam Delgado** (antigo cliente da mercearia).
* **Estágio:** **2 (Limiar *Ma* Simbiótico).** Antebraços endurecidos por quitina incipiente; tolera o zumbido sem enlouquecer.
* **Função única & o que esconde:** Ensina a técnica de **extração sem destruir o hospedeiro** (imobilizar antes do `Kit de Extração`) e é o contraponto filosófico que fundamenta o **Final C (Simbiose *Ma*)**. Esconde que alimentou deliberadamente uma colmeia com esporos do vale tentando salvar a safra, gerando o primeiro foco de `Resina de Colmeia Alterada` fora do laboratório.
* **Erro de dedução:** Queimar/destruir seus apiários por pânico em vez de extrair sob contenção; Henry perde o vínculo com o enxame e sucumbe à assimilação total.

#### 8. Evelyn Weaver (Arquivista e Telefonista Municipal)
* **Papel:** Ex-operadora da central telefônica analógica e guardiã exclusiva das **provas documentais e gravações telefônicas** do acobertamento.
* **Mito-espelho:** **Aracne** (Cap. XIV).
* **Vínculos:** **Xerife Graves** (entregou sua central à segurança da Hesperia); **Nora Bell** (tentou avisá-la antes do silenciamento).
* **Estágio:** **3 → 4 (Sub-boss *Tecelã da Rede*).** Dedos fundidos a filamentos miceliais nos postes da Central Telefônica; expõe o ponto fraco abdominal em mira FPS apenas ao tecer armadilhas.
* **O que esconde (em sua mesa/registros):** Os `Rolos de Fita da Central` provando que o Xerife autorizou o corte das linhas externas e a passagem dos caminhões.
* **Erro de dedução:** Abater a criatura em combate antes de recuperar os rolos intactos na mesa telefônica (o combate destrói o equipamento analógico e elimina a prova contra o Xerife).

#### 9. Walter Finch (Zelador do Cemitério da Serra)
* **Papel:** Coveiro idoso da capela de pedra entre o vale e a encosta; guardião da memória dos mortos sem registro (**foco exclusivo em crime humano e corpos**, sem sobrepor o Apicultor).
* **Mito-espelho:** **Polidoro & Caronte** (Cap. XXXI).
* **Vínculos:** **Xerife Graves** (obrigado a cavar covas sem lápide); **Helen Park** (recepcionista do Motel, que notou o sumiço dos dois hóspedes da capital).
* **Estágio:** **2 (Limiar *Ma* Estacionado).** Mãos parcialmente quitinizadas pelo contato constante com solo contaminado.
* **O que esconde:** Ocultou em um jazigo vazio os corpos intactos de dois auditores da capital que se hospedaram no *Pinecrest Motel* e foram assassinados por humanos — não por infectados.
* **Erro de dedução:** Atribuir o crime do jazigo ao Povo Inseto (`Memória de Cinza` contaminada) em vez de homicídio corporativo; o Xerife silencia Walter antes que ele testemunhe.

---

### FASE 3 — COMPLEXO & CLÍMAX (ATO 2–3)

#### 10. Daniel Brooks (Melhor Amigo de Emily)
* **Papel:** Contraponto afetivo de Emily e tensão emocional no triângulo com John.
* **Mito-espelho:** **Céfalo e Prócris** (Cap. III).
* **Vínculos:** **Emily Vance** (único que ficou ao lado dela); **John Mercer** (ciúme e desconfiança mútua); **Silvia Reyes** (trocava relatórios de toxicidade).
* **Estágio:** **1 (Latente).** Ferimento no braço exposto a esporos ao tentar invadir a Hesperia à noite.
* **O que esconde:** Tentou desencorajar a vinda de John (interceptando um aviso prévio) por temer que a chegada dele empurrasse Emily a acelerar o experimento final.
* **Erro de dedução:** Acusá-lo de cumplicidade criminosa com a Hesperia e negar-lhe `Antídoto Estabilizador`; ele invade o laboratório no estado *Corrompida* e é morto.

#### 11. Silvia Reyes (Técnica de Contenção da Hesperia)
* **Papel:** Ex-moradora local contratada por Emily como assistente de campo; conhece dutos, válvulas e o atalho do complexo.
* **Mito-espelho:** **Sila, filha de Niso** (Cap. XIII).
* **Vínculos:** **Emily Vance** (admiração virada em ressentimento após ser trancada fora); **Daniel Brooks** (passava-lhe dados de toxicidade por culpa).
* **Estágio:** **3 (Híbrido Instável).** Metade do torso e face com quitina pálida; ainda fala em frases curtas e guarda o `Cartão Perfurado`.
* **O que esconde:** Abriu deliberadamente uma válvula na Estação de Bombeamento sob pressão implícita de Emily, acelerando a contaminação dos poços do vale.
* **Erro de dedução:** Entregá-la ao Xerife ou acusá-la de agir por ganância sem ler seus cadernos de campo; ela se joga no poço de contenção, destruindo o atalho metroidvania.

#### 12. Emily Vance (A Cientista-Chefe)
* **Papel:** Antagonista trágica (29 anos, cabelos ruivos, jaleco gasto).
* **Mito-espelho:** **Medéia** (Cap. XVII) + **Prometeu** (Cap. II) + **Dido** (Cap. XXXI).
* **Vínculos:** **John Mercer** (ferida de abandono); **Daniel Brooks** (confidente); **Silvia Reyes** (subordinada descartada).
* **Estágio:** **2 (Limiar *Ma* Controlado → Crítico no Ato 3).** Autoaplicou microdoses estabilizadas para trabalhar perto da cratera.
* **O que esconde:** Nunca foi sequestrada. Racionalizou o pavor do abandono na criação de uma colmeia adaptada ao Carbonífero e só escreveu a John quando a mutação fugiu do controle — pedindo sem conseguir admitir que ele a detivesse.
* **Erro de dedução:** Aplicar o `Soro Reverso` sem validação epistêmica completa no quadro (`Água Turva` + `Logs da Cooperativa` + `Esporo Primordial`), causando falha parcial na reversão.

---

## 5. Tecido Urbano da Cidade — 4 NPCs Cotidianos de Apoio

> **Regra Anti-Slop:** Não são "vendedores de RPG genéricos". Cada NPC cotidiano ancora a rotina real dos anos 1980 em Ashpine, cumpre uma **função sistêmica concreta** (descanso, insumos brutos de síntese, leitura médica ou transporte) e atua como **termômetro visual da degradação da cidade** (Normal → Corrompida), com 1–2 falas-estado por ciclo (baixo custo de produção e localização).

| NPC Cotidiano | Local (Distrito) | Função Sistêmica Concreta | Gancho Narrativo / Pista | Degradação no Estado *Corrompida* |
| :--- | :--- | :--- | :--- | :--- |
| **Helen Park** *(Recepcionista)* | **Pinecrest Motel** (Beira de Estrada / Entrada do Distrito 1) | **Ponto de descanso alternativo** (avança Dia↔Noite e estabiliza Stamina/Sanidade sem depender do Bar, caso Martha feche as portas). | Livro de registro de hóspedes revela os **2 auditores da capital** que sumiram antes de John chegar (conecta direto a Walter Finch). | Fecha a recepção com tábuas no Ato 2; deixa a chave do quarto 4 num gancho com bilhete tremido. |
| **Sam Delgado** *(Dono da Mercearia)* | **Delgado's General Store** (Rua Principal — Distrito 1) | Fornece **insumos analógicos cotidianos** usados na síntese e campo: pilhas D, pano/carvão, frascos vazios, café/ervas e ácido de bateria. | Sabe quais fazendas do vale pararam de comprar mantimentos primeiro (cronologia paralela aos poços). | Prateleiras vazias e mofo *tarashikomi* nas vitrines; no Ato 2/3 apresenta Estágio 2, organizando latas vazias repetitivamente atrás do balcão. |
| **Ruth Carter** *(Enfermeira-chefe)* | **Posto Médico da Serra** (Rua Principal — Distrito 1) | Fornece **leitura clínica inicial** da praga, bandagens/soro fisiológico base e estabilização de HP quando John retorna ferido. | Prontuários de pacientes descrevem os primeiros casos de **tosse seca e placas nos antebraços** antes de serem "transferidos" pela Hesperia. | O posto fica sobrecarregado; no Ato 2 ela se tranca tratando sintomas próprios e passa a pedir `Antídoto` ou deixa os arquivos abertos ao desaparecer. |
| **Roy Dawson** *(Mecânico / Frentista)* | **Posto da Estrada** (Saída para Estrada da Montanha — Distrito 1) | Explica o **isolamento físico** (carro de John danificado/sem saída pela serra) e oferece sucata/ácido de bateria no Ato 1. | Faz manutenção nos caminhões da Hesperia e reconhece o **cheiro adocicado/ácido** e a lama verde nos pneus vindos do Vale. | O posto é engolido por névoa e cipós; o guincho fica vazio com o motor ligado na noite corrompida. |
