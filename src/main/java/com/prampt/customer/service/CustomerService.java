package com.prampt.customer.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.customer.dto.CustomerDtos.*;
import com.prampt.customer.mapper.CustomerMapper;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class CustomerService {
    private final CustomerMapper mapper;
    public CustomerService(CustomerMapper mapper) { this.mapper = mapper; }
    public List<Customer> list() { return mapper.findAll(); }

    @Transactional
    public long create(CustomerInput input) {
        requireUniqueName(input.customerName(), null);
        CustomerWrite value = new CustomerWrite(null, input.customerName());
        try { mapper.insertCustomer(value); } catch (DuplicateKeyException ex) { throw duplicate(); }
        return value.customerId;
    }

    @Transactional
    public void update(long customerId, CustomerInput input) {
        requireCustomer(customerId);
        requireUniqueName(input.customerName(), customerId);
        try {
            if (mapper.updateCustomer(new CustomerWrite(customerId, input.customerName())) == 0)
                throw new BusinessException(ErrorCode.NOT_FOUND);
        } catch (DuplicateKeyException ex) { throw duplicate(); }
    }

    public List<Contact> contacts(long customerId) {
        requireCustomer(customerId);
        return mapper.findContacts(customerId);
    }

    @Transactional
    public long createContact(long customerId, ContactInput input) {
        requireCustomer(customerId);
        ContactWrite value = new ContactWrite(null, customerId, input);
        mapper.insertContact(value);
        return value.contactId;
    }

    @Transactional
    public void updateContact(long contactId, ContactInput input) {
        if (mapper.updateContact(new ContactWrite(contactId, null, input)) == 0)
            throw new BusinessException(ErrorCode.NOT_FOUND);
    }

    private void requireCustomer(long id) {
        if (mapper.countCustomer(id) == 0) throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    private void requireUniqueName(String name, Long excludeId) {
        if (mapper.countName(name, excludeId) > 0) throw duplicate();
    }
    private BusinessException duplicate() {
        return new BusinessException("DAR-022", HttpStatus.CONFLICT, "이미 등록된 고객사명입니다.");
    }
}
