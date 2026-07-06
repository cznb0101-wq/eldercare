# 智能老人看护元服务

面向独居、高龄、行动不便老人及其家属的轻量化智能看护系统。项目采用「HarmonyOS 元服务前端 + Spring Boot 后端 + Python AI 推理模块 + MySQL 数据库」的分层架构，实现老人信息管理、心率异常预警、AI 跌倒检测接入、一键求助、家人端提醒的完整业务闭环。

本项目为纯软件实现，无需任何硬件设备，通过公开测试视频与模拟数据完成跌倒检测和心率监测演示。

## 系统架构

```
┌────────────────────────────┐
│      HarmonyOS 客户端        │  ArkTS / ArkUI / 元服务 / 万能卡片
│  老人端页面 · 家人端页面      │
└──────────────┬─────────────┘
               │ HTTP REST
               ▼
┌────────────────────────────┐        ┌────────────────────────────┐
│      Spring Boot 后端        │◀──────│      Python AI 推理模块       │
│  老人/心率/预警/求助/绑定     │  POST  │  OpenCV + MediaPipe + 规则   │
└──────────────┬─────────────┘        └────────────────────────────┘
               │ JPA
               ▼
┌────────────────────────────┐
│          MySQL 数据库         │  elderly / family_bind / heart_rate_record
│                              │  alert_record / help_request / fall_detection_result
└────────────────────────────┘
```

## 目录结构

| 目录 | 说明 |
|------|------|
| `backend/` | Spring Boot 3 + JPA + MySQL 后端服务 |
| `fall-inference/` | Python 跌倒检测模块（MediaPipe Pose + OpenCV） |
| `harmony-client/` | HarmonyOS DevEco Studio 元服务前端（ArkTS） |
| `docs/` | 需求分析、系统设计等文档 |

## 快速启动

### 1. 启动 MySQL（Docker 方式）

```bash
docker run -d --name eldercare-mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=eldercare \
  -p 3306:3306 mysql:8
```

数据库表和演示种子数据由后端启动时通过 `backend/src/main/resources/schema.sql` 自动初始化。

### 2. 启动后端

```bash
cd backend
mvn spring-boot:run
```

后端监听 `http://localhost:8080`。接口文档见 [docs/API.md](docs/API.md)。

### 3. 运行 AI 跌倒检测

```bash
cd fall-inference
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

# 单个视频推理
python src/infer_fall.py --video videos/fall_01.mp4 \
  --out outputs/fall_01_result.mp4 --json outputs/fall_01_result.json

# 批量测试并生成 summary.json
python src/batch_test.py

# 将检测结果提交到后端生成预警
python src/submit_result.py --json outputs/fall_01_result.json --elderly-id 1
```

### 4. 启动鸿蒙前端

使用 DevEco Studio 打开 `harmony-client/`，选择元服务（Atomic Service）运行到模拟器或真机。模拟器访问本机后端使用 `http://10.0.2.2:8080`，真机使用本机局域网 IP。

## 演示流程

1. 鸿蒙端添加老人「张爷爷」并绑定家人
2. 录入心率 128 → 触发心率异常预警
3. 运行 AI 推理并提交结果 → 生成摔倒预警
4. 家人端查看红色预警 → 标记「已联系」
5. 老人端点击 SOS → 家人端收到求助提醒
6. 查看历史预警记录与万能卡片状态

## 技术栈

- 后端：Spring Boot 3.2、Spring Data JPA、MySQL 8、Lombok、Java 17
- AI：Python 3.10+、OpenCV、MediaPipe Pose、NumPy、Requests
- 前端：HarmonyOS NEXT、ArkTS、ArkUI、元服务、万能卡片
