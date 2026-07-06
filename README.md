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

#### 持续监测模式（无硬件模拟监控）

`monitor.py` 常驻运行，持续监听 `videos/` 目录，一旦有新视频被放入即自动完成
「检测 → 输出标注视频/JSON → 实时上报后端生成预警」，模拟真实摄像头的监控闭环。

```bash
# 持续监听（后端已在 8080 运行时会自动上报，检测到跌倒即刻推送预警）
python src/monitor.py --elderly-id 1

# 启动时把目录里已存在的视频也处理一遍
python src/monitor.py --process-existing

# 后端未启动时，只做检测不上报
python src/monitor.py --no-submit
```

启动后，把测试视频（`.mp4/.avi/.mov/.mkv`）拷贝进 `videos/` 目录即可自动检测。
已处理文件记录在 `outputs/.monitor_state.json`，重启后不会重复处理。

#### 测试数据集获取

`videos/` 内不含真实跌倒视频，可从以下公开数据集下载后放入（Le2i 为直接可用的 `.avi` 视频，最省事）：

| 数据集 | 说明 | 地址 |
|--------|------|------|
| Le2i Fall Detection | 320x240 25fps 单人 `.avi`，含跌倒起止帧标注，直接可用 | [imvia.u-bourgogne.fr](https://imvia.u-bourgogne.fr/en/database/fall-detection-dataset-2.html) / [GitHub 汇总](https://github.com/YifeiYang210/Fall_Detection_dataset) |
| CAUCAFall | 10 人 × 5 类跌倒 + 5 类日常动作 `.avi`，含分割标注 | [Mendeley Data](https://data.mendeley.com/datasets/7w7fccy7ky/5) |
| UR Fall Detection | 30 跌倒 + 40 日常，RGB/深度（PNG 序列，需转视频） | [官方页面](https://fenix.ur.edu.pl/~mkepski/ds/uf.html) |
| Multicam Fall Dataset | 多机位跌倒视频 | [U. Montreal](http://www.iro.umontreal.ca/~labimage/Dataset/) |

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
