<#
=====================================================================
 Reinstalar.ps1
 Reinstala tudo que o Claude Code precisa para operar nesta maquina.
 Instala: runtimes (Git, Python, Node) + ferramentas CLI (winget)
          + bibliotecas Python (pip) + pacotes Node (npm).
---------------------------------------------------------------------
 COMO RODAR (apos formatar, com internet ativa):
   - JEITO FACIL: de duplo-clique em  Reinstalar.cmd
     (ele chama este script; a UAC vai pedir permissao de Admin).
   - JEITO MANUAL: no PowerShell, rode:
        powershell -ExecutionPolicy Bypass -File ".\Reinstalar.ps1"
 Este script SE AUTO-ELEVA: se nao estiver como Administrador, ele
 relanca a si mesmo elevado (aparece a janela da UAC). E idempotente:
 rodar de novo so completa o que faltou.
=====================================================================
#>

# --- AUTO-ELEVACAO: relanca como Administrador se necessario --------
$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    if ([string]::IsNullOrEmpty($PSCommandPath)) {
        Write-Host "Rode este script a partir do arquivo .ps1 (ou do .cmd) para a auto-elevacao funcionar." -ForegroundColor Red
        return
    }
    Write-Host "Solicitando privilegios de Administrador (confirme na janela da UAC)..." -ForegroundColor Yellow
    try {
        Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
        )
    } catch {
        Write-Host "Voce cancelou a elevacao. Sem Admin alguns pacotes podem falhar." -ForegroundColor Red
    }
    return  # encerra a instancia nao-elevada
}

$ErrorActionPreference = 'Continue'

# --- Helpers -------------------------------------------------------
function Update-SessionPath {
    # Recarrega o PATH (Maquina + Usuario) na sessao atual, para que
    # python/node/etc instalados agora fiquem chamaveis sem reabrir o shell.
    $machine = [System.Environment]::GetEnvironmentVariable('Path','Machine')
    $user    = [System.Environment]::GetEnvironmentVariable('Path','User')
    $env:Path = $machine + ';' + $user
}

function Install-Win($id) {
    Write-Host "  -> $id" -ForegroundColor Cyan
    winget install -e --id $id --accept-package-agreements --accept-source-agreements --silent
    if ($LASTEXITCODE -ne 0) {
        Write-Host "     (aviso) winget retornou $LASTEXITCODE para $id (provavelmente ja instalado)." -ForegroundColor Yellow
    }
}

function Section($t) { Write-Host "`n=== $t ===" -ForegroundColor Green }

function Ensure-Graphviz {
    # O pacote winget do Graphviz nem sempre coloca o 'dot' no PATH.
    # Localiza a pasta bin, adiciona ao PATH (sessao + usuario) e registra plugins.
    if (Get-Command dot -ErrorAction SilentlyContinue) { return }
    $candidatos = @()
    $candidatos += Get-ChildItem -Path 'C:\Program Files\Graphviz*' -Directory -ErrorAction SilentlyContinue
    $candidatos += Get-ChildItem -Path 'C:\Program Files (x86)\Graphviz*' -Directory -ErrorAction SilentlyContinue
    foreach ($c in $candidatos) {
        $bin = Join-Path $c.FullName 'bin'
        if (Test-Path (Join-Path $bin 'dot.exe')) {
            $userPath = [Environment]::GetEnvironmentVariable('Path','User')
            if ($userPath -notlike "*$bin*") {
                [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $bin), 'User')
            }
            $env:Path = $env:Path + ';' + $bin
            & (Join-Path $bin 'dot.exe') -c 2>$null   # registra os plugins do Graphviz
            Write-Host "  -> Graphviz adicionado ao PATH: $bin" -ForegroundColor Cyan
            return
        }
    }
}

function Install-MermaidCli {
    # mermaid-cli baixa um Chromium via puppeteer; em rede instavel o download
    # fica pela metade (pasta existe, .exe falta). Limpamos o cache e tentamos de novo.
    Write-Host "  -> @mermaid-js/mermaid-cli (com Chromium do puppeteer)" -ForegroundColor Cyan
    $pcache = Join-Path $env:USERPROFILE '.cache\puppeteer'
    if (Test-Path $pcache) { Remove-Item -Recurse -Force $pcache -ErrorAction SilentlyContinue }
    Remove-Item Env:\PUPPETEER_SKIP_DOWNLOAD -ErrorAction SilentlyContinue
    npm install -g @mermaid-js/mermaid-cli
    if ($LASTEXITCODE -ne 0) {
        Write-Host "     (retry) baixando o Chromium separadamente e reinstalando..." -ForegroundColor Yellow
        npx --yes puppeteer browsers install chrome
        npm install -g @mermaid-js/mermaid-cli
    }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "     (aviso) mermaid-cli nao instalou (rede/Chromium). E um EXTRA; o resto segue OK." -ForegroundColor Yellow
        Write-Host "             Tente depois com:  npm install -g @mermaid-js/mermaid-cli" -ForegroundColor Yellow
    }
}

