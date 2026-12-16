# Minimal static web server for the CE Express API samples (built-in PowerShell, nothing to install).
# Serves the folder this script is in. Usage: double-click CLICK_ME_TO_START.bat, or: CLICK_ME_TO_START.bat -Port 8090
param([int]$Port = 8080)

$root = [IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path))
$sep = [IO.Path]::DirectorySeparatorChar
$types = @{
  '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.css' = 'text/css'; '.json' = 'application/json'
  '.wasm' = 'application/wasm'; '.woff2' = 'font/woff2'; '.woff' = 'font/woff'; '.ttf' = 'font/ttf'
  '.svg' = 'image/svg+xml'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.gif' = 'image/gif'; '.pbf' = 'application/x-protobuf'
}

# The samples: every subfolder with an index.html, named by the page's <title>
function Get-Samples {
  Get-ChildItem -LiteralPath $root -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'index.html') } | ForEach-Object {
    $title = [regex]::Match([IO.File]::ReadAllText((Join-Path $_.FullName 'index.html')), '<title>([^<|]+)').Groups[1].Value.Trim()
    [pscustomobject]@{ Folder = $_.Name; Title = $(if ($title) { $title } else { $_.Name }) }
  }
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try {
  $listener.Start()
} catch {
  Write-Host "Could not start on port $Port (is it already in use?). Try another port: CLICK_ME_TO_START.bat -Port 8090"
  exit 1
}

$url = "http://localhost:$Port/"
Write-Host ""
Write-Host "CE Express API samples are running at:"
Write-Host ""
Write-Host "  $url" -ForegroundColor Green
foreach ($sample in Get-Samples) { Write-Host ("  {0}{1}/   ({2})" -f $url, $sample.Folder, $sample.Title) }
Write-Host ""
Write-Host "Ctrl+click a link to open it. The address is also copied to the clipboard."
Write-Host "Close this window to stop the server."
try { Set-Clipboard -Value $url } catch { }
if ($IsWindows -ne $false) { Start-Process $url }

while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $res = $ctx.Response
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    $file = [IO.Path]::GetFullPath((Join-Path $root $rel))
    if (Test-Path -LiteralPath $file -PathType Container) {
      if (-not $rel.EndsWith('/') -and $rel -ne '') {   # folder without trailing slash: redirect so relative links work
        $res.Redirect("/$rel/"); continue
      }
      $file = Join-Path $file 'index.html'
      if ($rel -eq '' -and -not (Test-Path -LiteralPath $file)) {
        # Start page: a list of the samples (online, the README is the start page)
        $links = (Get-Samples | ForEach-Object { "<li><a href=""$($_.Folder)/"">$($_.Title)</a></li>" }) -join "`n"
        $bytes = [Text.Encoding]::UTF8.GetBytes("<!doctype html><meta charset=""utf-8""><title>CE Express API samples</title><body style=""font-family:sans-serif;margin:2em""><h1>CE Express API samples</h1><ul>`n$links`n</ul></body>")
        $res.ContentType = $types['.html']
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
        continue
      }
    }
    if ($file.StartsWith($root + $sep) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($file)
      $type = $types[[IO.Path]::GetExtension($file).ToLower()]
      $res.ContentType = if ($type) { $type } else { 'application/octet-stream' }
      $res.Headers.Add('Cache-Control', 'no-store') # edits to the samples show up on reload
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
    }
  } catch {
    # client closed the connection early, ignore
  } finally {
    $res.Close()
  }
}
