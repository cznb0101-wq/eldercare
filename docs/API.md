# 智能老人看护元服务 · 后端接口文档

- 基础地址：`http://localhost:8080`（鸿蒙模拟器用 `http://10.0.2.2:8080`）
- 统一响应结构：

```json
{ "code": 200, "message": "success", "data": {} }
```

- 出错时 `code` 为非 200（如 400/500），`message` 为错误描述，`data` 为 `null`。

## 1. 老人信息

### GET /api/elderly/list
查询全部老人。

### POST /api/elderly/add
```json
{ "name": "张爷爷", "age": 78, "gender": "男", "diseaseHistory": "高血压", "emergencyContact": "张先生", "phone": "13800000000" }
```

### POST /api/elderly/update
同 add，需带 `id`。

### POST /api/elderly/delete
```json
{ "id": 1 }
```

## 2. 心率

### POST /api/heart-rate/add
```json
{ "elderlyId": 1, "heartRate": 128 }
```
后端按阈值判断风险等级（`<50` 高 / `50-100` 正常 / `100-120` 中 / `>120` 高），
异常时自动生成 `heart_rate` 类型预警。可选 `lowThreshold` / `highThreshold` 自定义阈值。

### GET /api/heart-rate/list?elderlyId=1
按老人查询心率记录（按时间倒序）。

## 3. 摔倒检测

### POST /api/fall-event/add
AI 推理模块提交，结构与 `fall-inference` 输出一致：
```json
{
  "elderlyId": 1,
  "videoName": "fall_01.mp4",
  "detected": true,
  "riskLevel": "high",
  "triggerTime": "00:00:04.280",
  "features": { "torsoAngle": 72.4, "bodyAspectRatio": 1.43, "centerDropSpeed": 31.5 },
  "message": "检测到疑似跌倒"
}
```
`detected=true` 时生成 `fall` 类型预警。返回 `{ detectionId, alertGenerated, alertId }`。

## 4. 一键求助

### POST /api/help/request
```json
{ "elderlyId": 1, "message": "老人主动发起求助", "location": "模拟位置：客厅" }
```
保存求助记录并同步生成 `help` 类型预警。

### GET /api/help/list?elderlyId=1
查询求助记录（`elderlyId` 可选）。

## 5. 预警

### GET /api/alert/list
可选参数：`elderlyId`、`alertType`（fall/heart_rate/help）、`status`（unhandled/contacted/handled/false_alarm）。

### POST /api/alert/update-status
```json
{ "alertId": 1, "status": "handled", "isFalseAlarm": false }
```
`status` 非法值返回 400。`status=false_alarm` 时自动置 `isFalseAlarm=true`。

## 6. 家人绑定

### POST /api/family-bind/add
```json
{ "elderlyId": 1, "familyName": "张先生", "familyPhone": "13800000000", "relation": "儿子" }
```

### GET /api/family-bind/list?elderlyId=1
查询绑定关系（`elderlyId` 可选）。
