Describe 'Space Station 14 manifest' {
    It 'keeps the bundled-runtime launcher when updating releases' {
        $manifestPath = "$PSScriptRoot/bucket/games/space-station-14.json"
        if (!(Test-Path -LiteralPath $manifestPath)) {
            throw 'The Space Station 14 manifest is missing.'
        }
        $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
        $scoopHome = $env:SCOOP_HOME
        if (!$scoopHome) { $scoopHome = scoop prefix scoop }
        . "$scoopHome/lib/core.ps1"
        . "$scoopHome/lib/manifest.ps1"
        . "$scoopHome/lib/autoupdate.ps1"

        $null = Update-ManifestProperty -Manifest $manifest -Property 'url' `
            -Version '9.8.7' -Substitutions (Get-VersionSubstitution '9.8.7')

        if ($manifest.architecture.'64bit'.url -ne 'https://github.com/space-wizards/SS14.Launcher/releases/download/v9.8.7/SS14.Launcher_Windows.zip') {
            throw "Unexpected updated download URL: $($manifest.architecture.'64bit'.url)"
        }
        if ($manifest.bin[0][0] -ne 'Space Station 14 Launcher.exe' -or $manifest.bin[0][1] -ne 'ss14') {
            throw 'The ss14 command must use the bootstrap that selects the bundled .NET runtime.'
        }
        if ($manifest.shortcuts[0][0] -ne 'Space Station 14 Launcher.exe') {
            throw 'The Start menu shortcut must use the bundled-runtime bootstrap.'
        }
    }
}
