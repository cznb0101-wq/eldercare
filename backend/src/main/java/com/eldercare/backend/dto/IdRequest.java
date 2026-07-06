package com.eldercare.backend.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class IdRequest {

    @NotNull(message = "id 不能为空")
    private Long id;
}
