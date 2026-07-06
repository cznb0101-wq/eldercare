package com.eldercare.backend.service;

import com.eldercare.backend.common.BusinessException;
import com.eldercare.backend.dto.AlertStatusUpdateRequest;
import com.eldercare.backend.entity.AlertRecord;
import com.eldercare.backend.repository.AlertRecordRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AlertService {

    private static final Set<String> VALID_STATUS =
            Set.of("unhandled", "contacted", "handled", "false_alarm");

    private final AlertRecordRepository alertRepository;

    /** 供心率、摔倒、求助模块统一创建预警记录。 */
    public AlertRecord createAlert(Long elderlyId, String alertType, String riskLevel, String message) {
        AlertRecord alert = new AlertRecord();
        alert.setElderlyId(elderlyId);
        alert.setAlertType(alertType);
        alert.setRiskLevel(riskLevel);
        alert.setMessage(message);
        alert.setStatus("unhandled");
        alert.setIsFalseAlarm(false);
        return alertRepository.save(alert);
    }

    public List<AlertRecord> list(Long elderlyId, String alertType, String status) {
        return alertRepository.search(elderlyId, alertType, status);
    }

    public AlertRecord updateStatus(AlertStatusUpdateRequest req) {
        if (!VALID_STATUS.contains(req.getStatus())) {
            throw new BusinessException("非法的预警状态：" + req.getStatus());
        }
        AlertRecord alert = alertRepository.findById(req.getAlertId())
                .orElseThrow(() -> new BusinessException("预警记录不存在：" + req.getAlertId()));
        alert.setStatus(req.getStatus());
        if (req.getIsFalseAlarm() != null) {
            alert.setIsFalseAlarm(req.getIsFalseAlarm());
        }
        if ("false_alarm".equals(req.getStatus())) {
            alert.setIsFalseAlarm(true);
        }
        return alertRepository.save(alert);
    }

    public long countUnhandled(Long elderlyId) {
        return alertRepository.countByElderlyIdAndStatus(elderlyId, "unhandled");
    }
}
