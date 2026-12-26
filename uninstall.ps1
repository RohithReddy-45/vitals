# Removes what install.ps1 put on this machine.
#
#   irm https://raw.githubusercontent.com/RohithReddy-45/vitals/main/uninstall.ps1 | iex
#
# Your settings are kept. To remove them too, first:  $env:VITALS_PURGE = '1'
#
# $env:VITALS_BIN_DIR = 'C:\dir'   where the program was installed

function Uninstall-Vitals {
    $ErrorActionPreference = 'Stop'
    $bin = if ($env:VITALS_BIN_DIR) { $env:VITALS_BIN_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\vitals' }
    $exe = Join-Path $bin 'vitals.exe'
    $found = $false

    if (Test-Path $exe) {
        # Another program may share the name, so only remove one that is recognisably this one.
        if (-not (Select-String -Path $exe -SimpleMatch 'system monitor and disk space explorer' -Quiet)) {
            Write-Host "left $exe alone: it is a different program called vitals"
        }
        else {
            try { Remove-Item -Force $exe }
            catch { throw "vitals uninstall: could not remove $exe; close vitals and run this again" }
            Write-Host "removed $exe"
            $found = $true
        }
    }
    if (Test-Path "$exe.old") { Remove-Item -Force "$exe.old" -ErrorAction SilentlyContinue }

    if ($found -and -not $env:VITALS_BIN_DIR) {
        $key = Get-Item 'HKCU:\Environment'
        $path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        if (($path -split ';') -contains $bin) {
            $kept = ($path -split ';' | Where-Object { $_ -and $_ -ne $bin }) -join ';'
            Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value $kept -Type ExpandString
            Write-Host "removed $bin from your PATH"
        }
        # Only when empty: anything else in there is not ours to delete.
        if ((Test-Path $bin) -and -not (Get-ChildItem -Force $bin)) { Remove-Item -Force $bin }
    }

    $settings = Join-Path $env:APPDATA 'vitals'
    if ($env:VITALS_PURGE -eq '1') {
        if (Test-Path "$settings\config") { Remove-Item -Force "$settings\config"; Write-Host "removed $settings\config" }
        if ((Test-Path $settings) -and -not (Get-ChildItem -Force $settings)) { Remove-Item -Force $settings }
    }
    elseif (Test-Path "$settings\config") {
        Write-Host "kept your settings in $settings (set `$env:VITALS_PURGE = '1' to delete them)"
    }

    if ($found) { Write-Host 'vitals is uninstalled' }
    else { Write-Host 'nothing to remove; if you installed somewhere else, set $env:VITALS_BIN_DIR' }
}

Uninstall-Vitals
