# Instalador do AUTOVice (concessionaria no celular do jogo) para o VODKA ou o larp.
# AUTOVice installer (car dealership on the in-game phone) for VODKA or larp.
# Jeito facil / easy way: INSTALAR.cmd (portugues) ou / or INSTALL.cmd (English).
# Opcional / optional: instalar.ps1 -Idioma pt|en -Pasta "D:\...\pasta do vodka.exe"
#   -SemVariaveis  = nao mexe nas variaveis de ambiente / leave environment variables alone (teste / testing)
#   -SemPerguntas  = nao roda o Fetch-Fotos.py / don't run Fetch-Fotos.py
#   -ModsExtra "D:\...\mods" = pasta de mods extra do launcher (LARP_MODS_DIR) / the launcher's extra mods folder
#
# Versao 18/12/2026: instala em TODAS as copias do VODKA que achar (a compilada pelo Americas Launcher, a release
# baixada por ele, a copia vinculada e a do launcher do proprio VODKA), cuida da pasta de mods extra do launcher
# (LARP_MODS_DIR, que o VODKA le ANTES da pasta mods\ ao lado do vodka.exe) e liga o celular tambem por um arquivo
# (mods\larp_phone_web.txt), entao nao depende mais de fechar e reabrir o launcher.
param(
    [ValidateSet('pt', 'en')][string]$Idioma = 'pt',
    [string]$Pasta,
    [string]$ModsExtra,
    [switch]$SemVariaveis,
    [switch]$SemPerguntas
)
$ErrorActionPreference = 'Stop'
$en = $Idioma -eq 'en'
function T([string]$pt, [string]$ing) { if ($en) { $ing } else { $pt } }
function Escrever([string]$t, [string]$cor = 'Gray') { Write-Host $t -ForegroundColor $cor }
$aqui = $PSScriptRoot
$arq = Join-Path $aqui (T 'arquivos' 'files')
$App = 'concessionaria'

