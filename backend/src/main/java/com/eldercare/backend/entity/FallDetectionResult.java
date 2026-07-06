package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "fall_detection_result")
public class FallDetectionResult {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "elderly_id", nullable = false)
    private Long elderlyId;

    @Column(name = "video_name", length = 100)
    private String videoName;

    private Boolean detected;

    @Column(name = "risk_level", length = 20)
    private String riskLevel;

    @Column(name = "trigger_time", length = 30)
    private String triggerTime;

    @Column(name = "torso_angle")
    private Double torsoAngle;

    @Column(name = "body_aspect_ratio")
    private Double bodyAspectRatio;

    @Column(name = "center_drop_speed")
    private Double centerDropSpeed;

    @Column(length = 255)
    private String message;

    @Column(name = "created_time")
    private LocalDateTime createdTime;

    @PrePersist
    public void prePersist() {
        if (createdTime == null) {
            createdTime = LocalDateTime.now();
        }
    }
}
