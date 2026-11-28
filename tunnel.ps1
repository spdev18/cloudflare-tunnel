# Tunnel a local port or URL and print the public link (also copied to the clipboard).
#   .\tunnel.ps1 3000
#   .\tunnel.ps1 http://localhost:5173
#   .\tunnel.ps1 stop
param([Parameter(Mandatory = $true)][string]$Target)
Set-Location $PSScriptRoot

if ($Target -eq 'stop') { docker stop cloudflare-tunnel | Out-Null; Write-Host 'Tunnel stopped.'; exit }

$lines = (Get-Content config\url.txt | Where-Object { $_ -match '^\s*#' }) + $Target
Set-Content config\url.txt $lines -Encoding ascii

docker compose --progress quiet up -d --build --force-recreate
Write-Host "Starting tunnel to $Target ..."
for ($i = 0; $i -lt 30; $i++) {
  Start-Sleep -Seconds 1
  $m = docker logs cloudflare-tunnel 2>&1 | Select-String -Pattern 'https://[a-z0-9-]+\.trycloudflare\.com' | Select-Object -Last 1
  if ($m) {
    $url = $m.Matches[0].Value
    Set-Clipboard $url
    Write-Host "`n  $url`n" -ForegroundColor Green
    Write-Host 'Copied to clipboard. Stop with: .\tunnel.ps1 stop  (or Stop in Docker Desktop)'
    exit
  }
}
Write-Host 'No link yet. Check: docker logs cloudflare-tunnel'
