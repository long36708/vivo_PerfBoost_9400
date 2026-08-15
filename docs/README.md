# vivo PerfBoost (天玑9400) 文档

本目录收录 vivo PerfBoost 温控绕过模块的配套文档。

| 文档 | 内容 |
|------|------|
| [原理与架构.md](原理与架构.md) | 模块如何绕过温控：空 rc 遮蔽、uepp xml 抬高阈值、service.sh 伪造温度与服务停用 |
| [disable_conf_详解.md](disable_conf_详解.md) | `vendor/etc/thermal/` 下 4 个 `disable_*.conf` 的真实作用与"覆盖等于没改"的结论 |
| [与原厂差异.md](与原厂差异.md) | `src/` 三个 uepp xml 相对 `ref/` 原厂配置的具体修改点（阈值、游戏名单） |
| [打包与构建.md](打包与构建.md) | 刷入失败根因（`tar -a -cf` 的 `./` 前缀问题）与正确打包方式 |

> 所有内容均基于本项目源码（`src/`）与原厂参照（`ref/`）的实测分析，仅用于研究学习。
