$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms

# Prefer a portable copy next to Start.cmd.
$ff = Join-Path (Split-Path -Parent $env:CONVERTER) 'ffmpeg.exe'
if (!(Test-Path -LiteralPath $ff -PathType Leaf)) {
    $ff = (Get-Command ffmpeg.exe -ErrorAction SilentlyContinue).Source
}
if (!$ff) {
    Write-Host 'ReVCD needs FFmpeg. See Readme.txt for manual setup.'
    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
        if ((Read-Host 'Install FFmpeg with WinGet? Enter Y to install') -eq 'Y') {
            winget.exe install --id Gyan.FFmpeg -e --source winget
            Write-Host 'After installation, close this window and reopen Start.cmd.'
        }
    }
    return
}

$pick = New-Object System.Windows.Forms.OpenFileDialog
$pick.Multiselect = $true
$pick.Filter = 'Video CD files|*.dat;*.mpg;*.mpeg|All files|*.*'
$pick.Title = 'ReVCD - Select video tracks'
if ($pick.ShowDialog() -ne 'OK') { return }

$dest = New-Object System.Windows.Forms.FolderBrowserDialog
$dest.Description = 'ReVCD - Choose where to save MP4 copies'
if ($dest.ShowDialog() -ne 'OK') { return }

$completed = 0
$index = 0
foreach ($src in $pick.FileNames) {
    $index++
    Write-Host ('[{0}/{1}] {2}' -f $index, $pick.FileNames.Count, $src)
    try {
        $base = Join-Path $dest.SelectedPath ([IO.Path]::GetFileNameWithoutExtension($src))
        $out = $base + '.mp4'
        $n = 1
        while (Test-Path -LiteralPath $out) {
            $n++
            $out = $base + ' (' + $n + ').mp4'
        }

        # Publish the final filename only after FFmpeg exits successfully.
        $tmp = $base + '.' + [guid]::NewGuid().ToString('N') + '.partial.mp4'
        $options = @(
            '-hide_banner', '-loglevel', 'warning', '-stats', '-n', '-i', $src,
            '-map', '0:v:0', '-map', '0:a:0?',
            '-vf', 'scale=trunc(ih*dar/2+0.5)*2:ih,setsar=1',
            '-c:v', 'libx264', '-crf', '17', '-pix_fmt', 'yuv420p',
            '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart', $tmp
        )
        & $ff @options
        if ($LASTEXITCODE -ne 0) { throw "FFmpeg exited with code $LASTEXITCODE" }
        [IO.File]::Move($tmp, $out)
        $completed++
        Write-Host "Saved $out"
    } catch {
        Write-Warning "Unable to finish $src. $($_.Exception.Message)"
    }
}
Write-Host ('Completed {0} of {1} tracks.' -f $completed, $pick.FileNames.Count)
