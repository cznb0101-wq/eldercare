package com.eldercare.backend.service;

import com.eldercare.backend.dto.HelpRequestDto;
import com.eldercare.backend.entity.HelpRequest;
import com.eldercare.backend.repository.HelpRequestRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class HelpRequestService {

    private final HelpRequestRepository helpRepository;
    private final AlertService alertService;

    /**
     * 老人发起一键求助，保存求助记录并同步生成预警记录。
     */
    @Transactional
    public HelpRequest request(HelpRequestDto dto) {
        HelpRequest help = new HelpRequest();
        help.setElderlyId(dto.getElderlyId());
        help.setMessage(dto.getMessage() != null ? dto.getMessage() : "老人主动发起求助");
        help.setLocation(dto.getLocation());
        help.setStatus("unhandled");
        HelpRequest saved = helpRepository.save(help);

        alertService.createAlert(dto.getElderlyId(), "help", "high", saved.getMessage());
        return saved;
    }

    public List<HelpRequest> list(Long elderlyId) {
        if (elderlyId != null) {
            return helpRepository.findByElderlyIdOrderByRequestTimeDesc(elderlyId);
        }
        return helpRepository.findAllByOrderByRequestTimeDesc();
    }
}
