$base = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $base   # 项目根目录（scripts 的上一级）
$src  = Join-Path $root 'ref\ref_MTK6991_ThermalTypeConfig.xml'
$out  = Join-Path $root 'src\system\etc\uepp\plugins\com.ueppp.misc.temperature.ThermalTypeConfig\MTK6991.xml'

$text = Get-Content $src -Raw -Encoding UTF8

# 1) 把游戏包名并入 app_perf_thermal_type（性能免温控名单），放在 camera 之前
$gamePkgs = @(
    'com.tencent.tmgp.sgame',
    'com.tencent.tmgp.pubgmhd',
    'com.tencent.tmgp.cf',
    'com.miHoYo.Yuanshen',
    'com.miHoYo.ys',
    'com.miHoYo.hkrpg',
    'com.tencent.lolm',
    'com.miHoYo.GenshinImpact',
    'com.kurogame.mingchao',
    'com.kurogame.mingchao.bytedance.gamecenter',
    'com.HoYoverse.hkrpgoversea'
)
$insert = ($gamePkgs | ForEach-Object { "        $_;" }) -join "`n"

# 在 app_camera_thermal_type 之前插入到 app_perf_thermal_type 集合末尾
$text = $text -replace '(?s)(<set __name__="app_perf_thermal_type">.*?)(<set __name__="app_camera_thermal_type">)', "`$1`n$insert`n`n    `$2"

# 2) 把游戏 thermal_array 的触发档位调低（第一个值 -1），减少降频触发
$text = $text -replace '(thermal_array=")(\d+),(\d+),(-1")', '$1-1,$3,$4'

Set-Content -Path $out -Value $text -Encoding UTF8
Write-Host "written $out"
