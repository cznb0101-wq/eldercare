package com.eldercare.backend.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AlertStatusUpdateRequest {

    @NotNull(message = "alertId 不能为空")
    private Long alertId;

    /** unhandled / contacted / handled / false_alarm */
    @NotNull(message = "status 不能为空")
    private String status;

    private Boolean isFalseAlarm;
}