# --- Checagem do winget -------------------------------------------
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "ERRO: 'winget' nao encontrado." -ForegroundColor Red
    Write-Host "      Abra a Microsoft Store, instale 'App Installer', reabra e rode de novo." -ForegroundColor Red
    Read-Host "`nPressione Enter para fechar"
    return
}

# --- 1) Runtimes (alicerces) --------------------------------------
Section "1/4  Runtimes: Git, Python 3.13, Node.js LTS"
Install-Win 'Git.Git'
Install-Win 'Python.Python.3.13'
Install-Win 'OpenJS.NodeJS.LTS'
Update-SessionPath

# --- 2) Ferramentas CLI (Tiers 1-3 + extras) ----------------------
Section "2/4  Ferramentas (winget)"
Install-Win 'GitHub.cli'                 # gh
Install-Win 'Gyan.FFmpeg'                # video/audio -> MP4 dos pets
Install-Win 'JohnMacFarlane.Pandoc'      # md <-> docx <-> pdf <-> html
Install-Win 'ImageMagick.ImageMagick'    # imagens, PNG/GIF -> cursor
Install-Win 'BurntSushi.ripgrep.MSVC'    # busca rapida (rg)
Install-Win '7zip.7zip'                  # zip / atlas de pet / backups
Install-Win 'jqlang.jq'                  # JSON (pet.json, configs)
Install-Win 'Graphviz.Graphviz'          # diagramas/grafos (dot)
Install-Win 'ChristianSchenk.MiKTeX'     # LaTeX -> PDF
Install-Win 'sharkdp.fd'                 # achar arquivos rapido
Install-Win 'Microsoft.PowerShell'       # PowerShell 7 (pwsh)
Install-Win 'Microsoft.WindowsTerminal'  # terminal moderno
Install-Win 'Microsoft.VisualStudioCode' # editor
Install-Win 'Microsoft.VCRedist.2015+.x64' # DLLs p/ libs Python
Update-SessionPath
Ensure-Graphviz                          # garante o 'dot' no PATH

# --- 3) Bibliotecas Python (pip) ----------------------------------
Section "3/4  Bibliotecas Python (pip)"
if (Get-Command py -ErrorAction SilentlyContinue) {
    py -m pip install --upgrade pip
    py -m pip install Pillow pyyaml python-docx openpyxl python-pptx pypdf markitdown
} else {
    Write-Host "  (pulei) 'py' nao encontrado nesta sessao." -ForegroundColor Yellow
    Write-Host "          FECHE e REABRA o PowerShell e rode o script de novo." -ForegroundColor Yellow
}

# --- 4) Pacotes Node (npm) ----------------------------------------
Section "4/4  Pacotes Node (npm global)"
if (Get-Command npm -ErrorAction SilentlyContinue) {
    npm install -g @anthropic-ai/claude-code      # <- reinstala o Claude Code
    Install-MermaidCli                            # diagramas mermaid (com retry)
    npm install -g markdownlint-cli               # lint de markdown
    npm install -g prettier                       # formatador
} else {
    Write-Host "  (pulei) 'npm' nao encontrado nesta sessao." -ForegroundColor Yellow
    Write-Host "          FECHE e REABRA o PowerShell e rode o script de novo." -ForegroundColor Yellow
}

# --- Verificacao final --------------------------------------------
Update-SessionPath
Ensure-Graphviz
Section "Verificacao"
$checks = 'git','py','node','npm','gh','ffmpeg','pandoc','magick','rg','jq','dot','claude'
foreach ($c in $checks) {
    if (Get-Command $c -ErrorAction SilentlyContinue) {
        Write-Host ("  OK    {0}" -f $c) -ForegroundColor Green
    } else {
        Write-Host ("  FALTA {0}" -f $c) -ForegroundColor Red
    }
}

Write-Host "`nConcluido. Se algo aparecer como FALTA, reabra o PowerShell e rode o script de novo." -ForegroundColor Cyan
Read-Host "`nPressione Enter para fechar"
