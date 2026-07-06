package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "elderly")
public class Elderly {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 50)
    private String name;

    private Integer age;

    @Column(length = 10)
    private String gender;

    @Column(name = "disease_history", length = 255)
    private String diseaseHistory;

    @Column(name = "emergency_contact", length = 50)
    private String emergencyContact;

    @Column(length = 30)
    private String phone;

    @Column(length = 255)
    private String remark;

    @Column(name = "created_time")
    private LocalDateTime createdTime;

    @PrePersist
    public void prePersist() {
        if (createdTime == null) {
            createdTime = LocalDateTime.now();
        }
    }
}
