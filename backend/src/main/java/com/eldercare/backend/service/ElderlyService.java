package com.eldercare.backend.service;

import com.eldercare.backend.common.BusinessException;
import com.eldercare.backend.entity.Elderly;
import com.eldercare.backend.repository.ElderlyRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ElderlyService {

    private final ElderlyRepository elderlyRepository;

    public List<Elderly> list() {
        return elderlyRepository.findAll();
    }

    public Elderly getById(Long id) {
        return elderlyRepository.findById(id)
                .orElseThrow(() -> new BusinessException("老人不存在：" + id));
    }

    public Elderly add(Elderly elderly) {
        elderly.setId(null);
        return elderlyRepository.save(elderly);
    }

    public Elderly update(Elderly elderly) {
        if (elderly.getId() == null) {
            throw new BusinessException("更新时 id 不能为空");
        }
        Elderly existing = getById(elderly.getId());
        existing.setName(elderly.getName());
        existing.setAge(elderly.getAge());
        existing.setGender(elderly.getGender());
        existing.setDiseaseHistory(elderly.getDiseaseHistory());
        existing.setEmergencyContact(elderly.getEmergencyContact());
        existing.setPhone(elderly.getPhone());
        existing.setRemark(elderly.getRemark());
        return elderlyRepository.save(existing);
    }

    public void delete(Long id) {
        if (!elderlyRepository.existsById(id)) {
            throw new BusinessException("老人不存在：" + id);
        }
        elderlyRepository.deleteById(id);
    }
}
