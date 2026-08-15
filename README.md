# vivo PerfBoost (天玑9400)

适用于 **vivo / iQOO 天玑9400 (MTK6991)** 机型的 Magisk / KernelSU 性能释放模块。
改写自 `Extreme GT (vivo D9300)`，针对天玑9400 修正。

> ⚠️ 本模块**绕过温控**（关闭 thermal 服务、伪造温度、移除 uepp 降频阈值）。
> 长时间高负载（游戏 / 充电）有电池鼓包、主板过热风险，请谨慎使用。

## 作用原理

1. 挂载空 `*.rc` 文件遮蔽 `thermal_core` / `thermald` 服务自启
2. 注入解除降频的 uepp `MTK6991.xml`（UtilPlugin / Temperature / ThermalTypeConfig）
3. 开机 60 秒后：`service.sh` 停止温控服务、对所有温区写 `emul_temp`、关闭 ADPF/SVP、开启 cms_class 充电涡轮

> 注：原厂 `/vendor/etc/thermal/` 下已自带 `disable_*.conf` 等"禁用"模板，模块覆盖它们等于没改，故不再内置/覆盖这些 conf（见 docs/disable_conf_详解.md）。

**不修改任何 lk / bootloader 分区。**

## 目录结构

```
vivo_PerfBoost_9400/
├── vivo_PerfBoost_9400.zip   # 打包好的模块，直接刷入
├── src/                      # 模块源码（Magisk 模块结构）
│   ├── module.prop
│   ├── customize.sh          # 安装时注入 uepp / 覆盖 thermal
│   ├── service.sh            # 开机后关温控 / 伪造温度
│   ├── META-INF/             # 刷机签名脚本
│   └── system/               # 覆盖文件（uepp xml、init rc、thermal conf）
├── ref/                      # 本机原厂参照配置（PD2419 / MTK6991）
│   ├── ref_PD2419_UtilPlugin.xml
│   ├── ref_PD2419_Temperature.xml
│   └── ref_MTK6991_ThermalTypeConfig.xml
└── scripts/                  # XML 修正 / 校验脚本
    ├── gen_thermaltype.ps1   # 基于本机原厂生成 ThermalTypeConfig（游戏并入性能免温控名单）
    └── verify_xml.ps1        # XML 合法性校验（校验 src/ 下三个 uepp xml）

# 注：UtilPlugin/MTK6991.xml 为基于 ref/ref_PD2419_UtilPlugin.xml 手写的修正版
#     （仅抬高温控触发模式下限，保留原厂日常分档与峰值），非脚本生成。
```

## 适配说明

- 模块靠**芯片代号 `MTK6991`** 识别，非机型型号，故天玑9400 全系通用
  （X200 / X200 Pro / X200 PM / iQOO Neo10 Pro 等）。
- 与 D9300 模块的关键差异已修正：`MTK6989.xml` → `MTK6991.xml`、
  `Temperature` 改用本机 9400 结构（非 9300 错配）、
  `UtilPlugin` 仅抬高温控触发下限、保留原厂 daily 分档与峰值。

## 与原厂配置（ref/）差异

项目 `src/` 下三个 uepp xml 相对 `ref/` 原厂配置（PD2419 / MTK6991）做了针对性修改，方向一致——抬高温控触发温度与降频下限、把主流游戏纳入免温控名单，且均保留原厂日常/峰值分档结构。

### 1. UtilPlugin（CPU 降频）— `src/.../UtilPlugin/MTK6991.xml` vs `ref/ref_PD2419_UtilPlugin.xml`

仅 `scaling_max_freq`（CPU 最高频）被抬高，原厂在温控触发时被拉低的档位统一抬到 `1900000`：

