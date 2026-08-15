#!/system/bin/sh
# 模块安装脚本 - 天玑9400 (MTK6991) 适配版
# 改写自 Extreme GT (vivo D9300)，针对天玑9400 (MTK6991) 修正：
#   1. uepp 文件名 MTK6989 -> MTK6991（9400 全系通用）
#   2. ThermalTypeConfig 仅含 MTK6991.xml
#   3. vendor/etc/thermal 文件按“存在才覆盖”处理，避免报文件缺失
# 注意：仅移除联发科的温度限制，不修改任何 lk / bootloader 分区。

# 说明：原厂 /vendor/etc/thermal/ 下已自带 disable_skin_control.conf 等“禁用”模板，
# 模块覆盖它们等于没改，故此处不再内置/覆盖这些 conf，仅保留提示。
if [ -d "$MODPATH/system/vendor/etc/thermal" ]; then
    ui_print "- 跳过 disable_*.conf 覆盖（原厂本就是禁用配置，无需覆盖）"
else
    ui_print "- 未内置 thermal 配置，跳过"
fi

# 1) 把模块内置的 MTK6991.xml 注入到 uepp 插件目录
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
