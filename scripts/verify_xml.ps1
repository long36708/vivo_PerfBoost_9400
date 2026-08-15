$base = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $base   # 项目根目录（scripts 的上一级）
$files = @(
    'src\system\etc\uepp\plugins\com.ueppp.misc.cpu.UtilPlugin\MTK6991.xml',
    'src\system\etc\uepp\plugins\com.ueppp.misc.temperature.Temperature\MTK6991.xml',
    'src\system\etc\uepp\plugins\com.ueppp.misc.temperature.ThermalTypeConfig\MTK6991.xml'
)
$files = $files | ForEach-Object { Join-Path $root $_ }
foreach ($f in $files) {
    try {
        [xml](Get-Content $f -Raw) | Out-Null
        Write-Host "OK: $f"
    } catch {
        Write-Host "BAD: $f -> $_"
    }
}
