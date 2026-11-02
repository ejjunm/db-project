package com.prampt.customer.mapper;

import com.prampt.customer.dto.CustomerDtos.*;
import java.util.List;
import org.apache.ibatis.annotations.Param;

public interface CustomerMapper {
    List<Customer> findAll();
    int countCustomer(@Param("id") long id);
    int countName(@Param("name") String name, @Param("excludeId") Long excludeId);
    int insertCustomer(CustomerWrite value);
    int updateCustomer(CustomerWrite value);
    List<Contact> findContacts(@Param("customerId") long customerId);
    int insertContact(ContactWrite value);
    int updateContact(ContactWrite value);
}
