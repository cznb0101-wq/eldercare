package com.eldercare.backend.service;

import com.eldercare.backend.dto.HeartRateRequest;
import com.eldercare.backend.entity.HeartRateRecord;
import com.eldercare.backend.repository.HeartRateRecordRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class HeartRateService {

    private final HeartRateRecordRepository heartRateRepository;
    private final AlertService alertService;

    /**
     * 录入心率并按阈值判断风险等级，异常时自动生成预警记录。
     * 默认规则：<50 高风险(低心率)，50-100 正常，100-120 中风险，>120 高风险。
     */
    @Transactional
    public HeartRateRecord add(HeartRateRequest req) {
        int hr = req.getHeartRate();
        int low = req.getLowThreshold() != null ? req.getLowThreshold() : 50;
        int high = req.getHighThreshold() != null ? req.getHighThreshold() : 120;

        String riskLevel;
        String message;
        if (hr < low) {
            riskLevel = "high";
            message = "心率过低（" + hr + " bpm），存在低心率风险";
        } else if (hr > high) {
            riskLevel = "high";
            message = "心率过高（" + hr + " bpm），存在高心率风险";
        } else if (hr > 100) {
            riskLevel = "medium";
            message = "心率轻度偏高（" + hr + " bpm），建议关注";
        } else {
            riskLevel = "normal";
            message = "心率正常（" + hr + " bpm）";
        }

        HeartRateRecord record = new HeartRateRecord();
        record.setElderlyId(req.getElderlyId());
        record.setHeartRate(hr);
        record.setRiskLevel(riskLevel);
        record.setMessage(message);
        HeartRateRecord saved = heartRateRepository.save(record);

        if (!"normal".equals(riskLevel)) {
            alertService.createAlert(req.getElderlyId(), "heart_rate", riskLevel, message);
        }
        return saved;
    }

    public List<HeartRateRecord> list(Long elderlyId) {
        return heartRateRepository.findByElderlyIdOrderByRecordTimeDesc(elderlyId);
    }
}
