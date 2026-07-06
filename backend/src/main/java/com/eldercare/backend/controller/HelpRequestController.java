package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.dto.HelpRequestDto;
import com.eldercare.backend.entity.HelpRequest;
import com.eldercare.backend.service.HelpRequestService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/help")
@RequiredArgsConstructor
public class HelpRequestController {

    private final HelpRequestService helpRequestService;

    @PostMapping("/request")
    public ApiResponse<HelpRequest> request(@Valid @RequestBody HelpRequestDto dto) {
        return ApiResponse.success(helpRequestService.request(dto));
    }

    @GetMapping("/list")
    public ApiResponse<List<HelpRequest>> list(@RequestParam(required = false) Long elderlyId) {
        return ApiResponse.success(helpRequestService.list(elderlyId));
    }
}
