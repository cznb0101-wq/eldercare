package com.eldercare.backend.service;

import com.eldercare.backend.dto.FallEventRequest;
import com.eldercare.backend.entity.AlertRecord;
import com.eldercare.backend.entity.FallDetectionResult;
import com.eldercare.backend.repository.FallDetectionResultRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class FallEventService {

    private final FallDetectionResultRepository fallRepository;
    private final AlertService alertService;

    /**
     * 接收 AI 推理结果，保存检测记录；若检测到摔倒则生成预警记录。
     */
    @Transactional
    public Map<String, Object> add(FallEventRequest req) {
        FallDetectionResult result = new FallDetectionResult();
        result.setElderlyId(req.getElderlyId());
        result.setVideoName(req.getVideoName());
        result.setDetected(req.getDetected());
        result.setRiskLevel(req.getRiskLevel());
        result.setTriggerTime(req.getTriggerTime());
        result.setMessage(req.getMessage());
        if (req.getFeatures() != null) {
            result.setTorsoAngle(req.getFeatures().getTorsoAngle());
            result.setBodyAspectRatio(req.getFeatures().getBodyAspectRatio());
            result.setCenterDropSpeed(req.getFeatures().getCenterDropSpeed());
        }
        FallDetectionResult saved = fallRepository.save(result);

        Map<String, Object> resp = new HashMap<>();
        resp.put("detectionId", saved.getId());
        resp.put("alertGenerated", false);

        if (Boolean.TRUE.equals(req.getDetected())) {
            String riskLevel = req.getRiskLevel() != null ? req.getRiskLevel() : "high";
            String message = req.getMessage() != null ? req.getMessage() : "检测到疑似跌倒";
            AlertRecord alert = alertService.createAlert(
                    req.getElderlyId(), "fall", riskLevel, message);
            resp.put("alertGenerated", true);
            resp.put("alertId", alert.getId());
        }
        return resp;
    }
}
