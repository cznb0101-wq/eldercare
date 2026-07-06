package com.eldercare.backend.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "family_bind")
public class FamilyBind {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "elderly_id", nullable = false)
    private Long elderlyId;

    @Column(name = "family_name", nullable = false, length = 50)
    private String familyName;

    @Column(name = "family_phone", length = 30)
    private String familyPhone;

    @Column(length = 30)
    private String relation;

    @Column(name = "bind_time")
    private LocalDateTime bindTime;

    @PrePersist
    public void prePersist() {
        if (bindTime == null) {
            bindTime = LocalDateTime.now();
        }
    }
}
