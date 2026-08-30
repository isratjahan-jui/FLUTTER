package com.MHM.MultiHotelManagement;

import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@Disabled("Integration test requires live MySQL instance on localhost:3306")
@SpringBootTest
class MultiHotelManagementApplicationTests {

	@Test
	@Disabled("Requires live MySQL database instance running on localhost:3306")
	void contextLoads() {
	}

}