# Pasta base = onde fica o vodka.exe (ou a pasta de cima, se o larp.exe estiver em bin\).
function Base-DaPasta([string]$p) {
    if (-not $p) { return $null }
    $p = $p.Trim().Trim('"')
    if (Test-Path -LiteralPath $p -PathType Leaf) { $p = Split-Path $p -Parent }
    if (-not (Test-Path -LiteralPath $p -PathType Container)) { return $null }
    $p = (Resolve-Path -LiteralPath $p).Path.TrimEnd('\')
    if ((Split-Path $p -Leaf) -ieq 'bin') { $p = Split-Path $p -Parent }
    return $p
}
function Tem-Jogo([string]$b) {
    foreach ($n in 'vodka.exe', 'larp.exe') {
        if (Test-Path -LiteralPath (Join-Path $b $n)) { return $true }
        if (Test-Path -LiteralPath (Join-Path $b "bin\$n")) { return $true }
    }
    return $false
}
function Ler-Json([string]$f) {
    try { if (Test-Path -LiteralPath $f) { return (Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json) } } catch { }
    return $null
}

# Cada instalacao achada: Base (pasta do vodka.exe), Extra (pasta de mods que o launcher passa em LARP_MODS_DIR), De (quem achou).
$alvos = New-Object System.Collections.Generic.List[object]
function Por-Alvo([string]$exeOuPasta, [string]$extra, [string]$de) {
    $b = Base-DaPasta $exeOuPasta
    if (-not $b -or -not (Tem-Jogo $b)) { return }
    foreach ($x in $alvos) { if ($x.Base -ieq $b) { return } }
    $alvos.Add([pscustomobject]@{ Base = $b; Extra = $extra; De = $de })
}

Escrever ''
Escrever (T '=== AUTOVice - concessionaria no celular do jogo ===' '=== AUTOVice - car dealership on the in-game phone ===') Cyan

# 1) achar o jogo
if ($Pasta) {
    $b = Base-DaPasta $Pasta
    if (-not $b) { throw ((T 'Pasta nao encontrada: {0}' 'Folder not found: {0}') -f $Pasta) }
    $alvos.Add([pscustomobject]@{ Base = $b; Extra = $ModsExtra; De = (T 'pasta escolhida' 'chosen folder') })
} else {
    # Americas Launcher (normal ou portatil). O VODKA dele roda com LARP_MODS_DIR = <pasta do VODKA>\mods
    # (%LOCALAPPDATA%\larp\mods se voce nao escolheu outra) nas versoes novas do launcher.
    $raizesAL = @(Join-Path $env:LOCALAPPDATA 'AmericasLauncher')
    foreach ($raiz in $raizesAL) {
        $cfg = Ler-Json (Join-Path $raiz 'config.json')
        $runners = $raiz
        if ($cfg -and $cfg.CustomRunnersDir) { $runners = [string]$cfg.CustomRunnersDir }
        $vodkaRoot = Join-Path $env:LOCALAPPDATA 'larp'
        if ($cfg -and $cfg.VodkaRoot) { $vodkaRoot = [string]$cfg.VodkaRoot }
        $extras = @{
            'vodka'      = (Join-Path $vodkaRoot 'mods')
            'vodka-rdna' = (Join-Path $env:APPDATA 'app.vglalala.vodka-rdna\mods')
        }
        foreach ($id in 'vodka', 'vodka-rdna') {
            Por-Alvo (Join-Path $runners "sources\$id\target\release") $extras[$id] "Americas Launcher ($id, build)"
            $rel = Join-Path $runners "releases\$id"
            $estado = Join-Path $rel '.al-release.txt'
            if (Test-Path -LiteralPath $estado) {
                $exe = (Get-Content -LiteralPath $estado | Where-Object { $_ -match '^\s*exe\s*=' } | Select-Object -First 1) -replace '^\s*exe\s*=\s*', ''
                if ($exe) { Por-Alvo (Join-Path $rel $exe) $extras[$id] "Americas Launcher ($id, release)" }
            }
        }
        if ($cfg -and $cfg.LinkedRunners) {
            foreach ($p in $cfg.LinkedRunners.PSObject.Properties) {
                $id = [string]$p.Name
                $ex = $null; if ($extras.ContainsKey($id)) { $ex = $extras[$id] }
                Por-Alvo ([string]$p.Value) $ex "Americas Launcher ($id, $(T 'copia vinculada' 'linked copy'))"
            }
        }
    }
    # Launcher do proprio VODKA (app.skuza.vodka): paths.larpExe e paths.modsDir
    foreach ($d in (Join-Path $env:APPDATA 'app.skuza.vodka'), (Join-Path $env:LOCALAPPDATA 'app.skuza.vodka')) {
        $cfg = Ler-Json (Join-Path $d 'launcher-config.json')
        if ($cfg -and $cfg.paths -and $cfg.paths.larpExe) {
            $ex = $null; if ($cfg.paths.modsDir) { $ex = [string]$cfg.paths.modsDir }
            Por-Alvo ([string]$cfg.paths.larpExe) $ex (T 'launcher do VODKA' 'VODKA launcher')
        }
    }
    if ($ModsExtra) { foreach ($x in $alvos) { $x.Extra = $ModsExtra } }
}
if ($alvos.Count -eq 0) {
    $msg = T 'Escolha a pasta onde esta o vodka.exe (ou o larp.exe)' 'Choose the folder with vodka.exe (or larp.exe)'
    Escrever "$msg..." Yellow
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = $msg
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $b = Base-DaPasta $dlg.SelectedPath
        if ($b) { $alvos.Add([pscustomobject]@{ Base = $b; Extra = $ModsExtra; De = (T 'pasta escolhida' 'chosen folder') }) }
    }
}
if ($alvos.Count -eq 0) { throw (T 'Nao achei a pasta do jogo. Rode de novo e escolha a pasta do vodka.exe (ou do larp.exe).' 'Game folder not found. Run it again and choose the folder with vodka.exe (or larp.exe).') }
# a pasta de mods extra que o usuario pos nas variaveis vale para todas
$envExtra = [Environment]::GetEnvironmentVariable('LARP_MODS_DIR', 'User')
if ($envExtra -and -not $ModsExtra) { foreach ($x in $alvos) { if (-not $x.Extra) { $x.Extra = $envExtra } } }

