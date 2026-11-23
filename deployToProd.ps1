#Requires -Version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-CleanWorkTree {
    $status = & $git -C $DeployPath status --porcelain --untracked-files=all --ignore-submodules=none
    if ($LASTEXITCODE -ne 0) {
        throw "Impossible de vérifier l'état Git du dépôt de production."
    }
    if ($status) {
        throw "Le dépôt de production contient des modifications ou des fichiers non suivis. Déploiement refusé.`n$($status -join "`n")"
    }
}

$configPath = Join-Path $PSScriptRoot 'deploy.config.ps1'
if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
    throw "Fichier de configuration introuvable ($configPath). Consultez le README."
}

$DeployPath = $null
. $configPath
if ([string]::IsNullOrWhiteSpace($DeployPath)) {
    throw 'Renseignez $DeployPath dans deploy.config.ps1.'
}
if (-not (Test-Path -LiteralPath $DeployPath -PathType Container) -or
    -not (Test-Path -LiteralPath (Join-Path $DeployPath '.git'))) {
    throw "Le chemin de production est inaccessible ou ne correspond pas à la racine d'un dépôt Git ($DeployPath)."
}

$git = (Get-Command git -CommandType Application).Source
Assert-CleanWorkTree

Write-Host "Dépôt de production : $DeployPath"
Write-Host 'Pour le moment, ce script déploie uniquement le dépôt Lora. Les deux autres dépôts, Codec-Report-Batch-Python et Codec-Report-Standard-Python, ne sont pas déployés.'
if ((Read-Host 'Confirmer le déploiement ? [o/N]') -notin 'o', 'oui') {
    Write-Host 'Déploiement annulé.'
    return
}

Assert-CleanWorkTree
& $git -C $DeployPath pull --ff-only --no-rebase --no-recurse-submodules
if ($LASTEXITCODE -ne 0) {
    throw 'Échec du git pull en production.'
}
Write-Host 'Dépôt Lora à jour.'
