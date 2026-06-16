param(
  [ValidateSet('raw','docker','kubernetes','k3s','rke2')]
  [string]$Method = 'docker',

  [ValidateSet('kea','dnsmasq','isc-dhcp','opendhcpserver','freeradius-dhcp')]
  [string]$DhcpServer = 'kea',

  [string]$NodeName = 'kea1',
  [string]$ConfigDir = "rendered\kea1",
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

Write-Host "LeaseForge PowerShell installer"
Write-Host "Method: $Method  DHCP server: $DhcpServer  Node: $NodeName"

if ($IsWindows -and $Method -eq 'raw' -and $DhcpServer -eq 'kea') {
  Write-Error "ISC Kea raw install is not available on Windows. Use Docker/WSL2/remote Linux/FreeBSD, or choose opendhcpserver."
}

if ($Method -eq 'docker') {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker was not found. Install Docker Desktop or Docker Engine first."
  }
  $env:LEASEFORGE_NODE = $NodeName
  $env:LEASEFORGE_CONFIG_DIR = (Resolve-Path $ConfigDir).Path
  $cmd = "docker compose -f deploy/docker/compose.node.yml up -d"
  if ($DryRun) { Write-Host "[dry-run] $cmd" } else { Invoke-Expression $cmd }
  return
}

if ($Method -in @('kubernetes','k3s','rke2')) {
  if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Error "kubectl was not found."
  }
  $cmd = "kubectl apply -k deploy/kubernetes/base"
  if ($DryRun) { Write-Host "[dry-run] $cmd" } else { Invoke-Expression $cmd }
  return
}

if ($Method -eq 'raw' -and $DhcpServer -eq 'opendhcpserver') {
  Write-Host "OpenDHCPServer Windows/Linux raw profile is included as documentation and provider metadata."
  Write-Host "Review docs/providers/opendhcpserver.md before installing into production."
  return
}

Write-Host "For raw Linux/BSD/macOS installation, run scripts/install_raw.sh from a POSIX shell."
