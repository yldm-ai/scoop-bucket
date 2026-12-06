param(
    [string]$CacheDirectory = (Join-Path ([IO.Path]::GetTempPath()) 'dr-scoop-validation'),
    [string]$SchemaPath
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
New-Item -ItemType Directory -Path $CacheDirectory -Force | Out-Null
if (!$SchemaPath) {
    $SchemaPath = Join-Path $CacheDirectory 'schema.json'
    Invoke-WebRequest 'https://raw.githubusercontent.com/ScoopInstaller/Scoop/master/schema.json' -OutFile $SchemaPath
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
foreach ($file in Get-ChildItem "$PSScriptRoot/../bucket/*.json") {
    $json = Get-Content -LiteralPath $file.FullName -Raw
    if (!(Test-Json -Json $json -SchemaFile $SchemaPath)) { throw "Invalid manifest: $($file.Name)" }
    $manifest = $json | ConvertFrom-Json
    $arch = $manifest.architecture.'64bit'
    $update = $manifest.autoupdate.architecture.'64bit'
    if ($update.url.Replace('$version', $manifest.version) -ne $arch.url) { throw "Autoupdate URL mismatch: $($file.Name)" }
    $cache = Join-Path $CacheDirectory "$($file.BaseName)/$($manifest.version)"
    New-Item -ItemType Directory -Path $cache -Force | Out-Null
    $zip = Join-Path $cache ([Uri]$arch.url).Segments[-1]
    if (!(Test-Path -LiteralPath $zip)) { Invoke-WebRequest $arch.url -OutFile $zip }
    $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $arch.hash) { throw "SHA256 mismatch: $($file.Name)" }
    if ($update.hash.url) {
        $sumsUrl = $update.hash.url.Replace('$version', $manifest.version)
        $sums = (Invoke-WebRequest $sumsUrl).Content
        if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }
        $asset = [regex]::Escape([IO.Path]::GetFileName($zip))
        if ($sums -notmatch "(?im)^$hash\s+\*?$asset\s*$") { throw "Release checksum mismatch: $($file.Name)" }
    }
    if ([IO.Path]::GetExtension($zip) -eq '.exe') {
        # Direct release executables are installed without archive extraction.
        $bytes = [IO.File]::ReadAllBytes($zip)
        if ($bytes.Length -lt 64 -or $bytes[0] -ne 0x4d -or $bytes[1] -ne 0x5a) { throw "Invalid Windows executable: $($file.Name)" }
        $pe = [BitConverter]::ToInt32($bytes, 60)
        if ($pe -lt 0 -or $pe + 6 -gt $bytes.Length -or [BitConverter]::ToUInt32($bytes, $pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes, $pe + 4) -ne 0x8664) { throw "Expected x64 PE executable: $($file.Name)" }
        foreach ($path in @($manifest.bin) + @($manifest.shortcuts | ForEach-Object { $_[0] })) {
            if ($path -ne [IO.Path]::GetFileName($zip)) { throw "Executable filename mismatch: $path" }
        }
        Write-Host "PASS $($file.BaseName) $($manifest.version): schema, update URL, SHA256 and x64 executable"
        continue
    }
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $prefix = if ($arch.extract_dir) { $arch.extract_dir + '/' } else { '' }
        foreach ($path in @($manifest.bin) + @($manifest.shortcuts | ForEach-Object { $_[0] })) {
            if (!$archive.GetEntry($prefix + $path)) { throw "Missing archive entry: $prefix$path" }
        }
        if ($file.BaseName -like 'dr-*') {
            if (!($archive.Entries.FullName | Where-Object { $_.StartsWith($prefix + 'web/') })) { throw "Missing web assets: $($file.Name)" }
            if (!($archive.Entries.FullName | Where-Object { $_.StartsWith($prefix + 'licenses/') })) { throw "Missing licenses: $($file.Name)" }
        }
        if ($file.BaseName -eq 'ndx' -and !$archive.GetEntry('LICENSE')) { throw 'Missing Ndx license' }
    } finally { $archive.Dispose() }
    Write-Host "PASS $($file.BaseName) $($manifest.version): schema, update URL, SHA256 and payload"
}
