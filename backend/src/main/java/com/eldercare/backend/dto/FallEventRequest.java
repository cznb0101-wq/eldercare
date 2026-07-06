package com.eldercare.backend.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * AI 推理模块提交的摔倒检测结果，与 fall-inference 输出的 JSON 契约一致。
 */
@Data
public class FallEventRequest {

    @NotNull(message = "elderlyId 不能为空")
    private Long elderlyId;

    private String videoName;

    private Boolean detected;

    private String riskLevel;

    private String triggerTime;

    private Features features;

    private String message;

    @Data
    public static class Features {
        private Double torsoAngle;
        private Double bodyAspectRatio;
        private Double centerDropSpeed;
    }
}
