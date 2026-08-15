# disable_*.conf 详解

位于 `src/system/vendor/etc/thermal/` 的 4 个文件，以及它们在 `customize.sh` 中的覆盖逻辑。

## 文件清单

| 文件 | 作用（原厂设计意图） |
|------|------|
| `disable_skin_control.conf` | 禁用皮温（外壳温度）控制策略 |
| `disable_thermal.conf` | 禁用整体温控策略 |
| `disable_thermal_temp.conf` | 禁用基于温度的温控触发 |
| `disable_throttling.conf` | 禁用降频（throttling）限流 |

## 关键结论：它们本就是"禁用版"模板

这是排查中最重要的发现：

1. **原厂出厂时这 4 个文件已经是"把温控/降频关掉"的配置**，并非"需要模块去改成禁用"的文件。
   其内容为 vivo 私有**混淆格式**（base64 解码后字段名仍被加扰，如 `[qqomh$f!'pf_`），普通文本编辑无法直接阅读。

2. **模块覆盖它们 = 没实质改动**。`customize.sh` 中的逻辑是把模块内置的同名文件 `cp` 回 `/vendor/etc/thermal/`：
   ```sh
   for f in disable_skin_control.conf disable_thermal.conf disable_thermal_temp.conf disable_throttling.conf; do
       if [ -f "$SKIN_DIR/$f" ] && [ -f "/vendor/etc/thermal/$f" ]; then
           cp -f "$SKIN_DIR/$f" "/vendor/etc/thermal/$f"
       fi
   done
   ```
   由于原厂目录下**已存在同名且同内容的禁用配置**，覆盖动作相当于"禁用配置覆盖禁用配置"——内容相同，等于什么都没改。

3. **这正是之前"未找到 disable_skin_control.conf 跳过覆盖"提示的来源**：早期模块漏带该文件，脚本走到 `else` 分支打印跳过。后来通过 MCP 从手机抓取原厂真实文件补回，但补回后覆盖仍无实质效果。

## 真正起作用的不是这 4 个 conf

温控绕过的实际来源是：

- `service.sh`：`stop` 掉温控相关服务 + 对温区写 `emul_temp` 伪造低温
- `uepp` 三个 xml：抬高温控触发阈值、把游戏纳入免温控名单
- 3 个**空 rc 文件**：遮蔽原厂 thermal 服务自启（见 [原理与架构.md](原理与架构.md)）

## 处理建议（已执行）

已将这 4 个 conf 从模块 `src/system/vendor/etc/thermal/` 中删除，`customize.sh` 的 thermal 覆盖部分恢复为"未内置则提示跳过"的精简逻辑：

```sh
if [ -d "$MODPATH/system/vendor/etc/thermal" ]; then
    ui_print "- 跳过 disable_*.conf 覆盖（原厂本就是禁用配置，无需覆盖）"
else
    ui_print "- 未内置 thermal 配置，跳过"
fi
```

模块温控绕过效果不受影响（实际来源是 service.sh 与 uepp xml，见 [原理与架构.md](原理与架构.md)）。
