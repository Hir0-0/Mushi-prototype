# Sincronização de Assets com o Google Drive — Mushi Prototype

Este documento registra o método oficial escolhido para sincronização de assets entre o repositório GitHub (`Hir0-0/Mushi-prototype`) e o Google Drive, bem como a estrutura de pastas, IDs, regras de validação e comandos operacionais do chat **Engenheiro de Assets**.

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
│   ├── assets_manifest.json   ← sincronizado a partir da raiz do repo
│   ├── status_report.md       ← relatório legível gerado pelo agente
│   └── README.md              ← instruções de uso para o usuário
├── 01_PLACEHOLDERS/ (1MhjTNeeWftGTArul4JbNX5XxuaCVzTtM)
│   ├── character/             (1rLJnnVMbrV0wc7HBdTHt8TBZZV6jePiY)
│   ├── environment/           (16Hd9AjI8d7D3lCMr568-K3klJ7X_n5Y7)
│   ├── ui/                    (1g1rHiSYeqWOU4DjylZP-joMNC8z7XtD_)
│   ├── audio/                 (1Ca4_G_0RMM2rkG840qxdW03ZfIApNQIl)
│   ├── fonts/                 (1g8ElZS3AwkpAlkjXYJkDM8TKO6QWy-D1)
│   └── vfx/                   (1gPBR97zkQDUAL4zhRiDaAdQSUWg21YLy)
├── 02_FINAL/ (1mVIo6ylMDpaT4zpNEoJS3GpWN8n0taMs)
│   ├── character/             (1ItRLOcV0L97Telt9To9SkvAYDBahB44s)
│   ├── environment/           (1O0IrdMry-EnGudkfi-bebNCIbwRjxW8j)
│   ├── ui/                    (1IRfFBjH9HU_l5_b2kj5n4IW26cO3B_bX)
│   ├── audio/                 (18QCBjE7G3YgUlIk9o12nLO4_jXWaF6QK)
│   ├── fonts/                 (1Cg8AoKp3x1ZUdc4FMR3K2kdK9t2J-QBY)
│   └── vfx/                   (1sD_4BSFtBIczn08WwDhsmSxfJVkk_tPE)
└── 03_REFERENCE/ (1i8FBHrqIM-hydQsnTNEEb53wkHbp7V92)
    └── (livre: concepts, plantas, referências e GDD)
```

---

## 3. Regras de Nomenclatura e Validação

1. **Nome idêntico ao placeholder:** o asset final enviado em `02_FINAL/<categoria>/` deve manter exatamente o mesmo nome em `snake_case` do arquivo correspondente em `01_PLACEHOLDERS/<categoria>/`.
2. **Versionamento:** caso suba uma versão com sufixo (ex.: `floor_grid_v2.png`), avise explicitamente no chat para que seja tratada como substituição da versão ativa.
3. **Formatos aceitos:**
   - Imagens/Texturas: `png`, `svg`, `jpg`, `webp`
   - Áudio: `ogg`, `wav`
   - Fontes: `ttf`, `otf`
   - Dados de VFX: `json`
4. **Dimensões de referência e padrão retrô (`docs/design/ART_DIRECTION.md` §§1–2):** o campo `dimensions` em [`assets_manifest.json`](../assets_manifest.json) define a dimensão final esperada (`128x128` para texturas tileable de ambiente, `64x64` para props/ícones/skills/*Phármakon*, `256x256` ou dedicados para sprites billboard 2D de personagens/inimigos, e `512x512` para `project_icon`). Filtragem obrigatória: `Nearest-Neighbor` / `Point` (sem blur) + *dithering* Bayer 4×4. As dimensões atuais dos placeholders (`64x64`) ficam registradas em `notes`.
   - Se o asset enviado em `02_FINAL/` divergir das dimensões do manifesto, o agente **não substitui automaticamente**: marca como `needs-review`, abre uma issue `asset` e pergunta ao usuário se deve redimensionar, ajustar a cena ou recusar.
5. **Assets fora do manifesto:** arquivos colocados em `02_FINAL/` sem entrada correspondente no manifesto geram issue `asset` com label `unexpected-asset` para confirmação antes de qualquer ação.

---

## 4. Ciclo de Integração e Validação

1. Usuário envia o arquivo final em `02_FINAL/<categoria>/<arquivo>`.
2. Usuário aciona `check_ready`, `integrate <asset_id>` ou `integrate_all` no chat **Engenheiro de Assets**.
3. O agente baixa o arquivo, valida formato, integridade e dimensões contra [`assets_manifest.json`](../assets_manifest.json).
4. Se válido, substitui em `repo_path`, atualiza referências se o formato mudou (e remove `.import` obsoleto para o Godot regenerar).
5. O agente executa `--import` + suíte completa **GUT headless** (regressão de todos os ciclos).
   - Se algum teste ou import falhar: reverte com `git checkout -- <path>`, marca `needs-review`, abre issue `asset` e reporta.
   - Se tudo passar: atualiza `assets_manifest.json`, `docs/ASSETS_NEEDED.md` e sincroniza o manifesto atualizado em `00_MANIFEST/`.
6. O agente reporta diff resumido + log de testes e **aguarda aprovação explícita (`"aprovado"`)** antes de commitar na `main`.

---

## 5. Comandos Disponíveis no Chat

| Comando | Ação |
|---|---|
| `sync` | Sobe `assets_manifest.json`, `status_report.md`, `README.md` e placeholders para o Google Drive. |
| `check_ready` | Lista arquivos presentes em `02_FINAL/` prontos para integração. |
| `validate <asset_id>` | Baixa temporariamente e valida formato/dimensões sem alterar o repositório. |
| `integrate <asset_id>` | Integra, testa com GUT headless e prepara relatório para aprovação de commit. |
| `integrate_all` | Executa o ciclo de integração para todos os assets `ready`. |
| `status` | Exibe tabela atualizada de todos os assets (`placeholder`/`ready`/`integrating`/`integrated`). |
| `rollback <asset_id>` | Restaura o placeholder anterior de um asset já integrado. |
| `update_manifest` | Varre o repositório para detectar novos placeholders adicionados pelo chat Engenheiro. |
