# Keep the same browser origin across launches so IndexedDB saves remain readable.
param([int]$Port=8765,[switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
if ($Port -eq 0) {
    $probe=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
    $probe.Start()
    $Port=$probe.LocalEndpoint.Port
    $probe.Stop()
}
$url="http://127.0.0.1:$Port/"
$server=[Net.HttpListener]::new()
$server.Prefixes.Add($url)
$assets=@{
    'index.html'='text/html; charset=utf-8'
    'Horizon.png'='image/png'
    'Build/Web.loader.js'='application/javascript'
    'Build/Web.data.unityweb'='application/octet-stream'
    'Build/Web.framework.js.unityweb'='application/javascript'
    'Build/Web.wasm.unityweb'='application/wasm'
    'StreamingAssets/impact.json'='application/json'
    'StreamingAssets/rules.json'='application/json'
    'StreamingAssets/equipment.json'='application/json'
    'StreamingAssets/progression.json'='application/json'
    'StreamingAssets/world.json'='application/json'
    'StreamingAssets/encounters.json'='application/json'
    'StreamingAssets/heroes.json'='application/json'
    'StreamingAssets/foley.json'='application/json'
}
try {
    try { $server.Start() }
    catch [System.Net.HttpListenerException] {
        throw "Cannot start the game at $url Close any previous game server using this port and try again. $($_.Exception.Message)"
    }
    Write-Host "Project Ashened Tower is running at $url"
    Write-Host 'Keep this window open during play. Close it to stop the game server.'
    if (!$NoBrowser) { Start-Process -FilePath $url -WindowStyle Normal }
    while ($server.IsListening) {
        $context=$server.GetContext()
        $request=$context.Request
        $response=$context.Response
        try {
            if ($request.HttpMethod -notin 'GET','HEAD') { $response.StatusCode=405; continue }
            $key=$request.Url.AbsolutePath.Substring(1)
            if (!$key) { $key='index.html' }
            # Do not reuse the previous player's loader or WebAssembly on port 8765.
            $response.Headers['Cache-Control']='no-store'
            $type=$assets[$key]
            if ($key -cmatch '^StreamingAssets/Foley/user-[0-9a-f]{32}\.wav$') { $type='audio/wav' }
            if ($key -cmatch '^StreamingAssets/[\w-]+\.json$') { $type='application/json' }
            if ($key -cmatch '^StreamingAssets/Painted/[\w-]+\.pack$') { $type='application/octet-stream' }
            if (!$type) { $response.StatusCode=404; continue }
            $path=$PSScriptRoot
            foreach ($part in $key.Split('/')) {
                $path=Join-Path $path $part
                if (!(Test-Path -LiteralPath $path) -or
                    (Get-Item -LiteralPath $path).Attributes -band [IO.FileAttributes]::ReparsePoint) { $path=$null; break }
            }
            if (!$path) { $response.StatusCode=404; continue }
            $response.ContentType=$type
            if ($key.EndsWith('.unityweb')) { $response.Headers['Content-Encoding']='gzip' }
            $inputFile=[IO.File]::OpenRead($path)
            try {
                $response.ContentLength64=$inputFile.Length
                if ($request.HttpMethod -eq 'GET') { $inputFile.CopyTo($response.OutputStream) }
            } finally { $inputFile.Dispose() }
        } catch [System.Net.HttpListenerException] { continue }
          catch [System.IO.IOException] { continue }
        finally { $response.Close() }
    }
} finally { $server.Close() }
