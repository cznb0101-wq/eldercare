package com.eldercare.backend.service;

import com.eldercare.backend.entity.FamilyBind;
import com.eldercare.backend.repository.FamilyBindRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class FamilyBindService {

    private final FamilyBindRepository familyBindRepository;

    public FamilyBind add(FamilyBind familyBind) {
        familyBind.setId(null);
        return familyBindRepository.save(familyBind);
    }

    public List<FamilyBind> list(Long elderlyId) {
        if (elderlyId != null) {
            return familyBindRepository.findByElderlyId(elderlyId);
        }
        return familyBindRepository.findAll();
    }
}