| 模式 | cpu0 | cpu4 | cpu7 |
|---|---|---|---|
| `easy_share_usb_temp_high_front_restore` | 1200→**1900** | 1300→**1900** | 1300→**1900** |
| `easy_share_usb_temp_low_front_restore` | 1300→**1900** | 2000(不变) | 2100(不变) |
| `easy_share_usb_temp_high_recv_front_trans` | 900→**1900** | 1100→**1900** | 1400→**1900** |
| `easy_share_usb_temp_mid_recv_front_trans` | 900→**1900** | 1300→**1900** | 1200→**1900** |
| `easy_share_usb_temp_low_recv_front_trans` | 900→**1900** | 1700→**1900** | 1900(不变) |
| `easy_share_temp_high_front_restore` | 1200→**1900** | 1300→**1900** | 1300→**1900** |
| `easy_share_temp_low_front_restore` | 1300→**1900** | 2000(不变) | 2100(不变) |
| `easy_share_temp_high_send_front_trans` | 1300→**1900** | 1300→**1900** | 1300→**1900** |
| `easy_share_temp_mid_send_front_trans` | 1300→**1900** | 1300→**1900** | 1200→**1900** |
| `easy_share_temp_low_send_front_trans` | 1300→**1900** | 1300→**1900** | 1900(不变) |
| `easy_share_temp_high_recv_front_trans` | 800→**1900** | 800→**1900** | 1900(不变) |
| `easy_share_temp_mid_recv_front_trans` | 900→**1900** | 1300→**1900** | 1900(不变) |
| `easy_share_temp_low_recv_front_trans` | 900→**1900** | 1700→**1900** | 1900(不变) |
| `app_normal_easy_share_front` | 1200→**1900** | 1300→**1900** | 1300→**1900** |

`priority` 与 `online` 两组、`normal`/`wechat_video`/`screen_normal` 等日常档位**完全一致**（手写修正，非脚本生成）。

### 2. Temperature（温度阈值）— `src/.../Temperature/MTK6991.xml` vs `ref/ref_PD2419_Temperature.xml`

整组 `simple_temp_config` 阈值大幅上调（约 +10~20℃），并抬高虚拟温度进入/退出点：

- 闪光灯：`48→60` / `51→63` / `52→64` 等
- 降帧：`47→62`、恢复帧率 `45→60`
- 相机壳温：`40→60`、缩放 `43→58`/恢复 `41→56`
- 切 5G：`47→63`、快充进入 `48→68`、退出 `50→72`
- easy_share 收发阈值 `39→60` / `42→63`
- `virtual_temp_config`：hbm 进入 `40/41→60/61`、hbm 退出 `37/38→57/58`、htp_nav `50/55→70/75`、htp_enter `53/58→73/78`、opt_dex `37/38→57/58`
- 地区覆盖（IN/EU/cts）的 htp_enter ntc 相应升高（`65→75`、`55→75`、`65→85`）

效果：降频、降帧、关闪光、切网络、进快充保护等温控动作均推迟到更高温度才触发。

### 3. ThermalTypeConfig（应用温控类型）— `src/.../ThermalTypeConfig/MTK6991.xml` vs `ref/ref_MTK6991_ThermalTypeConfig.xml`

由 `scripts/gen_thermaltype.ps1` 自动生成，两处修改：

- **`app_perf_thermal_type` 新增 11 个游戏包名**（在 `com.pwrd.hotta.laohu` 之后追加）：
  `com.tencent.tmgp.sgame`、`com.tencent.tmgp.pubgmhd`、`com.tencent.tmgp.cf`、
  `com.miHoYo.Yuanshen`、`com.miHoYo.ys`、`com.miHoYo.hkrpg`、`com.tencent.lolm`、
  `com.miHoYo.GenshinImpact`、`com.kurogame.mingchao`、
  `com.kurogame.mingchao.bytedance.gamecenter`、`com.HoYoverse.hkrpgoversea`。
  使这些游戏进入"性能免温控"名单。
- **`app_game_thermal_type` 的 `thermal_array` 第一个值全部改为 `-1`**（去掉触发下限）：
  `sgame` `3,4,-1→-1,4,-1`、`Yuanshen` `22,23,-1→-1,23,-1`、`hkrpg` `26,27,-1→-1,27,-1` 等其余游戏同理，仅保留中间档与上限。

## 构建

> ⚠️ **打包注意事项**：不要使用 `tar -a -cf`（Windows 上实际调用 bsdtar），它会给 zip 内所有条目加上 `./` 前缀，导致 Android 端 `unzip` 解出 `./module.prop`、`/./customize.sh` 等，Magisk 的 `install_module` 找不到顶层文件而**安装失败**。请用不带前缀的打包方式：

```powershell
# 方式一：用仓库内的 Python 脚本重新打包（推荐）
python _repack.py

# 方式二：纯 PowerShell（注意先把 src 放到压缩目录里，不要包含 ./ 前缀）
Compress-Archive -Path src\* -DestinationPath vivo_PerfBoost_9400.zip -Force
```

> 验证 zip 内顶层条目应直接是 `module.prop`、`customize.sh`、`META-INF/...`，不应出现 `./` 前缀。

## 使用

Magisk / KernelSU → 模块 → 本地安装 → 选择 `vivo_PerfBoost_9400.zip` → 重启。
出问题可在 recovery 禁用模块恢复。
