# Sincronização de Assets com o Google Drive — Mushi Prototype

Este documento registra o método oficial escolhido para sincronização de assets entre o repositório GitHub (`Hir0-0/Mushi-prototype`) e o Google Drive, bem como a estrutura de pastas, IDs, regras de validação, contrato de caminhos e comandos operacionais do chat **Engenheiro de Assets**.

---

## 1. Método de Acesso Escolhido

**Plugin oficial `gdrive` CLI nativo do Antigravity** (equivalente gerenciado à integração nativa de Drive):

- Já autenticado no ambiente do Antigravity via plugin OAuth `gdrive` (verificável com `gdrive auth status`).
- Não requer instalação manual de `rclone`, credenciais locais ou exposição de links públicos.
- Separa comandos seguros de leitura (`gdrive readonly ...`) e operações de escrita (`gdrive mutate ...`).

### Comandos base de verificação
```bash
gdrive auth status
gdrive readonly tree 1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf
```

---

## 2. Estrutura de Pastas no Google Drive

- **Pasta raiz do projeto (`MUSHI/`):** https://drive.google.com/drive/folders/1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf
- **ID da raiz:** `1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf`

```text
MUSHI/ (1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf)
├── 00_MANIFEST/ (1ttjEvmq4RmPpSuHQbtY4XdoI9P5xtIwJ)
│   ├── assets_manifest.json   ← sincronizado a partir da raiz do repo (1LxIzEvGKS3NO_2rNT5eRDEnE2e6TaTO0)
│   ├── status_report.md       ← relatório legível gerado pelo agente (1VFTjt-BJXhe_pc5L6op1Of3izdyTzEE_)
│   └── README.md              ← instruções de uso para o usuário (1kLLlwE4N02MtkIPgMExXY_h5flyHt3w8)
├── 01_PLACEHOLDERS/ (1MhjTNeeWftGTArul4JbNX5XxuaCVzTtM)
│   ├── character/             (1rLJnnVMbrV0wc7HBdTHt8TBZZV6jePiY)
│   ├── environment/           (16Hd9AjI8d7D3lCMr568-K3klJ7X_n5Y7)
│   ├── ui/                    (1g1rHiSYeqWOU4DjylZP-joMNC8z7XtD_)
│   ├── weapons/               (1Dfe546myUcmpG9cGkLWh5PAO5JrqIP4V)
│   ├── audio/                 (1Ca4_G_0RMM2rkG840qxdW03ZfIApNQIl)
│   ├── fonts/                 (1g8ElZS3AwkpAlkjXYJkDM8TKO6QWy-D1)
│   └── vfx/                   (1gPBR97zkQDUAL4zhRiDaAdQSUWg21YLy)
├── 02_FINAL/ (1mVIo6ylMDpaT4zpNEoJS3GpWN8n0taMs)
│   ├── character/             (1ItRLOcV0L97Telt9To9SkvAYDBahB44s)
│   ├── environment/           (1O0IrdMry-EnGudkfi-bebNCIbwRjxW8j)
│   ├── ui/                    (1IRfFBjH9HU_l5_b2kj5n4IW26cO3B_bX)
│   ├── weapons/               (1OX0UrDUEvsQ9FNOXwsMRpkeg71HLql4V)
│   ├── audio/                 (18QCBjE7G3YgUlIk9o12nLO4_jXWaF6QK)
│   ├── fonts/                 (1Cg8AoKp3x1ZUdc4FMR3K2kdK9t2J-QBY)
│   └── vfx/                   (1sD_4BSFtBIczn08WwDhsmSxfJVkk_tPE)
└── 03_REFERENCE/ (1i8FBHrqIM-hydQsnTNEEb53wkHbp7V92)
    ├── raw_gemini_demo_mvp/   (1eAm2_Fn4n2nrrSxAOmEVd35VEKAWc46l — backup dos 27 JPEGs 2048×2048 originais do Gemini)
    └── (livre: concepts, plantas, referências e GDD)
```

> **Subpastas `weapons/` (criadas na Frente C — Parte 1, Issue `#11`):** destinadas aos 4 viewmodels de 1ª pessoa do Lote 4 (`vm_flashlight.png`, `vm_crowbar.png`, `vm_revolver_38.png`, `vm_extraction_kit.png`).

---

## 3. Regras de Nomenclatura, `repo_path` e Validação

1. **Nome idêntico ao manifesto:** o asset final enviado em `02_FINAL/<categoria>/` deve manter exatamente o nome em `snake_case` registrado no campo `drive_final` de [`assets_manifest.json`](../assets_manifest.json) (tanto para os 5 placeholders legados quanto para os 41 assets do pacote fechado da Demo MVP).
2. **Contrato determinístico de `repo_path` (consumo pelas Frentes A `#9` e B `#10`):**
   - **Placeholders legados (5 arquivos em disco):** permanecem em `assets/placeholders/<arquivo>` para regressão de `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` e `project.godot`.
   - **Pacote Demo MVP (26 visuais + 15 áudios CC0):** espelham 1:1 o Drive em `assets/final/<categoria>/<arquivo>` (`environment/`, `character/`, `ui/`, `weapons/`, `audio/`). Os scripts de jogo consomem `res://assets/final/<categoria>/<arquivo>` via `ResourceLoader.exists(...)` com fallback procedural silencioso até a integração da Parte 2.
