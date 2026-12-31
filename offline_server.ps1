param(
    [int]$Port = 8787
)

$ErrorActionPreference = "Stop"
$BaseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PhotoDir = Join-Path $BaseDir "saved_photos"
if (-not (Test-Path $PhotoDir)) {
    New-Item -ItemType Directory -Path $PhotoDir | Out-Null
}

function Get-LanIp {
    try {
        $ips = [System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) |
            Where-Object { $_.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and -not $_.IPAddressToString.StartsWith("127.") -and -not $_.IPAddressToString.StartsWith("169.254.") }
        if ($ips -and $ips.Count -gt 0) { return $ips[0].IPAddressToString }
    } catch {}
    return "127.0.0.1"
}

$MimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".htm"  = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".svg"  = "image/svg+xml"
    ".webp" = "image/webp"
    ".ico"  = "image/x-icon"
    ".woff" = "font/woff"
    ".woff2"= "font/woff2"
    ".ttf"  = "font/ttf"
    ".mp3"  = "audio/mpeg"
    ".mp4"  = "video/mp4"
}

$listener = New-Object System.Net.HttpListener
$lanIp = Get-LanIp

try {
    $listener.Prefixes.Add("http://+:$Port/")
    $listener.Start()
} catch {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://127.0.0.1:$Port/")
    $listener.Start()
    $lanIp = "127.0.0.1"
}

Write-Host "=========================================="
Write-Host "  WINTER Bday Desktop Offline Server Ready"
Write-Host "  Local URL: http://127.0.0.1:$Port/"
Write-Host "  LAN URL:   http://${lanIp}:$Port/"
Write-Host "  Keep this window open while using the site."
Write-Host "=========================================="

Start-Process "http://127.0.0.1:$Port/"

while ($listener.IsListening) {
    try {
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $res = $ctx.Response

        $res.Headers.Add("Access-Control-Allow-Origin", "*")
        $res.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $res.Headers.Add("Access-Control-Allow-Headers", "Content-Type")

        if ($req.HttpMethod -eq "OPTIONS") {
            $res.StatusCode = 204
            $res.Close()
            continue
        }

        $urlPath = $req.Url.AbsolutePath.TrimEnd("/")

        if ($urlPath -eq "/.netlify/functions/photo") {
            if ($req.HttpMethod -eq "POST") {
                $ms = New-Object System.IO.MemoryStream
                $req.InputStream.CopyTo($ms)
                $bytes = $ms.ToArray()
                $ms.Dispose()

                $photoId = ([guid]::NewGuid().ToString("N")).Substring(0, 12)
                $outPath = Join-Path $PhotoDir "$photoId.jpg"
                [System.IO.File]::WriteAllBytes($outPath, $bytes)

                $photoUrl = "http://${lanIp}:$Port/.netlify/functions/photo?id=$photoId"
                $json = "{`"id`":`"$photoId`",`"url`":`"$photoUrl`"}"
                $buf = [System.Text.Encoding]::UTF8.GetBytes($json)
                $res.StatusCode = 200
                $res.ContentType = "application/json; charset=utf-8"
                $res.ContentLength64 = $buf.Length
                $res.OutputStream.Write($buf, 0, $buf.Length)
                $res.Close()
                continue
            }
            if ($req.HttpMethod -eq "GET") {
                $photoId = $req.QueryString["id"]
                $dl = $req.QueryString["dl"]
                if (-not $photoId -or $photoId -notmatch "^[0-9a-f]+$") {
                    $res.StatusCode = 400
                    $res.Close()
                    continue
                }
                $imgPath = Join-Path $PhotoDir "$photoId.jpg"
                if (-not (Test-Path $imgPath)) {
                    $res.StatusCode = 404
                    $res.Close()
                    continue
                }
                if ($dl -eq "1") {
                    $data = [System.IO.File]::ReadAllBytes($imgPath)
                    $res.StatusCode = 200
                    $res.ContentType = "image/jpeg"
                    $res.AddHeader("Content-Disposition", "attachment; filename=`"happy-winter-day-$photoId.jpg`"")
                    $res.ContentLength64 = $data.Length
                    $res.OutputStream.Write($data, 0, $data.Length)
                    $res.Close()
                    continue
                }
                $html = "<!doctype html><html lang=`"zh-Hant`"><head><meta charset=`"utf-8`"><meta name=`"viewport`" content=`"width=device-width,initial-scale=1`"><title>Happy Winter Day Photo</title><style>body{margin:0;padding:20px;background:#1a1917;color:#f5f0e6;font-family:sans-serif;text-align:center}img{max-width:100%;height:auto;border-radius:8px}a.btn{display:inline-block;margin-top:12px;padding:12px 24px;background:#c84b31;color:#fff;text-decoration:none;border-radius:999px;font-weight:700}</style></head><body><div>長按下方照片即可儲存，或點擊按鈕下載</div><br><img src=`"/.netlify/functions/photo?id=$photoId&dl=1`"><div><a class=`"btn`" href=`"/.netlify/functions/photo?id=$photoId&dl=1`" download=`"happy-winter-day-$photoId.jpg`">下載照片</a></div></body></html>"
                $buf = [System.Text.Encoding]::UTF8.GetBytes($html)
                $res.StatusCode = 200
                $res.ContentType = "text/html; charset=utf-8"
                $res.ContentLength64 = $buf.Length
                $res.OutputStream.Write($buf, 0, $buf.Length)
                $res.Close()
                continue
            }
        }

        $rel = [System.Uri]::UnescapeDataString($req.Url.AbsolutePath.TrimStart("/"))
        if ([string]::IsNullOrEmpty($rel)) { $rel = "index.html" }
        $fullPath = [System.IO.Path]::GetFullPath((Join-Path $BaseDir ($rel -replace "/", "\")))
        if (-not $fullPath.StartsWith($BaseDir, [System.StringComparison]::OrdinalIgnoreCase)) {
            $res.StatusCode = 403
            $res.Close()
            continue
        }
        if (Test-Path $fullPath -PathType Container) {
            $fullPath = Join-Path $fullPath "index.html"
        }
        if (-not (Test-Path $fullPath -PathType Leaf)) {
            $res.StatusCode = 404
            $res.Close()
            continue
        }

        $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
        $res.ContentType = if ($MimeTypes.ContainsKey($ext)) { $MimeTypes[$ext] } else { "application/octet-stream" }
        $fileBytes = [System.IO.File]::ReadAllBytes($fullPath)
        $res.StatusCode = 200
        $res.ContentLength64 = $fileBytes.Length
        $res.OutputStream.Write($fileBytes, 0, $fileBytes.Length)
        $res.Close()
    } catch {
        try { $res.Close() } catch {}
    }
}
