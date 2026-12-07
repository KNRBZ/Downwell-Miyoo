$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Parts = Join-Path $Root "v38_parts"
$Out = Join-Path $Root "BUILD_DOWNWELL_V38_BOOTSTRAP.ps1"

$names = 0..5 | ForEach-Object { "chunk_{0:D2}.txt" -f $_ }
$text = foreach ($name in $names) {
    $path = Join-Path $Parts $name
    if (-not (Test-Path $path)) {
        throw "Missing V38 source part: $path"
    }
    ([IO.File]::ReadAllText($path)).TrimEnd("`r", "`n")
}

$joined = ($text -join "`n") + "`n"
[IO.File]::WriteAllText($Out, $joined, [Text.UTF8Encoding]::new($false))

$expected = "c42829bfda88e087a15ac214315091802e661e76adceec8e9b442dc018b88f22"
$actual = (Get-FileHash $Out -Algorithm SHA256).Hash.ToLowerInvariant()

$lineCount = ([IO.File]::ReadAllLines($Out)).Count
if ($lineCount -ne 1462) {
    throw "V38 reconstruction line count mismatch. Expected 1462, got $lineCount"
}

if ($actual -ne $expected) {
    throw "V38 reconstruction hash mismatch. Expected $expected, got $actual"
}

Write-Host "V38 builder reconstructed successfully."
Write-Host "File:   $Out"
Write-Host "Lines:  $lineCount"
Write-Host "SHA256: $actual"
