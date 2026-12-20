#Requires -Version 7.4
[CmdletBinding()]
param([string] $PackDirectory)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$catalog = Get-Item -LiteralPath (Join-Path $root 'catalog.json')
if ($catalog.Length -gt 1MB) { throw 'Catalog exceeds 1 MiB' }
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$json = [IO.File]::ReadAllText($catalog.FullName, $utf8)
$schema = Join-Path $root 'schemas/catalog-v1.schema.json'
if (!(Test-Json -Json $json -SchemaFile $schema)) { throw 'Invalid catalog schema' }
$items = ($json | ConvertFrom-Json -AsHashtable).companions
$used = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)

function Confirm-GalleryFile([string]$Path, [int]$Limit, [string]$Digest) {
    $file = Get-Item -LiteralPath $Path
    if ($file.Length -gt $Limit -or $file.Length -lt 1 -or
        (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ne $Digest) {
        throw "Invalid size or SHA-256 for $Path"
    }
    return $file
}

foreach ($item in $items) {
    $id = $item.id
    if (!$used.Add($id)) { throw "Duplicate ID $id" }
    $texts = @($item.name, $item.author, $item.description.en, $item.description.'zh-TW')
    $limits = @(128, 256, 1024, 1024)
    for ($i = 0; $i -lt $texts.Count; $i++) {
        if ([string]::IsNullOrWhiteSpace($texts[$i]) -or $utf8.GetByteCount($texts[$i]) -gt $limits[$i]) {
            throw "Invalid display text in $id"
        }
    }
    if ($item.builtin) { continue }
    if ($id -like 'builtin.*') { throw "Reserved ID $id" }
    foreach ($part in @($id, $item.release, $item.file, $item.preview.Split('/')[1])) {
        if ($part -match '^(aux|nul|prn|con|com[0-9]|lpt[0-9])(\.|$)' -or $part -match '[\r\n]') {
            throw "Invalid path component $part"
        }
    }
    $image = Confirm-GalleryFile (Join-Path $root $item.preview) 2MB $item.previewSha256
    $png = [IO.File]::ReadAllBytes($image.FullName)
    if ($png.Length -le 33 -or [Convert]::ToHexString($png, 0, 16) -ne '89504E470D0A1A0A0000000D49484452') {
        throw "Invalid PNG signature for $id"
    }
    foreach ($offset in 16, 20) {
        $dimension = [Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($png, $offset))
        if ($dimension -lt 1 -or $dimension -gt 512) { throw "Invalid PNG dimensions for $id" }
    }
    if (!$PackDirectory) { continue }
    $pack = Confirm-GalleryFile (Join-Path $PackDirectory $item.file) $item.size $item.sha256
    if ($pack.Length -ne $item.size) { throw "Incorrect pack size for $id" }
    $archive = [IO.Compression.ZipFile]::OpenRead($pack.FullName)
    try {
        $entry = $archive.GetEntry('manifest.json')
        if (!$entry -or $entry.Length -gt 1MB) { throw "Invalid manifest for $id" }
        $reader = [IO.StreamReader]::new($entry.Open(), $utf8)
        try { $manifest = $reader.ReadToEnd() | ConvertFrom-Json -AsHashtable }
        finally { $reader.Dispose() }
        foreach ($key in 'id', 'name', 'version', 'author', 'minAppVersion') {
            if ($manifest[$key] -cne $item[$key]) { throw "Manifest $key mismatch for $id" }
        }
        $role = if ($item.providers.Count -eq 2) { 'any' } else { $item.providers[0] }
        if ($manifest.role -cne $role -or $manifest.actions.Count -ne $item.actions -or
            $manifest.sounds.Count -ne $item.sounds) { throw "Provider, action or sound mismatch for $id" }
    } finally { $archive.Dispose() }
    "Verified $($item.file)"
}
"Verified $($items.Count) catalog entries"
