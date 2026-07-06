package com.eldercare.backend.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class HelpRequestDto {

    @NotNull(message = "elderlyId 不能为空")
    private Long elderlyId;

    private String message;

    private String location;
}
