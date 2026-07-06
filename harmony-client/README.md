# 智能老人看护 · 鸿蒙元服务前端

基于 HarmonyOS NEXT（API 12）+ ArkTS + ArkUI 的元服务（Atomic Service）客户端。

## 在 DevEco Studio 中打开

1. 用 DevEco Studio 打开本 `harmony-client/` 目录。
2. 点击 **File > Sync and Refresh Project**（或右上角 Sync Now），DevEco 会自动下载 hvigor 构建引擎与依赖，等待完成。
3. 首次运行需配置签名：**File > Project Structure > Signing Configs**，勾选 “Automatically generate signature”（需登录华为账号）。
4. 选择模拟器或真机运行 `entry` 模块。

> 说明：工程已补齐 hvigor 构建文件（`hvigor/`、`hvigorw`）、`hvigor-config.json5`、
> 应用与启动图标（`AppScope` 与 `entry` 的 `resources/base/media/`）等 DevEco 所需脚手架，
> 目标 SDK 为 `5.0.0(12)`（HarmonyOS NEXT，API 12）。Sync 需要联网以下载构建引擎。
> 若本机仅安装了更高版本 SDK（如 HarmonyOS 6.0.2 / API 22），可在
> `build-profile.json5` 里把 `compatibleSdkVersion` 改为对应版本（如 `6.0.2(22)`）。

## 后端地址配置

后端地址在 [`entry/src/main/ets/common/Config.ets`](entry/src/main/ets/common/Config.ets)：

- 模拟器访问本机后端：`http://10.0.2.2:8080`（默认）
- 真机调试：改为开发机局域网 IP，例如 `http://192.168.1.100:8080`

确保后端已启动（见项目根 `README.md`）。

## 目录结构

```
entry/src/main/ets/
├── entryability/EntryAbility.ets     # 应用入口 UIAbility
├── common/Config.ets                 # 后端地址等全局配置
├── model/Types.ets                   # 与后端对应的数据模型 + 中文标签
├── api/
│   ├── HttpClient.ets                # @kit.NetworkKit 封装，统一解析 {code,message,data}
│   └── ApiService.ets                # 13 个后端接口调用入口
├── pages/
│   ├── Index.ets                     # 角色选择（老人端 / 家人端）
│   ├── elder/
│   │   ├── ElderHome.ets             # 老人首页：状态 + 大号 SOS + 最近预警
│   │   ├── HeartRateInput.ets        # 心率录入 + 风险判断展示
│   │   └── ElderManage.ets           # 老人信息增删改查
│   └── family/
│       ├── FamilyHome.ets            # 家人首页：未处理数 + 轮询提醒
│       ├── AlertList.ets             # 预警列表（类型/状态筛选）
│       ├── AlertDetail.ets           # 预警详情 + 处理操作
│       └── FamilyBind.ets            # 家人绑定
└── widget/
    ├── StatusCardFormAbility.ets     # 万能卡片 FormExtensionAbility
    └── pages/StatusCard.ets          # 万能卡片 UI
```

## 功能与页面对应

| 核心功能 | 页面 |
|----------|------|
| 一键求助（SOS） | `elder/ElderHome` |
| 心率异常预警 | `elder/HeartRateInput` |
| 老人信息管理 | `elder/ElderManage` |
| 家人端提醒 | `family/FamilyHome` |
| 预警记录管理 | `family/AlertList` + `family/AlertDetail` |
| 家人绑定 | `family/FamilyBind` |
| 万能卡片 | `widget/pages/StatusCard` |

## 跨设备提醒（模拟）

课程阶段用「家人端定时轮询 + Toast 弹窗」模拟鸿蒙分布式实时推送：
`FamilyHome` 每 10 秒（`Config.ALERT_POLL_INTERVAL`）拉取一次预警列表，
检测到新的预警记录时弹出提示。后续可替换为真实的分布式数据同步与推送。
