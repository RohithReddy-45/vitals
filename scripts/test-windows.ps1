# Installs the Windows download from a folder of release files, served on this machine, then
# updates it and removes it. Run by CI; needs Python for the little web server.
param([Parameter(Mandatory)][string]$Release)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$release = (Resolve-Path $Release).Path
function Expect([bool]$ok, [string]$what) { if (-not $ok) { throw "failed: $what" }; Write-Host "ok: $what" }

Copy-Item "$repo\install.ps1" "$release\install.ps1"
'{"tag_name": "v99.0.0"}' | Set-Content "$release\newer.json"
$server = Start-Process python -ArgumentList '-m', 'http.server', '8000', '--bind', '127.0.0.1', '--directory', $release -PassThru -WindowStyle Hidden
Start-Sleep 3
try {
    $env:VITALS_BASE_URL = 'http://127.0.0.1:8000'
    $exe = "$env:LOCALAPPDATA\Programs\vitals\vitals.exe"

    & "$repo\install.ps1"
    Expect (Test-Path $exe) 'installed to the default folder'
    $path = (Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    Expect (($path -split ';') -contains (Split-Path $exe)) 'added to the user PATH'

    foreach ($tab in 1, 2, 3, 4, 6, 7, 8) { & $exe --dump $tab --size 130x34; Expect ($LASTEXITCODE -eq 0) "panel $tab prints" }
    & $exe --dump 5 --size 130x34 $repo; Expect ($LASTEXITCODE -eq 0) 'Space prints'
    & $exe --dump 9 --size 130x34 $repo; Expect ($LASTEXITCODE -eq 0) 'node_modules prints'

    # The kernel answers for protected processes too, and disks report their traffic.
    $procs = & $exe --dump 7 --size 160x50 --plain | Out-String
    $system = ($procs -split "`n" | Where-Object { $_ -match '\sSystem\s' } | Select-Object -First 1)
    Write-Host $system
    Expect ($system -match '[0-9.]+ (KiB|MiB|GiB)') 'the System process has a memory figure'
    Expect ($procs -match '\srunneradm') 'processes show their owner'
    $disks = & $exe --dump 4 --size 130x34 --plain | Out-String
    Write-Host $disks
    Expect ($disks -match 'disk0' -and $disks -notmatch 'not available') 'disks report rates'

    # The real GitHub: this build is at least as new as the latest release.
    $said = & $exe update | Out-String
    Write-Host $said
    Expect ($LASTEXITCODE -eq 0 -and $said -match 'up to date') 'update asks GitHub and finds nothing newer'

    # A pretend newer release. The program replaces itself while it is running.
    $env:VITALS_API_URL = 'http://127.0.0.1:8000/newer.json'
    $env:VITALS_RAW_URL = 'http://127.0.0.1:8000/install.ps1'
    $said = & $exe update *>&1 | Out-String
    Write-Host $said
    Expect ($LASTEXITCODE -eq 0 -and $said -match 'to 99\.0\.0') 'update finds the newer release'
    Expect ($said -match 'installed vitals' -and (Test-Path $exe)) 'update replaced the running program'
    & $exe --version; Expect ($LASTEXITCODE -eq 0) 'the new copy runs'

    # A download that does not match its checksum changes nothing.
    Add-Content "$release\vitals-windows-x64.zip" 'junk'
    $hash = (Get-FileHash $exe).Hash
    # Windows PowerShell turns redirected error output into its own failure under 'Stop'.
    $ErrorActionPreference = 'Continue'
    $said = & $exe update *>&1 | Out-String
    $ErrorActionPreference = 'Stop'
    Write-Host $said
    Expect ($LASTEXITCODE -ne 0 -and (Get-FileHash $exe).Hash -eq $hash) 'a tampered download is refused'

    & "$repo\uninstall.ps1"
    Expect (-not (Test-Path $exe)) 'uninstalled'
    $path = (Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    Expect (($path -split ';') -notcontains (Split-Path $exe)) 'removed from the user PATH'
}
finally { Stop-Process -Id $server.Id -Force }

# The last command checked was one meant to fail; its exit status is not the verdict.
exit 0
