# Desinstalador do AUTOVice + Odometro. / AUTOVice + Odometro uninstaller.
# Jeito facil / easy way: DESINSTALAR.cmd (portugues) ou / or UNINSTALL.cmd (English).
# Opcional / optional: desinstalar.ps1 -Idioma pt|en -Pasta "D:\...\pasta do vodka.exe"  -SemVariaveis
# Tira o AUTOVice de todas as copias do jogo onde ele foi instalado.
# As compras (pasta Concessionaria\) e a quilometragem dos carros (pasta Odometro\) NAO sao apagadas.
# Purchases (Concessionaria\ folder) and car mileage (Odometro\ folder) are NOT deleted.
param(
    [ValidateSet('pt', 'en')][string]$Idioma = 'pt',
    [string]$Pasta,
    [string]$ModsExtra,
    [switch]$SemVariaveis
)
$ErrorActionPreference = 'Stop'
$en = $Idioma -eq 'en'
function T([string]$pt, [string]$ing) { if ($en) { $ing } else { $pt } }
function Escrever([string]$t, [string]$cor = 'Gray') { Write-Host $t -ForegroundColor $cor }
$App = 'concessionaria'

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
Escrever (T '=== Desinstalar o AUTOVice ===' '=== Uninstall AUTOVice ===') Cyan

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
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = (T 'Escolha a pasta onde esta o vodka.exe (ou o larp.exe)' 'Choose the folder with vodka.exe (or larp.exe)')
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $b = Base-DaPasta $dlg.SelectedPath
        if ($b) { $alvos.Add([pscustomobject]@{ Base = $b; Extra = $ModsExtra; De = '' }) }
    }
}
if ($alvos.Count -eq 0) { throw (T 'Nao achei a pasta do jogo.' 'Game folder not found.') }
$abertos = @(Get-Process -Name 'vodka', 'larp' -ErrorAction SilentlyContinue)
if ($abertos.Count -gt 0) { throw (T 'Feche o jogo antes de desinstalar.' 'Close the game before uninstalling.') }
$sRemovido = T 'removido' 'removed'

function Tirar([string]$f, [string]$nome) {
    if (Test-Path -LiteralPath $f) { Remove-Item -Force -LiteralPath $f; Escrever "${sRemovido}: $nome" }
}
function Devolver([string]$rel, [string]$destino) {
    if (-not $script:bk) { return $false }
    $g = Join-Path $script:bk $rel
    if (-not (Test-Path -LiteralPath $g)) { return $false }
    if (-not $destino) { $destino = Join-Path $script:base $rel }
    Copy-Item -Force -LiteralPath $g $destino
    Escrever ((T 'devolvido o antigo: {0}' 'restored the old one: {0}') -f $destino)
    return $true
}
# Tira o app de larp_phone_web.txt; devolve os apps que sobraram (arquivo apagado se nao sobrar nenhum).
function Desligar-Celular([string]$pastaDll) {
    $f = Join-Path $pastaDll 'larp_phone_web.txt'
    if (-not (Test-Path -LiteralPath $f)) { return @() }
    $lista = @()
    foreach ($l in Get-Content -LiteralPath $f) {
        if ($l -match '^\s*apps\s*=(.*)$') { $lista += @($Matches[1] -split '[,; ]' | Where-Object { $_ -and $_ -ine $App }) }
    }
    if ($lista.Count) {
        (Get-Content -LiteralPath $f) | ForEach-Object { if ($_ -match '^\s*apps\s*=') { 'apps=' + ($lista -join ',') } else { $_ } } | Set-Content -LiteralPath ($f + '.tmp') -Encoding ASCII
        Move-Item -Force -LiteralPath ($f + '.tmp') $f
    } else {
        Remove-Item -Force -LiteralPath $f
    }
    return $lista
}

$outrosApps = @()
$apps = [Environment]::GetEnvironmentVariable('LARP_PHONE_APPS', 'User')
if ($apps) { $outrosApps = @($apps -split '[,; ]' | Where-Object { $_ -and $_ -ine $App }) }
$webAntesGeral = $null
$variaveisGeral = $true
$feitos = 0

