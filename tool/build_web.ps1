param([switch]$PackageExisting)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
$service = 'https://ljiugudlxckokjokgsag.supabase.co'
if (!$PackageExisting) {
    $client = @{}
    foreach ($line in Get-Content -LiteralPath '.env') {
        if ($line -match '^\s*(SUPABASE_URL|SUPABASE_PUBLISHABLE_KEY)\s*=\s*(\S+)\s*$') {
            $client[$Matches[1]]=$Matches[2]
        } elseif ($line -notmatch '^\s*(#.*)?$') {
            throw 'Only the two Flutter public settings are allowed in .env'
        }
    }
    if ($client.SUPABASE_URL -ne $service -or $client.SUPABASE_PUBLISHABLE_KEY -notmatch '^sb_publishable_[a-zA-Z0-9_-]+$') {
        throw 'Check the project URL and the publishable key'
    }
    flutter build web --release --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
    if ($LASTEXITCODE -ne 0) { throw 'Web build failed' }
}
$folder = (Resolve-Path -LiteralPath 'build/web').Path
$bundle=[IO.File]::ReadAllText((Join-Path $folder 'main.dart.js'))
if (!$bundle.Contains($service) -or !$bundle.Contains('sb_publishable_')) { throw 'Backend config missing in web bundle' }
foreach ($file in Get-ChildItem -Recurse -File -Force -LiteralPath $folder) {
    if ($file.Name -match '(^\.env|\.(pem|p12|jks|key|keystore)$)') { throw 'Unexpected private file in web build' }
    if ($file.Extension -in '.js','.json','.html','.txt','.yaml','.xml','.css','.svg') {
        if ([IO.File]::ReadAllText($file.FullName) -match '(sb_secret_[A-Za-z0-9_-]+|sbp_[a-f0-9]{36,}|gsk_[A-Za-z0-9]{20,}|BEGIN [A-Z ]*PRIVATE KEY|SMTP_PASS=)') {
            throw 'Possible secret in web bundle'
        }
    }
}
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$dest = Join-Path (Get-Location) 'build/skillbridge-web.zip'
$temp = "$dest.$([guid]::NewGuid()).tmp"
$zip=[IO.Compression.ZipFile]::Open($temp,[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($file in Get-ChildItem -Recurse -File -Force -LiteralPath $folder) {
        if ($file.Extension -eq '.map' -or $file.Name -eq '.last_build_id') { continue }
        $entry=$file.FullName.Substring($folder.Length+1).Replace('\','/')
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$file.FullName,$entry) | Out-Null
    }
} finally { $zip.Dispose() }
Move-Item -LiteralPath $temp -Destination $dest -Force
Write-Output "Built $dest. Run check_release.ps1 before public rollout."
