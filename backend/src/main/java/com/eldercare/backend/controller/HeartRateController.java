package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.dto.HeartRateRequest;
import com.eldercare.backend.entity.HeartRateRecord;
import com.eldercare.backend.service.HeartRateService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/heart-rate")
@RequiredArgsConstructor
public class HeartRateController {

    private final HeartRateService heartRateService;

    @PostMapping("/add")
    public ApiResponse<HeartRateRecord> add(@Valid @RequestBody HeartRateRequest req) {
        return ApiResponse.success(heartRateService.add(req));
    }

    @GetMapping("/list")
    public ApiResponse<List<HeartRateRecord>> list(@RequestParam Long elderlyId) {
        return ApiResponse.success(heartRateService.list(elderlyId));
    }
}
