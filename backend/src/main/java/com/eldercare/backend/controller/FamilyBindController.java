package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.entity.FamilyBind;
import com.eldercare.backend.service.FamilyBindService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/family-bind")
@RequiredArgsConstructor
public class FamilyBindController {

    private final FamilyBindService familyBindService;

    @PostMapping("/add")
    public ApiResponse<FamilyBind> add(@RequestBody FamilyBind familyBind) {
        return ApiResponse.success(familyBindService.add(familyBind));
    }

    @GetMapping("/list")
    public ApiResponse<List<FamilyBind>> list(@RequestParam(required = false) Long elderlyId) {
        return ApiResponse.success(familyBindService.list(elderlyId));
    }
}
