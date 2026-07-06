-- 智能老人看护元服务 数据库结构与演示种子数据
-- 由 Spring Boot 启动时自动执行（spring.sql.init.mode=always）

-- 老人信息表
CREATE TABLE IF NOT EXISTS elderly (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL,
  age INT,
  gender VARCHAR(10),
  disease_history VARCHAR(255),
  emergency_contact VARCHAR(50),
  phone VARCHAR(30),
  remark VARCHAR(255),
  created_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 家人绑定表
CREATE TABLE IF NOT EXISTS family_bind (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  elderly_id BIGINT NOT NULL,
  family_name VARCHAR(50) NOT NULL,
  family_phone VARCHAR(30),
  relation VARCHAR(30),
  bind_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 心率记录表
CREATE TABLE IF NOT EXISTS heart_rate_record (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  elderly_id BIGINT NOT NULL,
  heart_rate INT NOT NULL,
  risk_level VARCHAR(20),
  message VARCHAR(255),
  record_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 预警记录表（统一 fall / heart_rate / help）
CREATE TABLE IF NOT EXISTS alert_record (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  elderly_id BIGINT NOT NULL,
  alert_type VARCHAR(30) NOT NULL,
  risk_level VARCHAR(20),
  message VARCHAR(255),
  status VARCHAR(20) DEFAULT 'unhandled',
  is_false_alarm BOOLEAN DEFAULT FALSE,
  trigger_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 一键求助记录表
CREATE TABLE IF NOT EXISTS help_request (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  elderly_id BIGINT NOT NULL,
  message VARCHAR(255),
  location VARCHAR(100),
  status VARCHAR(20) DEFAULT 'unhandled',
  request_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 摔倒检测结果表
CREATE TABLE IF NOT EXISTS fall_detection_result (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  elderly_id BIGINT NOT NULL,
  video_name VARCHAR(100),
  detected BOOLEAN,
  risk_level VARCHAR(20),
  trigger_time VARCHAR(30),
  torso_angle DOUBLE,
  body_aspect_ratio DOUBLE,
  center_drop_speed DOUBLE,
  message VARCHAR(255),
  created_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 演示种子数据：1 位老人 + 2 位家人绑定（仅在表为空时插入）
INSERT INTO elderly (id, name, age, gender, disease_history, emergency_contact, phone, remark)
SELECT 1, '张爷爷', 78, '男', '高血压', '张先生', '13800000000', '独居，需重点关注'
WHERE NOT EXISTS (SELECT 1 FROM elderly);

INSERT INTO family_bind (elderly_id, family_name, family_phone, relation)
SELECT 1, '张先生', '13800000000', '儿子'
WHERE NOT EXISTS (SELECT 1 FROM family_bind);

INSERT INTO family_bind (elderly_id, family_name, family_phone, relation)
SELECT 1, '张女士', '13900000000', '女儿'
WHERE (SELECT COUNT(*) FROM family_bind) < 2;
