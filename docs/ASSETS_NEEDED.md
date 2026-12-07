# Assets Necessários e Mapa de Placeholders — Mushi Prototype

Este arquivo acompanha todos os **placeholders** em uso no repositório e a lista de **assets finais** necessários para o fluxo do chat **"Implementador de assets"**.

---

## 1. Placeholders Atuais (Ciclos 1 e 2)

| Arquivo Placeholder | Onde é usado | Descrição atual | Asset final esperado |
|---|---|---|---|
| `assets/placeholders/floor_grid.png` | `levels/test_room_builder.gd` | Textura de grade 64×64 cinza-esverdeada | Textura PBR de piso úmido/madeira com esporos fúngicos (tileable 1024×1024) |
| `assets/placeholders/wall_grid.png` | `levels/test_room_builder.gd` | Textura de grade 64×64 azul-acinzentada | Textura PBR de parede de concreto/papel de parede deteriorado (tileable 1024×1024) |
| `assets/placeholders/ceiling_grid.png` | `levels/test_room_builder.gd` | Textura de grade 64×64 grafite escuro | Textura PBR de teto com infiltrações e micélio (tileable 1024×1024) |
| `assets/placeholders/door_marker.png` | `levels/test_room_builder.gd` | Textura retangular marrom indicando porta Norte | Modelo 3D ou textura de porta de madeira/metal interativa com batente |
| `assets/placeholders/project_icon.png` | `project.godot` | Ícone placeholder 64×64 | Ícone oficial do jogo (512×512 PNG) |
| Barras estilizadas via `StyleBoxFlat` | `ui/game_hud.gd` | Retângulos coloridos (HP vermelho, Stamina verde, Sanidade roxo, AP dourado) | Tema de UI definitivo (ícones das 4 barras, moldura noir/orgânica, fonte tipográfica) |
| Mira central `ColorRect` 6×6 | `ui/game_hud.gd` | Quadrado branco centralizado | Sprite de retículo dinâmico (exploração vs mira FPS de combate) |
| Caixas 3D `BodyHitbox` + `WeakPointHitbox` | `systems/combat/enemy_target_3d.gd` | Tronco colorido + cubo laranja emissivo no topo + `Label3D` | Modelos 3D/sprites dos infectados insetoides (*Operário Esporulado*, *Carapaça Espreitadora*) com ponto fraco anatômico |
| Botões de carta/ação via `Button` padrão | `ui/combat_hud.gd` | Barra textual de ações (`[1]..[4]` e `Passar Turno`) | Cartas ilustradas com ícones elementais, custo de AP/Stamina e SFX de clique/disparo |

---

## 2. Packs Gratuitos Recomendados (itch.io / CC0) para Prototipagem Rápida

Caso queira enriquecer os protótipos antes da arte autoral (o chat *Implementador de assets* pode baixá-los e substituir os caminhos acima mantendo os mesmos nomes ou atualizando as constantes):

- **Texturas de prototipagem 3D**: *Kenney Prototype Textures* (CC0 — https://kenney.nl/assets/prototype-textures)
- **Ícones de UI/HUD**: *Kenney Game Icons* (CC0 — https://kenney.nl/assets/game-icons)
- **Áudio placeholder (passos, UI, ambiente)**: *Kenney Impact & Interface Sounds* (CC0)

---

## 3. Backlog de Assets para Próximos Ciclos

### Ciclo 2 (Combate Stub)
- Sprites/modelos placeholder de inimigo insetoide (corpo + destaque visual de ponto fraco).
- Efeito sonoro de disparo, acerto crítico em ponto fraco e troca de turno.
- Cartas/ícones de habilidades básicas.

### Ciclo 3 (Investigação & 12 Skills)
- 12 ícones para as skills mentais (Intelecto, Psique, Físico, Motor).
- Objetos 3D/sprites de pistas investigáveis (documento, amostra fúngica, fotografia).
- Retratos placeholder do protagonista e de 1–2 NPCs sobreviventes.

### Ciclo 4+ (Procedural & Polimento)
- Módulos arquitetônicos de salas metroidvania (corredores, portas, móveis).
- Ambiente sonoro dinâmico (cidade normal vs cidade corrompida, baixa sanidade).
