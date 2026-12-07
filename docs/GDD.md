# GDD — [Nome do Projeto] (working title)

## 1. Fantasia central
Um detetive preso em uma cidade infectada por um fungo que transforma pessoas em
insetos humanoides e a cidade em uma floresta gigante. Ele investiga cenas,
interroga sobreviventes, testa pistas e sobrevive a perigos enquanto explora.

## 2. Loop principal
Explorar → investigar/interrogar/analisar → enfrentar inimigos → investigar/
interrogar/analisar → explorar → voltar à base → upgrade → repetir.

## 3. Loop secundário
Gerenciar inventário, resolver puzzles (obrigatórios e opcionais), conversar com
NPCs, minigames de pesca e culinária.

## 4. Estrutura de progressão
Campanha contínua (estilo Silent Hill), **sem runs**. Progressão narrativa com
save persistente. Roguelike entra apenas como:
- Geração procedural de masmorras (salas metroidvania, estilo Silver Pines).
- Encontros aleatórios periódicos com inimigos.
- Loot procedural.
- Upgrades permanentes via árvore de habilidades + itens persistentes.

## 5. Pilares de gameplay

### 5.1 Investigação (Disco Elysium-like)
- Coleta de pistas: clicar em objetos, diálogos, habilidades passivas, combinação.
- **12 skills mentais** em 4 categorias (3 cada):
  - **Intelecto**: Lógica, Enciclopédia, Retórica
  - **Psique**: Empatia, Autoridade, Espiritual
  - **Físico**: Resistência, Dor, Força
  - **Motor**: Assombração, Reação, Percepção
- Skills afetam **diálogo + combate + puzzle**.
- Sistema de **dedução**: o jogador combina pistas manualmente numa tela de
  raciocínio.
- Escolhas com ramificação real + variação de tom.
- Pistas erradas podem levar a combates mais difíceis (com recompensa proporcional).

### 5.2 Combate
- **1vN**, apenas o protagonista é controlável.
- **Ação por ação** com AP (Action Points) variáveis por ação.
- **Mira em primeira pessoa** para tiros (FPS), com pontos fracos expostos.
- Ações não-FPS (itens, habilidades, passar turno) também gastam AP.
- Recursos: **HP + Stamina + Sanidade**.
- **Deckbuilding leve** (cartas/habilidades) + **skill-based** (pontos fracos).
- Sistema de fraqueza/resistência elemental.
- Ritmo variável: alguns encontros rápidos e letais, outros táticos e longos.
- Início de combate: encontros fixos + zonas de perigo + investigação barulhenta.

### 5.3 Sanidade
- Queda de Sanidade causa: penalidade em testes mentais, distorção visual/áudio,
  debuff em combate (menos AP, dano reduzido) e consequências narrativas.

### 5.4 Exploração e puzzles
- Point-and-click em cenas de investigação **e** no mapa metroidvania.
- Inventário com itens usáveis no mundo, combináveis e utilizáveis em combate/
  diálogo.
- Puzzles: lógicos (Myst-like), narrativos e mecânicos.
- Cidade aberta e conectada (metroidvania) + cenas separadas para interiores/
  regiões. Ciclo dia/noite e estados do mundo (cidade "normal" vs "corrompida").

### 5.5 Narrativa
- Linear com ramificações (múltiplos finais dependendo de pistas/ações).
- NPCs recorrentes com arcos próprios.
- Protagonista fixo (nome/backstory).

## 6. Progressão do personagem
Combinação de XP/níveis, skills desbloqueadas por pistas, itens equipáveis e
combinação. Árvore de habilidades permanente + itens persistentes.

## 7. Plataformas
PC (Windows/Linux/macOS) e mobile (Android/iOS). Input: mouse/teclado + touch
(sem gamepad no MVP). UI responsiva com abstração de input unificada.

## 8. Localização
pt-BR, en, fr, jp, es. Híbrido: CSV do Godot para UI + JSON para diálogos.

## 9. Escopo do MVP (primeiros ciclos)
**Dentro**: movimento FPS em um cômodo, HUD básico (HP/Stamina/Sanidade/AP),
cena de teste rodando, save multi-slot stub, input unificado, GUT configurado,
CI mínimo (GitHub Actions headless).
**Fora**: combate completo, investigação completa, procedural, localização
completa, arte final.
**Ordem planejada**: (1) movimento + HUD + cena teste → (2) combate stub →
(3) investigação/pistas → (4) procedural → (5) localização → (6) polimento.
O Antigravity deve propor o roadmap detalhado antes de cada ciclo.

## 10. Assets e placeholders
Retângulos coloridos + sprites temporários gratuitos (itch.io). O Antigravity
baixa e commita placeholders gratuitos. Documento `ASSETS_NEEDED.md` mantido
atualizado. Substituição de assets finais via chat separado ("implementador de
assets").

## 11. Fluxo de trabalho (3 chats)
1. **Engenheiro**: implementa mecânicas no repositório.
2. **Implementador de assets**: substitui placeholders por assets finais.
3. **Bug fix**: investiga e corrige bugs reportados.