$ErrorActionPreference = "Stop"
$src = Join-Path $PSScriptRoot "ai-agent-module\module"
$out = Join-Path $PSScriptRoot "RuelzAgent_v1.8.0.zip"

if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$fs = [System.IO.File]::Open($out, [System.IO.FileMode]::Create)
$ar = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    $files = Get-ChildItem -LiteralPath $src -Recurse -File
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($src.Length + 1).Replace('\', '/')
        $e = $ar.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
        $es = $e.Open()
        $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
        $es.Write($bytes, 0, $bytes.Length)
        $es.Close()
        Write-Output ("+ " + $rel)
    }
} finally {
    $ar.Dispose()
    $fs.Close()
}
Write-Output ("ZIP OK: " + $out + " (" + [math]::Round((Get-Item -LiteralPath $out).Length / 1KB, 1) + " KB)")
