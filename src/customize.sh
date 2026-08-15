#!/system/bin/sh
# 模块安装脚本 - 天玑9400 (MTK6991) 适配版
# 改写自 Extreme GT (vivo D9300)，针对天玑9400 (MTK6991) 修正：
#   1. uepp 文件名 MTK6989 -> MTK6991（9400 全系通用）
#   2. ThermalTypeConfig 仅含 MTK6991.xml
#   3. vendor/etc/thermal 文件按“存在才覆盖”处理，避免报文件缺失
# 注意：仅移除联发科的温度限制，不修改任何 lk / bootloader 分区。

SKIN_DISABLE="$MODPATH/system/vendor/etc/thermal/disable_skin_control.conf"

# 1) 关闭皮肤温控：把 disable_skin_control.conf 复制覆盖到原 thermal 配置
#    本机 /vendor/etc/thermal 下只有 disable_skin_control.conf / disable_thermal.conf 等，
#    直接用其覆盖同目录同名才是有效做法；此处改写模块原本“逐文件复制”的逻辑。
if [ -f "$SKIN_DISABLE" ]; then
    ui_print "- 应用 disable_skin_control.conf 覆盖温控配置"
    # 仅覆盖确实存在的目标文件，避免原模块 cp 缺失文件而失败
    for f in disable_skin_control.conf disable_thermal.conf; do
        if [ -f "/vendor/etc/thermal/$f" ]; then
            cp -f "$MODPATH/system/vendor/etc/thermal/$f" "/vendor/etc/thermal/$f"
        fi
    done
else
    ui_print "! 未找到 disable_skin_control.conf，跳过 thermal 覆盖"
fi

# 2) 把模块内置的 MTK6991.xml 注入到 uepp 插件目录
#    9400 全系：UtilPlugin / Temperature 同时有 MTK6991.xml 与机型专属 xml；
#    ThermalTypeConfig 仅有 MTK6991.xml。
for plugin in \
    "/system/etc/uepp/plugins/com.ueppp.misc.cpu.UtilPlugin" \
    "/system/etc/uepp/plugins/com.ueppp.misc.temperature.Temperature" \
    "/system/etc/uepp/plugins/com.ueppp.misc.temperature.ThermalTypeConfig" ; do

    if [ -d "$plugin" ]; then
        src="$MODPATH/system$(echo $plugin | sed 's#^/system##')/MTK6991.xml"
        if [ -f "$src" ]; then
            ui_print "- 注入 uepp 配置: $plugin"
            cp -f "$src" "$plugin/MTK6991.xml"
        else
            ui_print "! 未找到内置 MTK6991.xml，跳过 $plugin"
        fi
    fi
done

ui_print "- Extreme GT (9400) 安装完成"
