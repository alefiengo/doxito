$ErrorActionPreference = 'Stop'
# Installer messages follow the locale, with the Windows UI fallback; the
# application itself asks for its language on first start.
$installLocale = $env:LC_ALL
if (!$installLocale) { $installLocale = $env:LC_MESSAGES }
if (!$installLocale) { $installLocale = $env:LANG }
if (!$installLocale) { $installLocale = [Globalization.CultureInfo]::CurrentUICulture.Name }
$installSpanish = $installLocale.StartsWith('es', [StringComparison]::OrdinalIgnoreCase)
function Get-InstallMessage([string]$Spanish, [string]$English) {
    if ($script:installSpanish) { return $Spanish }
    return $English
}

$base = $env:DOXITO_INSTALL_BASE_URL
if (!$base) { $base = 'https://github.com/alefiengo/doxito/releases' }
$base = $base.TrimEnd('/')
# Same rules as install.sh and doxito update: no credentials in the URL, and
# plain HTTP only for this machine.
if ($base -match '^[A-Za-z][A-Za-z0-9+.-]*://[^/]*@') {
    throw (Get-InstallMessage 'La URL de descarga no debe incluir credenciales ni el carácter @.' 'The download URL must not include credentials or the @ character.')
}
$uri = [Uri]$base
if ($uri.UserInfo -or ($uri.Scheme -ne 'https' -and !($uri.Scheme -eq 'http' -and $uri.IsLoopback))) {
    throw (Get-InstallMessage 'La descarga requiere HTTPS o un servidor local.' 'Downloads require HTTPS or a local server.')
}
$version = $env:DOXITO_VERSION
if (!$version -or $version -eq 'latest') { $url = "$base/latest/download" }
elseif ($version -match '^[A-Za-z0-9._+-]+$' -and $version -notin '.', '..') { $url = "$base/download/$version" }
else { throw (Get-InstallMessage 'Versión no válida.' 'Invalid version.') }

$machine = $env:PROCESSOR_ARCHITEW6432
if (!$machine) { $machine = $env:PROCESSOR_ARCHITECTURE }
switch ($machine) {
    'AMD64' { $arch = 'amd64' }
    'ARM64' { $arch = 'arm64' }
    default { throw (Get-InstallMessage 'Arquitectura no compatible.' 'Unsupported architecture.') }
}
$asset = "doxito-windows-$arch.exe"
# GitHub redirects downloads to its asset host. Validate each hop before
# requesting it, including on Windows PowerShell 5.1. Like install.sh: one
# minute to connect and receive headers or between data, 15 minutes in all.
function Save-ReleaseAsset([Uri]$Source, [string]$Path, [long]$MaxBytes) {
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $tooSlow = Get-InstallMessage 'La descarga superó el tiempo máximo de 15 minutos.' 'The download exceeded the 15-minute limit.'
    for ($hop = 0; $hop -lt 10; $hop++) {
        if ($clock.Elapsed.TotalMinutes -ge 15) { throw $tooSlow }
        $request = [Net.HttpWebRequest]::Create($Source)
        $request.AllowAutoRedirect = $false
        $request.Timeout = 60000
        $request.ReadWriteTimeout = 60000
        $response = $request.GetResponse()
        try {
            if ([int]$response.StatusCode -in 301, 302, 303, 307, 308) {
                $next = [Uri]::new($Source, $response.Headers['Location'])
                if ($next.Scheme -ne 'https' -or $next.UserInfo) { throw (Get-InstallMessage 'La redirección requiere HTTPS.' 'Redirects require HTTPS.') }
                $Source = $next
                continue
            }
            if ([int]$response.StatusCode -ne 200) { throw (Get-InstallMessage 'No se pudo descargar el archivo.' 'Could not download the file.') }
            $sourceStream = $response.GetResponseStream()
            $fileStream = [IO.File]::Create($Path)
            try {
                $buffer = New-Object byte[] 65536
                [long]$total = 0
                while ($true) {
                    if ($clock.Elapsed.TotalMinutes -ge 15) { throw $tooSlow }
                    $remaining = $MaxBytes - $total
                    $count = [int][Math]::Min([long]$buffer.Length, $remaining + 1)
                    $read = $sourceStream.Read($buffer, 0, $count)
                    if ($read -eq 0) { break }
                    if ($read -gt $remaining) {
                        throw (Get-InstallMessage 'El archivo supera el límite de tamaño.' 'Downloaded file exceeds its size limit.')
                    }
                    $fileStream.Write($buffer, 0, $read)
                    $total += $read
                }
            }
            finally {
                $fileStream.Dispose()
                $sourceStream.Dispose()
            }
            return
        }
        finally { $response.Dispose() }
    }
    throw (Get-InstallMessage 'Demasiadas redirecciones durante la descarga.' 'Too many download redirects.')
}
$dir = Join-Path $env:LOCALAPPDATA 'Programs\doxito'
$null = New-Item -ItemType Directory -Force -Path $dir
$tmp = Join-Path $dir ('.doxito-install-' + [guid]::NewGuid())
$null = New-Item -ItemType Directory -Path $tmp
try {
    $sums = Join-Path $tmp 'checksums.txt'
    $file = Join-Path $tmp $asset
    Save-ReleaseAsset "$url/checksums.txt" $sums 1MB
    Save-ReleaseAsset "$url/$asset" $file 256MB
    $pattern = '^([0-9a-fA-F]{64})\s+\*?' + [regex]::Escape($asset) + '$'
    $expected = @(Get-Content -LiteralPath $sums | ForEach-Object { if ($_ -cmatch $pattern) { $Matches[1] } })
    if ($expected.Count -ne 1 -or (Get-Item $file).Length -eq 0 -or (Get-FileHash -Algorithm SHA256 $file).Hash -ne $expected[0]) {
        throw (Get-InstallMessage 'Falló la verificación SHA-256.' 'SHA-256 verification failed.')
    }
    $target = Join-Path $dir 'doxito.exe'
    if ([IO.File]::Exists($target)) {
        # A running image can be renamed but not deleted. Keep it outside $tmp.
        $old = "$target.old"
        [IO.File]::Delete($old)
        [IO.File]::Move($target, $old)
        try { [IO.File]::Move($file, $target) }
        catch {
            [IO.File]::Move($old, $target)
            throw
        }
        try { [IO.File]::Delete($old) } catch { }
    }
    else { [IO.File]::Move($file, $target) }
    Write-Output (Get-InstallMessage 'Doxito se instaló en %LOCALAPPDATA%\Programs\doxito.' 'Doxito was installed at %LOCALAPPDATA%\Programs\doxito.')
    if (($env:PATH -split ';') -notcontains $dir) { Write-Warning (Get-InstallMessage 'Añade %LOCALAPPDATA%\Programs\doxito a PATH para ejecutar doxito.' 'Add %LOCALAPPDATA%\Programs\doxito to PATH to run doxito.') }
}
finally {
    try { Remove-Item -Force -Recurse -LiteralPath $tmp } catch { }
}
