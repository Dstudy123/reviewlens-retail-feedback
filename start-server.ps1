$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $PSScriptRoot).Path
$rootPrefix = $root.TrimEnd('\') + '\'
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 8000)

try {
    $listener.Start()
    Write-Host "ReviewLens server is running at http://localhost:8000"
    Write-Host 'Keep this window open. Press Ctrl+C to stop.'

    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $reader = [System.IO.StreamReader]::new($stream, [System.Text.Encoding]::ASCII, $false, 1024, $true)
            $requestLine = $reader.ReadLine()
            if ([string]::IsNullOrWhiteSpace($requestLine)) { continue }

            $requestParts = $requestLine.Split(' ')
            $method = $requestParts[0]
            $path = if ($requestParts.Length -gt 1) { $requestParts[1].Split('?')[0] } else { '/' }
            while ($true) {
                $headerLine = $reader.ReadLine()
                if ([string]::IsNullOrEmpty($headerLine)) { break }
            }

            if ($method -ne 'GET' -and $method -ne 'HEAD') {
                $status = '405 Method Not Allowed'
                $body = [System.Text.Encoding]::UTF8.GetBytes('Method not allowed')
                $type = 'text/plain; charset=utf-8'
            } else {
                $relative = [System.Uri]::UnescapeDataString($path.TrimStart('/').Replace('/', '\'))
                if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
                $file = [System.IO.Path]::GetFullPath((Join-Path $root $relative))
                if (-not $file.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $file -PathType Leaf)) {
                    $status = '404 Not Found'
                    $body = [System.Text.Encoding]::UTF8.GetBytes('Not found')
                    $type = 'text/plain; charset=utf-8'
                } else {
                    $status = '200 OK'
                    $body = [System.IO.File]::ReadAllBytes($file)
                    $type = switch ([System.IO.Path]::GetExtension($file).ToLowerInvariant()) {
                        '.html' { 'text/html; charset=utf-8' }
                        '.js' { 'text/javascript; charset=utf-8' }
                        '.css' { 'text/css; charset=utf-8' }
                        '.csv' { 'text/csv; charset=utf-8' }
                        '.json' { 'application/json; charset=utf-8' }
                        default { 'application/octet-stream' }
                    }
                }
            }

            $length = if ($method -eq 'HEAD') { 0 } else { $body.Length }
            $responseHeader = "HTTP/1.1 $status`r`nContent-Type: $type`r`nContent-Length: $($body.Length)`r`nAccess-Control-Allow-Origin: *`r`nConnection: close`r`n`r`n"
            $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($responseHeader)
            $stream.Write($headerBytes, 0, $headerBytes.Length)
            if ($method -ne 'HEAD' -and $body.Length -gt 0) { $stream.Write($body, 0, $body.Length) }
            $stream.Flush()
        } catch {
            Write-Host "Could not serve request: $($_.Exception.Message)"
        } finally {
            $client.Dispose()
        }
    }
} finally {
    $listener.Stop()
}
