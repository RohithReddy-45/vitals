# Installs vitals from the GitHub releases, for Windows on x86-64.
#
#   irm https://raw.githubusercontent.com/RohithReddy-45/vitals/main/install.ps1 | iex
#
# $env:VITALS_VERSION = 'v0.3.0'   install that release rather than the latest
# $env:VITALS_BIN_DIR = 'C:\dir'   where the program goes (PATH is then left alone)
#
# Errors are thrown, never `exit`: piped into `iex`, that would close your terminal.

function Install-Vitals {
    $ErrorActionPreference = 'Stop'
    # The progress bar slows Windows PowerShell downloads badly.
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
        throw "vitals install: no download for $env:PROCESSOR_ARCHITECTURE; see https://github.com/RohithReddy-45/vitals#build-from-source"
    }
    $repo = 'RohithReddy-45/vitals'
    $base = if ($env:VITALS_VERSION) { "https://github.com/$repo/releases/download/$env:VITALS_VERSION" }
            else { "https://github.com/$repo/releases/latest/download" }
    if ($env:VITALS_BASE_URL) { $base = $env:VITALS_BASE_URL }
    $name = 'vitals-windows-x64'

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("vitals-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "$base/$name.zip" -OutFile "$tmp\$name.zip"
        Invoke-WebRequest -UseBasicParsing -Uri "$base/SHA256SUMS" -OutFile "$tmp\SHA256SUMS"
        $line = Get-Content "$tmp\SHA256SUMS" | Where-Object { $_ -match "  $name\.zip$" } | Select-Object -First 1
        if (-not $line) { throw "vitals install: no checksum listed for $name.zip" }
        $want = ($line -split '\s+')[0]
        $got = (Get-FileHash -Algorithm SHA256 "$tmp\$name.zip").Hash
        if ($got -ne $want) { throw 'vitals install: checksum mismatch, nothing installed' }
        Expand-Archive -Path "$tmp\$name.zip" -DestinationPath $tmp

        $default = Join-Path $env:LOCALAPPDATA 'Programs\vitals'
        $bin = if ($env:VITALS_BIN_DIR) { $env:VITALS_BIN_DIR } else { $default }
        New-Item -ItemType Directory -Force -Path $bin | Out-Null
        $exe = Join-Path $bin 'vitals.exe'
        $old = "$exe.old"
        # A running program cannot be overwritten on Windows, but it can be renamed.
        if (Test-Path $old) { Remove-Item -Force $old -ErrorAction SilentlyContinue }
        if (Test-Path $exe) { Move-Item -Force $exe $old }
        Copy-Item "$tmp\$name\vitals.exe" $exe
        if (Test-Path $old) { Remove-Item -Force $old -ErrorAction SilentlyContinue }

        $version = & $exe --version
        Write-Host "installed $version to $exe"
        Write-Host 'note: this is an early alpha, built with Blood, which is itself pre-alpha. Expect bugs.'

        if (-not $env:VITALS_BIN_DIR) {
            # Read and written unexpanded, so entries such as %USERPROFILE% stay as they were.
            $key = Get-Item 'HKCU:\Environment'
            $path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
            if (($path -split ';') -notcontains $bin) {
                $joined = if ($path) { "$($path.TrimEnd(';'));$bin" } else { $bin }
                Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value $joined -Type ExpandString
                # Tells running programs that the environment changed.
                [Environment]::SetEnvironmentVariable('VITALS_PATH_CHANGED', $null, 'User')
                $env:Path = "$env:Path;$bin"
                Write-Host "added $bin to your PATH (other open terminals need reopening)"
            }
        }
    }
    finally {
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    }
}

Install-Vitals
