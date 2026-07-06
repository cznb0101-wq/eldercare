package com.eldercare.backend.controller;

import com.eldercare.backend.common.ApiResponse;
import com.eldercare.backend.dto.IdRequest;
import com.eldercare.backend.entity.Elderly;
import com.eldercare.backend.service.ElderlyService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/elderly")
@RequiredArgsConstructor
public class ElderlyController {

    private final ElderlyService elderlyService;

    @GetMapping("/list")
    public ApiResponse<List<Elderly>> list() {
        return ApiResponse.success(elderlyService.list());
    }

    @PostMapping("/add")
    public ApiResponse<Elderly> add(@RequestBody Elderly elderly) {
        return ApiResponse.success(elderlyService.add(elderly));
    }

    @PostMapping("/update")
    public ApiResponse<Elderly> update(@RequestBody Elderly elderly) {
        return ApiResponse.success(elderlyService.update(elderly));
    }

    @PostMapping("/delete")
    public ApiResponse<Void> delete(@RequestBody IdRequest req) {
        elderlyService.delete(req.getId());
        return ApiResponse.success();
    }
}
