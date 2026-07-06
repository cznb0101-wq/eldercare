package com.eldercare.backend.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class HeartRateRequest {

    @NotNull(message = "elderlyId 不能为空")
    private Long elderlyId;

    @NotNull(message = "heartRate 不能为空")
    private Integer heartRate;

    /** 可选自定义阈值，缺省使用默认规则 */
    private Integer lowThreshold;
    private Integer highThreshold;
}
