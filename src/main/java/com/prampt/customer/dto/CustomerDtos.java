package com.prampt.customer.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class CustomerDtos {
    private CustomerDtos() {}
    public record Customer(Long customerId, String customerName) {}
    public record Contact(Long contactId, String contactName, String contactInfo) {}

    public record CustomerInput(@NotBlank @Size(max = 100) String customerName) {
        public CustomerInput { customerName = customerName == null ? null : customerName.strip(); }
    }
    public record ContactInput(@NotBlank @Size(max = 50) String contactName,
                               @Size(max = 100) String contactInfo) {
        public ContactInput {
            contactName = contactName == null ? null : contactName.strip();
            contactInfo = contactInfo == null || contactInfo.isBlank() ? null : contactInfo.strip();
        }
    }
    /** JDBC가 반환하는 IDENTITY 값을 받는 내부 쓰기 객체. API 입력으로 바인딩하지 않는다. */
    public static class CustomerWrite {
        public Long customerId;
        public String customerName;
        public CustomerWrite(Long customerId, String customerName) {
            this.customerId = customerId; this.customerName = customerName;
        }
    }
    public static class ContactWrite {
        public Long contactId;
        public Long customerId;
        public String contactName;
        public String contactInfo;
        public ContactWrite(Long contactId, Long customerId, ContactInput input) {
            this.contactId = contactId; this.customerId = customerId;
            this.contactName = input.contactName(); this.contactInfo = input.contactInfo();
        }
    }
}
