package com.prampt.customer.controller;

import com.prampt.common.ApiResponses;
import com.prampt.common.access.CAccess;
import com.prampt.customer.dto.CustomerDtos.*;
import com.prampt.customer.service.CustomerService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Positive;
import java.util.List;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 고객사·담당자", description = "경영진 서버 세션 필요")
public class CustomerController {
    private final CustomerService service;
    public CustomerController(CustomerService service) { this.service = service; }

    @CAccess @GetMapping("/api/customers")
    @Operation(summary = "C-04 고객사 목록")
    public List<Customer> list() { return service.list(); }

    @CAccess @PostMapping("/api/customers")
    @Operation(summary = "C-05 고객사 등록")
    public ResponseEntity<Map<String, Long>> create(@Valid @RequestBody CustomerInput input) {
        return ApiResponses.created(Map.of("customerId", service.create(input)));
    }

    @CAccess @PutMapping("/api/customers/{customerId}")
    @Operation(summary = "C-06 고객사 수정")
    public ResponseEntity<Void> update(@PathVariable @Positive @Max(9999999999L) long customerId,
            @Valid @RequestBody CustomerInput input) {
        service.update(customerId, input); return ApiResponses.noContent();
    }

    @CAccess @GetMapping("/api/customers/{customerId}/contacts")
    @Operation(summary = "C-07 고객사 담당자 목록")
    public List<Contact> contacts(@PathVariable @Positive @Max(9999999999L) long customerId) {
        return service.contacts(customerId);
    }

    @CAccess @PostMapping("/api/customers/{customerId}/contacts")
    @Operation(summary = "C-08 고객사 담당자 등록")
    public ResponseEntity<Map<String, Long>> createContact(@PathVariable @Positive @Max(9999999999L) long customerId,
            @Valid @RequestBody ContactInput input) {
        return ApiResponses.created(Map.of("contactId", service.createContact(customerId, input)));
    }

    @CAccess @PutMapping("/api/contacts/{contactId}")
    @Operation(summary = "C-09 담당자 이름·연락처 수정")
    public ResponseEntity<Void> updateContact(@PathVariable @Positive @Max(9999999999L) long contactId,
            @Valid @RequestBody ContactInput input) {
        service.updateContact(contactId, input); return ApiResponses.noContent();
    }
}