Escrever ((T 'Instalacoes do jogo achadas: {0}' 'Game installs found: {0}') -f $alvos.Count)
foreach ($x in $alvos) { Escrever ("  - {0}  [{1}]" -f $x.Base, $x.De) }

# 2) o jogo tem que estar fechado (a DLL do celular fica presa enquanto ele roda)
$abertos = @(Get-Process -Name 'vodka', 'larp' -ErrorAction SilentlyContinue)
if ($abertos.Count -gt 0) { throw (T 'Feche o jogo antes de instalar (vodka.exe ou larp.exe esta aberto).' 'Close the game before installing (vodka.exe or larp.exe is running).') }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$sNovo = T 'novo' 'new'
$sIgual = T 'igual, mantido' 'same, kept'
$sTrocado = T 'trocado (o antigo foi para autovice-backup)' 'replaced (old one saved in autovice-backup)'
$nada = '<nada>'

# Copia um arquivo; o que ja existia e era diferente vai para <base>\autovice-backup\<data>\ (mesmo caminho;
# fora da base: pasta "extra\").
function Copiar([string]$origem, [string]$destino) {
    New-Item -ItemType Directory -Force (Split-Path $destino -Parent) | Out-Null
    if (Test-Path -LiteralPath $destino) {
        if ((Get-FileHash -LiteralPath $destino).Hash -eq (Get-FileHash -LiteralPath $origem).Hash) { return $sIgual }
        if ($destino.StartsWith($script:base + '\', [StringComparison]::OrdinalIgnoreCase)) { $rel = $destino.Substring($script:base.Length).TrimStart('\') }
        else { $rel = 'extra\' + (Split-Path $destino -Leaf) }
        $guarda = Join-Path $script:backup $rel
        New-Item -ItemType Directory -Force (Split-Path $guarda -Parent) | Out-Null
        Copy-Item -Force -LiteralPath $destino $guarda
        $script:trocados.Add($rel)
        Copy-Item -Force -LiteralPath $origem $destino
        Unblock-File -LiteralPath $destino
        return $sTrocado
    }
    Copy-Item -Force -LiteralPath $origem $destino
    Unblock-File -LiteralPath $destino
    return $sNovo
}

# Liga o celular por arquivo: <pasta da DLL>\larp_phone_web.txt com apps=... (o app entra na lista, os outros ficam).
function Ligar-Celular([string]$pastaDll) {
    $f = Join-Path $pastaDll 'larp_phone_web.txt'
    $lista = @()
    if (Test-Path -LiteralPath $f) {
        foreach ($l in Get-Content -LiteralPath $f) {
            if ($l -match '^\s*apps\s*=(.*)$') { $lista += @($Matches[1] -split '[,; ]' | Where-Object { $_ }) }
        }
    }
    if ($lista -notcontains $App) { $lista = @($App) + $lista }
    $txt = @(
        '; Liga os apps do celular (larp_phone_web.dll) sem depender das variaveis de ambiente.',
        '; Turns on the phone apps (larp_phone_web.dll) without the environment variables.',
        '; apps = concessionaria, corre, vida, youtube, duckduckgo (na ordem da tela / in screen order)',
        ('apps=' + ($lista -join ','))
    )
    Set-Content -LiteralPath $f -Value $txt -Encoding ASCII
    return ($lista -join ',')
}

$resumo = New-Object System.Collections.Generic.List[string]
foreach ($alvo in $alvos) {
    $script:base = $alvo.Base
    $script:backup = Join-Path $base "autovice-backup\$stamp"
    $script:trocados = New-Object System.Collections.Generic.List[string]
    Escrever ''
    Escrever ((T '--- Instalando em {0}' '--- Installing into {0}') -f $base) Cyan

    $mods = Join-Path $base 'mods'
    New-Item -ItemType Directory -Force $mods | Out-Null
    $extra = $null
    if ($alvo.Extra) {
        $e = ([string]$alvo.Extra).Trim().Trim('"').TrimEnd('\')
        if ($e -and (Test-Path -LiteralPath $e -PathType Container)) {
            $e = (Resolve-Path -LiteralPath $e).Path.TrimEnd('\')
            if ($e -ine $mods) { $extra = $e }
        }
    }
    if ($extra) { Escrever ((T 'Pasta de mods extra do launcher (lida antes de mods\): {0}' "Launcher's extra mods folder (read before mods\): {0}") -f $extra) }

    # 3) ViceHook (a base dos plugins .asi). Ele carrega os .asi que estao AO LADO dele.
    $vhInstalado = 0
    $carregadorInstalado = 0
    if ($extra -and (Test-Path -LiteralPath (Join-Path $extra 'ViceHook.dll'))) {
        $vhDir = $extra
        Escrever (T 'ViceHook ja esta na pasta de mods do launcher: o AUTOVice vai ao lado dele.' "ViceHook is already in the launcher's mods folder: AUTOVice goes next to it.")
    } elseif (Test-Path -LiteralPath (Join-Path $mods 'ViceHook.dll')) {
        $vhDir = $mods
        Escrever (T 'ViceHook ja esta em mods\: o AUTOVice vai ao lado dele.' 'ViceHook is already in mods\: AUTOVice goes next to it.')
    } else {
        $vhDir = Join-Path $base 'vicehook'
        $vhDll = Join-Path $vhDir 'ViceHook.dll'
        if (Test-Path -LiteralPath $vhDll) {
            Escrever (T 'ViceHook ja instalado em vicehook\: mantido o seu.' 'ViceHook already installed in vicehook\: keeping yours.')
        } else {
            Copiar (Join-Path $arq 'vicehook\ViceHook.dll') $vhDll | Out-Null
            $vhInstalado = 1
            Escrever 'ViceHook.dll -> vicehook\'
        }
        $carr = Join-Path $mods 'carrega-vicehook.dll'
        if (-not (Test-Path -LiteralPath $carr)) { $carregadorInstalado = 1 }
        Escrever ('carrega-vicehook.dll -> mods\  ({0})' -f (Copiar (Join-Path $arq 'mods\carrega-vicehook.dll') $carr))
    }
    $vhNome = if ($vhDir.StartsWith($base + '\', [StringComparison]::OrdinalIgnoreCase)) { $vhDir.Substring($base.Length).TrimStart('\') } else { $vhDir }

    # 4) o plugin da compra (Concessionaria.asi) e o Odometro; os dados ficam em Concessionaria\ e Odometro\ ao lado
    $dados = Join-Path $vhDir 'Concessionaria'
    New-Item -ItemType Directory -Force $dados | Out-Null
    Escrever ('Concessionaria.asi -> {0}\  ({1})' -f $vhNome, (Copiar (Join-Path $arq 'vicehook\Concessionaria.asi') (Join-Path $vhDir 'Concessionaria.asi')))
    Escrever ('Odometro.asi -> {0}\  ({1})' -f $vhNome, (Copiar (Join-Path $arq 'vicehook\Odometro.asi') (Join-Path $vhDir 'Odometro.asi')))
    $odo = Join-Path $vhDir 'Odometro'
    New-Item -ItemType Directory -Force $odo | Out-Null
    $mot = Join-Path $odo 'motores.txt'
    if (Test-Path -LiteralPath $mot) {
        Escrever (T 'Odometro\motores.txt ja existia: mantida a sua tabela.' 'Odometro\motores.txt already existed: keeping your table.')
    } else {
        Copy-Item -LiteralPath (Join-Path $arq 'vicehook\Odometro\motores.txt') $mot
    }

    # 5) o celular (DLL), ligado pelo arquivo larp_phone_web.txt ao lado dela, e a loja
    $celAntes = Test-Path -LiteralPath (Join-Path $mods 'larp_phone_web.dll')
    Escrever ('larp_phone_web.dll -> mods\  ({0})' -f (Copiar (Join-Path $arq 'mods\larp_phone_web.dll') (Join-Path $mods 'larp_phone_web.dll')))
    $apps = Ligar-Celular $mods
    Escrever ((T 'mods\larp_phone_web.txt: apps={0}' 'mods\larp_phone_web.txt: apps={0}') -f $apps)
    $celExtra = ''
    if ($extra -and (Test-Path -LiteralPath (Join-Path $extra 'larp_phone_web.dll'))) {
        # o VODKA carrega a pasta extra primeiro e PULA um arquivo de mesmo nome em mods\: a copia de la tem que ser a nossa
        $r = Copiar (Join-Path $arq 'mods\larp_phone_web.dll') (Join-Path $extra 'larp_phone_web.dll')
        if ($r -ne $sIgual) { Escrever (T 'Havia outro larp_phone_web.dll na pasta de mods do launcher (ele escondia o nosso): trocado.' "There was another larp_phone_web.dll in the launcher's mods folder (it hid ours): replaced.") Yellow }
        Escrever ('larp_phone_web.dll -> {0}  ({1})' -f $extra, $r)
        Ligar-Celular $extra | Out-Null
        $celExtra = $extra
    }
    $loja = Join-Path $base 'concessionaria'
    New-Item -ItemType Directory -Force $loja, (Join-Path $loja 'pedidos') | Out-Null
    foreach ($n in 'index.html', 'catalogo.js', 'logo.png', 'Fetch-Fotos.py', 'gtabase-vehicles.json') {
        Escrever ('{0} -> concessionaria\  ({1})' -f $n, (Copiar (Join-Path $arq "concessionaria\$n") (Join-Path $loja $n)))
    }

    # 6) anotacao para o desinstalador (a primeira instalacao vale: atualizar por cima nao apaga o que ela lembra)
    $anotArq = Join-Path $base 'autovice-instalacao.txt'
    $velha = $null
    foreach ($c in (Join-Path $dados 'instalacao.txt'), (Join-Path $base 'vicehook\Concessionaria\instalacao.txt'), (Join-Path $base 'mods\Concessionaria\instalacao.txt')) {
        if (Test-Path -LiteralPath $c) { $velha = $c; break }
    }
    if (-not (Test-Path -LiteralPath $anotArq)) {
        if ($velha) {
            Copy-Item -LiteralPath $velha $anotArq
            if ($celExtra) { Add-Content -LiteralPath $anotArq -Value "celular_extra=$celExtra" -Encoding ASCII }
        } else {
            $webAntes = [Environment]::GetEnvironmentVariable('LARP_PHONE_WEB', 'User')
            $appsAntes = [Environment]::GetEnvironmentVariable('LARP_PHONE_APPS', 'User')
            $anot = @(
                "; Anotacao do instalador do AUTOVice ($stamp). Usada pelo desinstalador / used by the uninstaller.",
                "pasta_vicehook=$vhNome",
                "vicehook_instalado=$vhInstalado",
                "carregador_instalado=$carregadorInstalado",
                ('celular_existia={0}' -f [int]$celAntes),
                ('backup={0}' -f $(if ($trocados.Count) { "autovice-backup\$stamp" } else { '' })),
                ('variaveis={0}' -f [int](-not $SemVariaveis)),
                ('web_antes={0}' -f $(if ($null -ne $webAntes) { $webAntes } else { $nada })),
                ('apps_antes={0}' -f $(if ($null -ne $appsAntes) { $appsAntes } else { $nada })),
                "celular_extra=$celExtra"
            )
            Set-Content -LiteralPath $anotArq -Value $anot -Encoding ASCII
        }
    }
    if ($trocados.Count) { Escrever ((T 'Arquivos antigos guardados em autovice-backup\{0}\: {1}' 'Old files saved in autovice-backup\{0}\: {1}') -f $stamp, ($trocados -join ', ')) }
    $resumo.Add($base)
}

# 7) variaveis de usuario tambem (o arquivo larp_phone_web.txt ja basta; elas ficam para o Corre e versoes antigas)
if ($SemVariaveis) {
    Escrever (T 'Variaveis de ambiente: nao mexi (-SemVariaveis).' 'Environment variables: left alone (-SemVariaveis).') Yellow
} else {
    $appsAntes = [Environment]::GetEnvironmentVariable('LARP_PHONE_APPS', 'User')
    [Environment]::SetEnvironmentVariable('LARP_PHONE_WEB', '1', 'User')
    $lista = @()
    if ($appsAntes) { $lista = @($appsAntes -split '[,; ]' | Where-Object { $_ }) }
    if ($lista -notcontains $App) { $lista = @($App) + $lista }
    [Environment]::SetEnvironmentVariable('LARP_PHONE_APPS', ($lista -join ','), 'User')
    Escrever ''
    Escrever ((T 'Celular ligado: LARP_PHONE_WEB=1, LARP_PHONE_APPS={0}' 'Phone enabled: LARP_PHONE_WEB=1, LARP_PHONE_APPS={0}') -f ($lista -join ','))
}

Escrever ''
Escrever ((T 'Instalado em {0} pasta(s)!' 'Installed into {0} folder(s)!') -f $resumo.Count) Green

# 8) fotos dos carros: roda o Fetch-Fotos.py copiado em concessionaria\ (se as fotos ainda nao existirem)
if (-not $SemPerguntas) {
    $semFotos = @($resumo | Where-Object { -not (Test-Path -LiteralPath (Join-Path $_ 'concessionaria\fotos\fotos.js')) })
    if ($semFotos.Count) {
        $py = Get-Command python -ErrorAction SilentlyContinue
        if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
        if (-not $py) {
            Escrever (T 'Python nao encontrado: as fotos dos carros nao foram baixadas (a loja mostra desenhos).' 'Python not found: car photos were not downloaded (the store shows drawings).') Yellow
        } else {
            Escrever ''
            Escrever (T 'Baixando as fotos dos carros (Fetch-Fotos.py)...' 'Downloading car photos (Fetch-Fotos.py)...') Cyan
            foreach ($b in $semFotos) {
                $lojaAlvo = Join-Path $b 'concessionaria'
                $scriptFotos = Join-Path $lojaAlvo 'Fetch-Fotos.py'
                if (-not (Test-Path -LiteralPath $scriptFotos)) {
                    Escrever ((T 'Fetch-Fotos.py nao esta em {0}: pulando.' 'Fetch-Fotos.py is not in {0}: skipping.') -f $lojaAlvo) Yellow
                    continue
                }
                Push-Location -LiteralPath $lojaAlvo
                try {
                    & $py.Source $scriptFotos
                    if ($LASTEXITCODE -ne 0) {
                        Escrever ((T 'Fetch-Fotos.py falhou em {0} (codigo {1}).' 'Fetch-Fotos.py failed in {0} (code {1}).') -f $lojaAlvo, $LASTEXITCODE) Yellow
                    }
                } finally {
                    Pop-Location
                }
            }
        }
    }
}

Escrever ''
Escrever (T 'Pode abrir o jogo pelo seu launcher. No jogo: tire o celular e abra o app AUTOVice.' 'You can start the game from your launcher. In the game: take out the phone and open the AUTOVice app.') Green
Escrever (T 'Se o app nao aparecer, veja "O app nao aparece" no LEIA-ME.txt.' 'If the app does not show up, see "The app does not show up" in README.txt.') Green