foreach ($alvo in $alvos) {
    $script:base = $alvo.Base
    $base = $alvo.Base
    $mods = Join-Path $base 'mods'
    # anotacao do instalador (nova ao lado do vodka.exe; as antigas ficavam em ...\Concessionaria\instalacao.txt)
    $a = @{}
    $anotArq = $null
    foreach ($c in 'autovice-instalacao.txt', 'vicehook\Concessionaria\instalacao.txt', 'mods\Concessionaria\instalacao.txt') {
        $f = Join-Path $base $c
        if (Test-Path -LiteralPath $f) { $anotArq = $f; break }
    }
    $temLoja = Test-Path -LiteralPath (Join-Path $base 'concessionaria')
    if (-not $anotArq -and -not $temLoja) { continue }
    Escrever ''
    Escrever ((T '--- Tirando de {0}' '--- Removing from {0}') -f $base) Cyan
    if ($anotArq) {
        foreach ($l in Get-Content -LiteralPath $anotArq) {
            if ($l -match '^\s*;' -or $l -notmatch '=') { continue }
            $k, $v = $l -split '=', 2
            $a[$k.Trim()] = $v
        }
    } else {
        Escrever (T 'Sem a anotacao do instalador: tiro so o AUTOVice e o Odometro.' 'No installer note found: removing only AUTOVice and Odometro.') Yellow
    }
    if ($a['pasta_vicehook']) {
        $vhDir = if ([IO.Path]::IsPathRooted($a['pasta_vicehook'])) { $a['pasta_vicehook'] } else { Join-Path $base $a['pasta_vicehook'] }
    } elseif (Test-Path -LiteralPath (Join-Path $mods 'ViceHook.dll')) { $vhDir = $mods } else { $vhDir = Join-Path $base 'vicehook' }
    $script:bk = if ($a['backup']) { Join-Path $base $a['backup'] } else { $null }
    if ($a.ContainsKey('web_antes') -and $null -eq $webAntesGeral) { $webAntesGeral = $a['web_antes'] }
    if ($a['variaveis'] -eq '0') { $variaveisGeral = $false }

    # plugins e loja
    foreach ($n in 'Concessionaria.asi', 'Odometro.asi') { Tirar (Join-Path $vhDir $n) $n }
    $loja = Join-Path $base 'concessionaria'
    if (Test-Path -LiteralPath $loja) { Remove-Item -Recurse -Force -LiteralPath $loja; Escrever ("${sRemovido}: " + (T 'pasta concessionaria\ (loja e fotos)' 'concessionaria\ folder (store and photos)')) }

    # celular: tira o app do larp_phone_web.txt; o antigo volta; se foi o pacote que pos, sai so se nenhum outro app usa
    $sobram = @(Desligar-Celular $mods) + $outrosApps | Select-Object -Unique
    if (-not (Devolver 'mods\larp_phone_web.dll' $null)) {
        if ($a['celular_existia'] -eq '0') {
            if (@($sobram).Count) { Escrever ((T 'Celular mantido (outros apps usam: {0})' 'Phone mod kept (other apps use it: {0})') -f (@($sobram) -join ', ')) }
            else { Tirar (Join-Path $mods 'larp_phone_web.dll') 'mods\larp_phone_web.dll' }
        }
    }
    if ($a['celular_extra']) {
        Desligar-Celular $a['celular_extra'] | Out-Null
        Devolver 'extra\larp_phone_web.dll' (Join-Path $a['celular_extra'] 'larp_phone_web.dll') | Out-Null
    }

    # ViceHook e carregador: so se foi o pacote que pos e nenhum outro plugin usa
    $outros = @(Get-ChildItem -LiteralPath $vhDir -Filter '*.asi' -ErrorAction SilentlyContinue)
    if ($outros.Count -gt 0) {
        Escrever ((T 'ViceHook mantido (outros plugins usam: {0})' 'ViceHook kept (other plugins use it: {0})') -f (($outros | ForEach-Object Name) -join ', '))
    } else {
        if ($a['vicehook_instalado'] -eq '1') { Tirar (Join-Path $vhDir 'ViceHook.dll') 'ViceHook.dll' }
        if (-not (Devolver 'mods\carrega-vicehook.dll' $null)) {
            if ($a['carregador_instalado'] -eq '1') { Tirar (Join-Path $mods 'carrega-vicehook.dll') 'mods\carrega-vicehook.dll' }
        }
    }
    foreach ($c in 'autovice-instalacao.txt', 'vicehook\Concessionaria\instalacao.txt', 'mods\Concessionaria\instalacao.txt') {
        $f = Join-Path $base $c
        if (Test-Path -LiteralPath $f) { Remove-Item -Force -LiteralPath $f }
    }
    Escrever ((T 'As compras ficaram em {0} e a quilometragem em {1} (apague as pastas se quiser zerar).' 'Purchases stay in {0} and mileage in {1} (delete the folders to reset).') -f (Join-Path $vhDir 'Concessionaria'), (Join-Path $vhDir 'Odometro')) Green
    $feitos++
}

# variaveis: tira a concessionaria da lista; o resto fica como estava
if (-not $SemVariaveis -and $variaveisGeral -and $feitos) {
    if ($outrosApps.Count) {
        [Environment]::SetEnvironmentVariable('LARP_PHONE_APPS', ($outrosApps -join ','), 'User')
    } else {
        [Environment]::SetEnvironmentVariable('LARP_PHONE_APPS', $null, 'User')
        if ($webAntesGeral -eq '<nada>') { [Environment]::SetEnvironmentVariable('LARP_PHONE_WEB', $null, 'User') }
    }
    Escrever (T 'Variaveis do celular arrumadas.' 'Phone environment variables cleaned up.')
}

Escrever ''
if ($feitos) { Escrever (T 'AUTOVice desinstalado.' 'AUTOVice uninstalled.') Green }
else { Escrever (T 'Nao achei o AUTOVice instalado.' 'AUTOVice was not found.') Yellow }
