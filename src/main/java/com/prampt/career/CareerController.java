package com.prampt.career;

import com.prampt.career.dto.CareerListResponse;
import com.prampt.career.dto.CareerRequest;
import com.prampt.common.ApiResponses;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.auth.SessionUser;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** 내 입사 전 경력 (A-08 ~ A-10, A-19) */
@Tag(name = "A · 내 정보")
@Profile("oracle")
@RestController
@RequestMapping("/api/me/careers")
public class CareerController {
    private final CareerService careerService;

    public CareerController(CareerService careerService) { this.careerService = careerService; }

    @Operation(summary = "A-08 내 경력 목록", description = "입사 전 경력 합계(개월, 표시 문자열) 포함")
    @GetMapping
    public CareerListResponse list(@LoginUser SessionUser user) {
        return careerService.list(user.employeeId());
    }

    @Operation(summary = "A-09 경력 등록",
        description = "시작일 > 종료일 400, 종료일이 입사일자 이후 409, 다른 경력과 기간 겹침 409 (DAR-003)")
    @PostMapping
    public ResponseEntity<Map<String, Long>> create(@LoginUser SessionUser user, @Valid @RequestBody CareerRequest req) {
        return ApiResponses.created(Map.of("careerId", careerService.create(user.employeeId(), req)));
    }

    @Operation(summary = "A-10 경력 수정", description = "본인 경력이 아니면 403. A-09와 같은 규칙 (자기 행은 겹침 비교에서 제외)")
    @PutMapping("/{careerId}")
    public ResponseEntity<Void> update(@LoginUser SessionUser user, @PathVariable long careerId,
                                       @Valid @RequestBody CareerRequest req) {
        careerService.update(user.employeeId(), careerId, req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-19 경력 삭제", description = "잘못 등록한 경력 삭제. 본인 경력이 아니면 403, 없으면 404")
    @DeleteMapping("/{careerId}")
    public ResponseEntity<Void> delete(@LoginUser SessionUser user, @PathVariable long careerId) {
        careerService.delete(user.employeeId(), careerId);
        return ApiResponses.noContent();
    }
}
