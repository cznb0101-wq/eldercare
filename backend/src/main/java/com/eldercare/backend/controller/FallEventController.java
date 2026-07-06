package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.dto.FallEventRequest;
import com.eldercare.backend.service.FallEventService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/fall-event")
@RequiredArgsConstructor
public class FallEventController {

    private final FallEventService fallEventService;

    @PostMapping("/add")
    public ApiResponse<Map<String, Object>> add(@Valid @RequestBody FallEventRequest req) {
        return ApiResponse.success(fallEventService.add(req));
    }
}
