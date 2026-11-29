# Entrypoint for the current V2 Android publisher. The default operation is plan.
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ReleaseArguments
)

$ErrorActionPreference = 'Stop'
$python = Get-Command python -CommandType Application | Select-Object -First 1
$publisher = Join-Path $PSScriptRoot 'release_v2_android.py'
& $python.Source -B $publisher @ReleaseArguments
exit $LASTEXITCODE
