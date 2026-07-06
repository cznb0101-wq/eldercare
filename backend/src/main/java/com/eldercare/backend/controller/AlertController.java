package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.dto.AlertStatusUpdateRequest;
import com.eldercare.backend.entity.AlertRecord;
import com.eldercare.backend.service.AlertService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/alert")
@RequiredArgsConstructor
public class AlertController {

    private final AlertService alertService;

    @GetMapping("/list")
    public ApiResponse<List<AlertRecord>> list(
            @RequestParam(required = false) Long elderlyId,
            @RequestParam(required = false) String alertType,
            @RequestParam(required = false) String status) {
        return ApiResponse.success(alertService.list(elderlyId, alertType, status));
    }

    @PostMapping("/update-status")
    public ApiResponse<AlertRecord> updateStatus(@Valid @RequestBody AlertStatusUpdateRequest req) {
        return ApiResponse.success(alertService.updateStatus(req));
    }
}
