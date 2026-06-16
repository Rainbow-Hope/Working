<#
=====================================================================
 Reinstalar-Pos-Format.ps1
 Reinstala tudo que o Claude Code precisa para operar nesta maquina.
 Instala: runtimes (Git, Python, Node) + ferramentas CLI (winget)
          + bibliotecas Python (pip) + pacotes Node (npm).
---------------------------------------------------------------------
 COMO RODAR (apos formatar, com internet ativa):
   1) Abra o PowerShell COMO ADMINISTRADOR
   2) Cole esta linha e de Enter:
        powershell -ExecutionPolicy Bypass -File ".\Reinstalar-Pos-Format.ps1"
   3) Se algo nao for encontrado no fim, FECHE e REABRA o PowerShell
      e rode o script de novo (ele e idempotente: pula o que ja existe).
=====================================================================
#>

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

# --- Checagens iniciais -------------------------------------------
$admin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
        ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Write-Host "AVISO: nao esta como Administrador. Alguns pacotes podem falhar." -ForegroundColor Yellow
    Write-Host "       Ideal: feche e reabra o PowerShell como Administrador." -ForegroundColor Yellow
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "ERRO: 'winget' nao encontrado." -ForegroundColor Red
    Write-Host "      Abra a Microsoft Store, instale 'App Installer', reabra o PowerShell e rode de novo." -ForegroundColor Red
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
    npm install -g @mermaid-js/mermaid-cli        # diagramas mermaid -> png/svg
    npm install -g markdownlint-cli               # lint de markdown
    npm install -g prettier                       # formatador
} else {
    Write-Host "  (pulei) 'npm' nao encontrado nesta sessao." -ForegroundColor Yellow
    Write-Host "          FECHE e REABRA o PowerShell e rode o script de novo." -ForegroundColor Yellow
}

# --- Verificacao final --------------------------------------------
Update-SessionPath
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
