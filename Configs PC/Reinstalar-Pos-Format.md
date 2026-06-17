# Reinstalar após formatar — guia completo

Tudo que preciso reinstalar para o **Claude Code** voltar a operar nesta máquina (Windows 10), com as ferramentas que as skills do Cofre usam (markdown, imagens, cursores, pets animados, docx/xlsx, LaTeX).

> **Atalho:** existe um script que faz tudo de uma vez — veja [Modo automático](#modo-automático-script) no fim. O passo a passo abaixo é o modo manual / referência.

---

## Modo manual

### PARTE 1 — Instaladores para baixar (`.exe`)

São os 3 alicerces. Instale **nesta ordem** primeiro; todo o resto depende deles.

1. **Git for Windows** → https://git-scm.com/download/win
   - Pode dar "Next" em tudo.
2. **Python 3.13** → https://www.python.org/downloads/windows/
   - ⚠️ Na 1ª tela **marque "Add python.exe to PATH"** e deixe **"py launcher"** marcado. Sem isso o `pip` não funciona.
   - *(Use a 3.13, não a 3.14: algumas libs ainda não têm "wheel" para 3.14.)*
3. **Node.js LTS** → https://nodejs.org (botão **LTS**)
   - "Next" em tudo. Traz o `npm` junto. **O Claude Code roda sobre o Node.**

➡️ Depois dos 3: **feche e reabra o PowerShell** antes da Parte 2.

---

### PARTE 2 — Comandos no PowerShell (ordem exata)

Cole **uma linha por vez**, na sequência numerada.

#### Bloco 0 — Conferir o winget
```powershell
# 1
winget --version
```
> Se der erro: Microsoft Store → instale **"App Installer"** → reabra o PowerShell.

#### Bloco 1 — Ferramentas via winget (Tiers 1, 2, 3 + extras)
```powershell
# 2   GitHub CLI
winget install --id GitHub.cli
# 3   FFmpeg (MP4 dos pets / vídeo e áudio)
winget install --id Gyan.FFmpeg
# 4   Pandoc (md <-> docx <-> pdf <-> html)
winget install --id JohnMacFarlane.Pandoc
# 5   ImageMagick (imagens, PNG/GIF -> cursor)
winget install --id ImageMagick.ImageMagick
# 6   ripgrep (busca rápida)
winget install --id BurntSushi.ripgrep.MSVC
# 7   7-Zip (zip / atlas de pet / backups)
winget install --id 7zip.7zip
# 8   jq (JSON)
winget install --id jqlang.jq
# 9   Graphviz (diagramas/grafos)
winget install --id Graphviz.Graphviz
# 10  MiKTeX (LaTeX -> PDF)
winget install --id ChristianSchenk.MiKTeX
# 11  fd (achar arquivos rápido)            [EXTRA]
winget install --id sharkdp.fd
# 12  PowerShell 7                          [EXTRA]
winget install --id Microsoft.PowerShell
# 13  Windows Terminal                      [EXTRA opcional]
winget install --id Microsoft.WindowsTerminal
# 14  VS Code                               [EXTRA opcional]
winget install --id Microsoft.VisualStudioCode
# 15  Visual C++ Redistributable            [EXTRA]
winget install --id Microsoft.VCRedist.2015+.x64
```

#### Bloco 2 — Bibliotecas Python (pip)
```powershell
# 16  Atualiza o pip
py -m pip install --upgrade pip
# 17  Pillow (OBRIGATÓRIO p/ cursores e pets)
py -m pip install Pillow
# 18  PyYAML (lê frontmatter das skills)
py -m pip install pyyaml
# 19  Pacote Office (skills docx/xlsx/pptx/pdf)
py -m pip install python-docx openpyxl python-pptx pypdf
# 20  markitdown: docx/pdf/pptx -> markdown  [EXTRA]
py -m pip install markitdown
```

#### Bloco 3 — Pacotes Node (npm global)
```powershell
# 21  CLAUDE CODE (reinstala o acesso a mim!)
npm install -g @anthropic-ai/claude-code
# 22  mermaid-cli (mermaid -> png/svg)       [EXTRA]
npm install -g @mermaid-js/mermaid-cli
# 23  markdownlint-cli                        [EXTRA]
npm install -g markdownlint-cli
# 24  prettier                                [EXTRA opcional]
npm install -g prettier
```

#### Bloco 4 — Verificação final
Feche e reabra o PowerShell e cole:
```powershell
# 25
git --version; py --version; node --version; npm --version; gh --version; ffmpeg -version; pandoc --version; magick --version; rg --version; jq --version; claude --version
```
> Cada linha deve mostrar uma versão. Vazio/erro = algo não instalou.

---

### Resumo da ordem
1. **Parte 1**: Git → Python → Node.js
2. Fechar e reabrir o PowerShell
3. **Parte 2**: comandos **#1 a #24**
4. Reabrir o PowerShell → verificação **#25**

---

## Modo automático (script)

Em vez de digitar tudo, rode o script que faz Parte 1 + Parte 2 de uma vez. Há dois arquivos nesta pasta:

- **`Reinstalar.cmd`** — o lançador (é nele que você clica).
- **`Reinstalar.ps1`** — o script de fato.

### Jeito fácil (duplo-clique) — recomendado
1. Dê **duplo-clique em `Reinstalar.cmd`**.
2. O Windows abre a janela da **UAC** pedindo permissão de Administrador → clique em **Sim**.
3. Aguarde até o "Concluido" e a verificação no final (a janela só fecha quando você apertar Enter).

> Por que o `.cmd`? Um `.ps1` sozinho **não roda** com duplo-clique (abre no Bloco de Notas) e pode esbarrar na política de execução. O `.cmd` contorna isso e o `.ps1` **se auto-eleva** (pede a UAC) — você não precisa abrir o PowerShell como Admin manualmente.

### Jeito manual (pelo terminal)
1. Abra o PowerShell (pode ser sem Admin; o script se eleva sozinho).
2. Vá até esta pasta, ex.: `cd "$env:USERPROFILE\Cofre\Configs PC"`
3. Rode:
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\Reinstalar.ps1"
   ```

### Observações
- O script é **idempotente**: se algo aparecer como **FALTA** no fim, **feche e reabra** o PowerShell (ou rode o `.cmd` de novo) — ele pula o que já existe; o PATH só atualiza em sessão nova.
- Já traz correções automáticas para dois tropeços comuns: coloca o **`dot` (Graphviz)** no PATH e reinstala o **`mermaid-cli`** com nova tentativa quando o download do Chromium falha por rede instável.

---

## Referência rápida — para que serve cada um

| Ferramenta | Serve para |
|---|---|
| Git | Controle de versão (este Cofre é repositório) |
| Python + py | Roda as skills (imagens, cursores, pets, conversões) |
| Node + npm | Roda o **Claude Code** e o ecossistema `npx` |
| Claude Code | É como você me usa nesta máquina |
| gh | Operações no GitHub (PRs, issues) |
| FFmpeg | Gerar MP4 das animações de pet; vídeo/áudio |
| Pandoc | Converter entre md/docx/pdf/html |
| ImageMagick | Converter/compor imagens; PNG/GIF → cursor |
| ripgrep / fd | Busca de texto / de arquivos ultrarrápida |
| 7-Zip | Extrair e empacotar arquivos |
| jq | Manipular JSON (pet.json, configs) |
| Graphviz | Diagramas e grafos |
| MiKTeX | Compilar LaTeX → PDF |
| Pillow | Geração/edição de imagem (cursores, sprites de pet) |
| PyYAML | Ler frontmatter YAML das skills |
| python-docx / openpyxl / python-pptx / pypdf | Skills de Office (docx/xlsx/pptx/pdf) |
| markitdown | Converter documentos → markdown |
| mermaid-cli | Renderizar diagramas mermaid |
| PowerShell 7 / Windows Terminal / VS Code | Shell e editor melhores |
| VC++ Redist | DLLs exigidas por algumas libs Python |
