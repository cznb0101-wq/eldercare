package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "heart_rate_record")
public class HeartRateRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "elderly_id", nullable = false)
    private Long elderlyId;

    @Column(name = "heart_rate", nullable = false)
    private Integer heartRate;

    @Column(name = "risk_level", length = 20)
    private String riskLevel;

    @Column(length = 255)
    private String message;

    @Column(name = "record_time")
    private LocalDateTime recordTime;

    @PrePersist
    public void prePersist() {
        if (recordTime == null) {
            recordTime = LocalDateTime.now();
        }
    }
}
