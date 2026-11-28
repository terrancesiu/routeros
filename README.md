# RouterOS 配置分享

面向 **MikroTik RouterOS v7** 的实用配置集合，目录结构与 RouterOS 命令层级一一对应，方便直接查阅、导入与后续扩展。

## 目录结构

```text
.
├── ip/
│   └── dns/
│       └── static.rsc      # DNS 分流转发规则（/ip/dns/static，含常见海外/国内与 CDN 域名）
├── system/
│   └── scheduler.rsc       # 每周自动拉取并刷新 ip/dns/static.rsc 的定时任务（/system/scheduler）
├── LICENSE
└── README.md
```

> 后续新增其他模块配置（如 `ip/firewall/`、`routing/` 等）均按 RouterOS 自身菜单路径存放。

---

## `ip/dns/static.rsc` 说明

基于 RouterOS 7.25.1 导出的脱敏公共版分流转发规则（`type=FWD`）：

| 上游 DNS | 用途 | 备注 |
|---|---|---|
| `1.0.0.1` | 海外域名、TLD、公共 CDN、AI / 流媒体 / 社交平台等 | 请确保路由器到 `1.0.0.1` 走干净的海外通道（如 BGP / 隧道） |
| `119.29.29.29` | `.cn` 顶级域及常见国内域名 | 搭配 `address-list=pppoe-out1` 可用于国内直连策略路由 |
| `223.5.5.5` / `223.6.6.6` | Apple Music 国内 CDN、微信、115、STUN、MikroTik 等 | 同样附带 `address-list=pppoe-out1` |

> **提示**：如果你使用自定义流媒体解锁 DNS（如 Smart DNS），可在导入后按需替换对应流媒体规则的 `forward-to`，或按注释批量修改。

---

## 快速使用

> **前置建议**：导入前请先备份现有 `/ip/dns/static` 配置（`/ip/dns/static/export file=dns-backup`），并确保路由器已开启 `allow-remote-requests=yes` 且能访问 `raw.githubusercontent.com`。

### 1. 手动单次导入 DNS 转发规则

在 RouterOS Terminal 中执行：

```routeros
/tool/fetch mode=https url="https://raw.githubusercontent.com/terrancesiu/routeros/main/ip/dns/static.rsc" dst-path=static.rsc
/import file-name=static.rsc
/file/remove static.rsc
```

### 2. 配置每周自动更新（可选）

直接导入 `system/scheduler.rsc`：

```routeros
/tool/fetch mode=https url="https://raw.githubusercontent.com/terrancesiu/routeros/main/system/scheduler.rsc" dst-path=scheduler.rsc
/import file-name=scheduler.rsc
/file/remove scheduler.rsc
```

定时任务 `schedule2000` 每周会自动：
1. 刷新 DNS 缓存并临时放行 `raw.githubusercontent.com` 解析；
2. 拉取最新 `ip/dns/static.rsc` 到本地 `static.rsc`；
3. 清理旧的默认转发规则（`1.0.0.1` / `1.1.1.1` / `119.29.29.29` / `223.5.5.5` / `223.6.6.6` 的 `type=FWD` 条目，**不会删除你的自定义内网静态 A 记录或私网转发**）；
4. 重新 `/import` 并清理临时文件。

---

## 注意事项

- **RouterOS 版本**：需 **RouterOS v7**（支持 `type=FWD`、`match-subdomain` 与 `address-list` 参数）。
- **`address-list=pppoe-out1`**：脚本中部分国内/PT 规则带有 `address-list=pppoe-out1`，配合 mangle 策略路由走本地宽带出口；如果不需要策略路由，留空或忽略即可，不影响 DNS 正常解析。
- **兼容性**：仓库自 `2026-11-28` 起调整为按 RouterOS 层级存放；旧路径 `dns.rsc` 已迁移至 `ip/dns/static.rsc`，使用旧版定时任务的用户请同步更新 `system/scheduler.rsc`。
