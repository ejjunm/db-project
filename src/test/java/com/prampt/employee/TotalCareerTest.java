package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.employee.dto.TotalCareer;
import org.junit.jupiter.api.Test;

class TotalCareerTest {
    @Test void text() {
        assertEquals("2년 3개월", TotalCareer.text(27));
        assertEquals("1년", TotalCareer.text(12));
        assertEquals("5개월", TotalCareer.text(5));
        assertEquals("0개월", TotalCareer.text(0));
        assertNull(TotalCareer.text(null));
    }
}
