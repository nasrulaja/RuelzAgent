$ErrorActionPreference = "Stop"

$owner   = "nasrulaja"
$repo    = "RuelzAgent"
$tag     = "v1.8.0"
$zipPath = Join-Path $PSScriptRoot "RuelzAgent_v1.8.0.zip"
$assetName = "RuelzAgent_v1.8.0.zip"

if (-not (Test-Path -LiteralPath $zipPath)) { throw "Zip tidak ditemukan: $zipPath" }

# --- Ambil token dari Git Credential Manager (tidak ditampilkan) ---
$gcm = "C:\Program Files\Git\mingw64\bin\git-credential-manager.exe"
if (-not (Test-Path $gcm)) { throw "GCM tidak ditemukan: $gcm" }

$credIn = "protocol=https`nhost=github.com`n`n"
$credOut = $credIn | & $gcm get 2>$null
$token = ($credOut | Where-Object { $_ -match '^password=' }) -replace '^password=', ''
if (-not $token) { throw "Token tidak didapat dari GCM" }

$headers = @{
    "Authorization"        = "Bearer $token"
    "Accept"               = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent"           = "RuelzAgent-release-script"
}

$apiBase = "https://api.github.com/repos/$owner/$repo"

# --- Cek apakah release untuk tag ini sudah ada ---
$existing = $null
try {
    $existing = Invoke-RestMethod -Uri "$apiBase/releases/tags/$tag" -Headers $headers -Method Get
} catch {
    $existing = $null
}

if ($existing) {
    Write-Output "Release sudah ada: $($existing.html_url) (id=$($existing.id))"
    $release = $existing
} else {
    $body = @{
        tag_name         = $tag
        target_commitish = "main"
        name             = "RuelzAgent v1.8.0"
        body             = "Rebrand penuh ke **RuelzAgent** (package ``com.ruelz.agent``).`n`n" +
                           "- Daemon Go (``agentd``, arm64) di-build ulang`n" +
                           "- APK pendamping di-build ulang (package ``com.ruelz.agent``, label RuelzAgent)`n" +
                           "- Module zip siap install via KernelSU / Magisk / APatch`n`n" +
                           "**Install:** unduh ``$assetName``, lalu pasang lewat Modules -> Install from storage, reboot.`n" +
                           "Setelah boot, tap notifikasi **RuelzAgent** untuk buka chat.`n`n" +
                           "Config: ``/data/adb/aiagent/config.json`` (isi ``api_key`` dulu)."
        draft            = $false
        prerelease       = $false
    } | ConvertTo-Json -Depth 5

    $release = Invoke-RestMethod -Uri "$apiBase/releases" -Headers $headers -Method Post -Body $body -ContentType "application/json"
    Write-Output "Release dibuat: $($release.html_url) (id=$($release.id))"
}

# --- Upload asset (skip jika sudah ada dengan nama sama) ---
$alreadyAsset = $release.assets | Where-Object { $_.name -eq $assetName }
if ($alreadyAsset) {
    Write-Output "Asset sudah ada: $($alreadyAsset.name) ($($alreadyAsset.size) bytes) -> $($alreadyAsset.browser_download_url)"
} else {
    $bytes = [System.IO.File]::ReadAllBytes($zipPath)
    $uploadUrl = "https://uploads.github.com/repos/$owner/$repo/releases/$($release.id)/assets?name=$assetName"
    $upHeaders = $headers.Clone()
    $upHeaders["Content-Type"] = "application/zip"

    $uploaded = Invoke-RestMethod -Uri $uploadUrl -Headers $upHeaders -Method Post -Body $bytes
    Write-Output "Asset diupload: $($uploaded.name) ($($uploaded.size) bytes) -> $($uploaded.browser_download_url)"
}

Write-Output "DONE: https://github.com/$owner/$repo/releases/tag/$tag"
