package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "help_request")
public class HelpRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "elderly_id", nullable = false)
    private Long elderlyId;

    @Column(length = 255)
    private String message;

    @Column(length = 100)
    private String location;

    /** 处理状态：unhandled / contacted / handled / false_alarm */
    @Column(length = 20)
    private String status = "unhandled";

    @Column(name = "request_time")
    private LocalDateTime requestTime;

    @PrePersist
    public void prePersist() {
        if (requestTime == null) {
            requestTime = LocalDateTime.now();
        }
    }
}
