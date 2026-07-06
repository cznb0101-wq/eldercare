package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "alert_record")
public class AlertRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "elderly_id", nullable = false)
    private Long elderlyId;

    /** 预警类型：fall / heart_rate / help */
    @Column(name = "alert_type", nullable = false, length = 30)
    private String alertType;

    @Column(name = "risk_level", length = 20)
    private String riskLevel;

    @Column(length = 255)
    private String message;

    /** 处理状态：unhandled / contacted / handled / false_alarm */
    @Column(length = 20)
    private String status = "unhandled";

    @Column(name = "is_false_alarm")
    private Boolean isFalseAlarm = false;

    @Column(name = "trigger_time")
    private LocalDateTime triggerTime;

    @PrePersist
    public void prePersist() {
        if (triggerTime == null) {
            triggerTime = LocalDateTime.now();
        }
    }
}
