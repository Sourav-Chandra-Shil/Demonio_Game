param([string]$GodotPath)
$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
if (-not $GodotPath) {
    $engine = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'Godot*' -and $_.Path } | Select-Object -First 1
    if ($engine) { $GodotPath = $engine.Path }
}
if (-not $GodotPath -or -not (Test-Path -LiteralPath $GodotPath -PathType Leaf)) {
    throw 'Open the project in the Godot editor, or pass -GodotPath with the full path to your Godot editor executable.'
}
if (-not (Test-Path -LiteralPath (Join-Path $project 'project.godot'))) { throw 'project.godot not found.' }
$output = Join-Path (Split-Path -Parent $project) 'Demonio_Windows'
$stage = Join-Path $env:TEMP ('DemonioBuild_' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
$exe = Join-Path $stage 'Demonio.exe'
Write-Host 'Exporting Windows release. Matching Godot export templates must already be installed.'
# Start-Process waits even when the Godot editor executable is a GUI application.
$args = '--headless --path "' + $project + '" --export-release "Windows Desktop" "' + $exe + '"'
$process = Start-Process -FilePath $GodotPath -ArgumentList $args -Wait -PassThru
if ($process.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $exe) -or -not (Test-Path -LiteralPath (Join-Path $stage 'Demonio.pck'))) {
    throw "Export failed. Install matching export templates using Editor > Manage Export Templates, then check Godot's Export dialog. Temporary folder: $stage"
}
New-Item -ItemType Directory -Path $output -Force | Out-Null
Copy-Item -Path (Join-Path $stage '*') -Destination $output -Recurse -Force
$desktop = [Environment]::GetFolderPath('Desktop')
if (-not $desktop) { throw "Build succeeded at $output, but the Desktop folder could not be located." }
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut((Join-Path $desktop 'Demonio.lnk'))
$shortcut.TargetPath = Join-Path $output 'Demonio.exe'
$shortcut.WorkingDirectory = $output
$shortcut.IconLocation = ($shortcut.TargetPath + ',0')
$shortcut.Description = 'Demonio - Panda Platformer'
$shortcut.Save()
Remove-Item -LiteralPath $stage -Recurse -Force
Write-Host "Export successful: $output"
Write-Host 'Double-click the Demonio shortcut on your desktop. Keep the entire output folder together.'
