#!/system/bin/sh
# 开机后延时执行 - 天玑9400 (MTK6991) 适配版
# 作用：关闭温控服务 / 伪造温度 / 关闭性能调节 / 充电涡轮
# 改写自 Extreme GT (vivo D9300)。天玑9400 thermal_zone 类型与 D9300 一致
# (shell/skin/vir/wifi/ntc)，cms_class 节点路径一致。

MODDIR=${0%/*}
LOG="$MODDIR/service.log"

log() { echo "[$(date '+%H:%M:%S')] $*" >> "$LOG" 2>/dev/null; }

# 等系统起来
sleep 60

# ---------- 1. 关闭温控 / 性能相关服务 ----------
for svc in \
  thermal_core \
  thermald \
  vivo-vperf-hal-1-0 \
  vendor.vivoperfservice \
  touch_boost ; do
  if [ -n "$(getprop init.svc.$svc 2>/dev/null)" ]; then
    stop $svc 2>/dev/null
    log "stop $svc"
  fi
done

# ---------- 2. 伪造温度，使系统认为温度很低、不降频 ----------
for z in /sys/class/thermal/thermal_zone*; do
  [ -d "$z" ] || continue
  t=$(cat "$z/type" 2>/dev/null)
  case "$t" in
    shell|skin|vir|wifi|ntc)
      # 写 emul_temp（单位：毫摄氏度）
      case "$t" in
        shell) echo 32000 > "$z/emul_temp" 2>/dev/null ;;  # 32℃
        skin)  echo 32000 > "$z/emul_temp" 2>/dev/null ;;  # 32℃
        vir)   echo 32000 > "$z/emul_temp" 2>/dev/null ;;  # 32℃
        wifi)  echo 27000 > "$z/emul_temp" 2>/dev/null ;;  # 27℃
        ntc)   echo 29000 > "$z/emul_temp" 2>/dev/null ;;  # 29℃
      esac
      log "emul_temp $t -> $(cat $z/emul_temp 2>/dev/null)"
      ;;
  esac
done

# ---------- 3. 关闭性能调节 (ADPF / SVP) ----------
echo 0 > /proc/powerhal_cpu_ctrl/adpf_enable 2>/dev/null
echo 0 > /sys/rsc/svp/svp_enable 2>/dev/null
log "adpf/svp disable"

# ---------- 4. 充电涡轮 ----------
if [ -f /sys/class/cms_class/switch_state ]; then
  echo 1 > /sys/class/cms_class/switch_state 2>/dev/null
  log "cms_class switch_state=1 (充电涡轮开启)"
fi

log "vivo PerfBoost (天玑9400) service done"