3. **Versionamento:** caso suba uma versão com sufixo (ex.: `env_wood_bar_floor_v2.png`), avise explicitamente no chat para que seja tratada como substituição da versão ativa.
4. **Formatos aceitos:**
   - Imagens/Texturas: `png` (obrigatório no pacote Demo MVP), `svg`, `jpg`, `webp`
   - Áudio: `ogg` (obrigatório CC0 no pacote Demo MVP), `wav`
   - Fontes: `ttf`, `otf`
   - Dados de VFX: `json`
5. **Dimensões de referência e padrão retrô (`docs/design/ART_DIRECTION.md` §§1–2 + `docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`):**
   - **Texturas tileable de ambiente (Lote 1 + legados):** `128x128` PNG (`Nearest-Neighbor` / `Point`, sem blur, *dithering* Bayer 4×4).
   - **Sprites billboard 2D de personagens, inimigo e folhagem (Lote 2):** `256x256` PNG com transparência alpha (fundo `#FF00FF` removido antes do upload).
   - **Retratos noir de diálogo (Lote 3):** `128x128` PNG com fundo escuro sólido `#14171A`.
   - **Viewmodels de 1ª pessoa (Lote 4 — `weapons/`):** `256x256` PNG com transparência alpha (mão/sobretudo no canto inferior direito).
   - **Bases de UI analógica (Lote 5 — `ui/`):**
     - `ui_notebook_paper.png`: `256x256` PNG tileable.
     - `ui_reticle_sheet.png`: **dimensão canônica preferencial `80x16`** (strip horizontal de 5 ícones `16x16`: ponto, porta, cadeado, olho/lupa, cruz FPS); a validação também aceita a alternativa **`64x64`** (grade de células `16x16`) registrada em `accepted_dimensions`.
   - **Ícone do projeto (`project_icon`):** `512x512` PNG.
   - **Áudios CC0 (Lote Áudio):** `.ogg` (OGG Vorbis mono/estéreo leve; campo `dimensions: null`).
   - Se o asset enviado em `02_FINAL/` divergir das dimensões (ou de `accepted_dimensions`) do manifesto, o agente **não substitui automaticamente**: marca como `needs-review`, abre uma issue `asset` e pergunta ao usuário se deve redimensionar, ajustar a cena ou recusar.
6. **Status no manifesto:**
   - `placeholder`: arquivo placeholder real existe em `assets/placeholders/` (5 legados).
   - `pending`: catalogado no manifesto, aguardando geração/upload em `02_FINAL/` (sem arquivo placeholder em disco; código usa fallback procedural).
   - `ready`: arquivo detectado em `02_FINAL/` pronto para validação e integração.
   - `integrating`: em validação/teste GUT.
   - `integrated`: integrado em `repo_path`, validado e testado no GUT headless.
   - `needs-review`: divergência de formato/dimensão ou falha no `--import` / GUT.
7. **Assets fora do manifesto:** arquivos colocados em `02_FINAL/` sem entrada correspondente no manifesto geram issue `asset` com label `unexpected-asset` para confirmação antes de qualquer ação.

---

## 4. Ciclo de Integração e Validação

1. Usuário envia o arquivo final em `02_FINAL/<categoria>/<arquivo>` (respeitando o protocolo anti-slop da §1 de `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`: remoção de `#FF00FF` + redimensionamento `Nearest-Neighbor`).
2. Usuário aciona `check_ready`, `integrate <asset_id>` ou `integrate_all` no chat **Engenheiro de Assets**.
3. O agente baixa o arquivo, valida formato, integridade, canal alpha (quando aplicável) e dimensões contra [`assets_manifest.json`](../assets_manifest.json).
4. Se válido, grava em `repo_path` (`assets/final/<categoria>/<arquivo>` ou `assets/placeholders/<arquivo>`), remove `.import` obsoleto para o Godot regenerar com filtragem `Nearest-Neighbor` quando aplicável.
5. O agente executa `--import` + suíte completa **GUT headless** (regressão de todos os ciclos).
   - Se algum teste ou import falhar: reverte a alteração no git, marca `needs-review`, abre issue `asset` e reporta.
   - Se tudo passar: atualiza `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e sincroniza o manifesto atualizado em `00_MANIFEST/`.
6. O agente reporta diff resumido + log de testes e **aguarda aprovação explícita (`"aprovado"`)** antes de commitar na `main`.

---

## 5. Comandos Disponíveis no Chat

| Comando | Ação |
|---|---|
| `sync` | Sobe `assets_manifest.json`, `status_report.md`, `README.md` (e placeholders em disco) para o Google Drive. |
| `check_ready` | Lista arquivos presentes em `02_FINAL/` prontos para integração. |
| `validate <asset_id>` | Baixa temporariamente e valida formato/dimensões sem alterar o repositório. |
| `integrate <asset_id>` | Integra, testa com GUT headless e prepara relatório para aprovação de commit. |
| `integrate_all` | Executa o ciclo de integração para todos os assets `ready`. |
| `status` | Exibe tabela atualizada de todos os assets (`placeholder`/`pending`/`ready`/`integrating`/`integrated`). |
| `rollback <asset_id>` | Restaura o estado anterior (placeholder ou remoção de final) de um asset já integrado. |
| `update_manifest` | Varre o repositório para detectar novos placeholders adicionados pelo chat Engenheiro. |
