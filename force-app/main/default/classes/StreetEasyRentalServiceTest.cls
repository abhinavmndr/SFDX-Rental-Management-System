@IsTest
private class StreetEasyRentalServiceTest {

    // Mock class to simulate a successful API response
    private class StreetEasyMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            // Valid JSON aligned with StreetEasyRentalParser
            String mockJson = '{' +
                '"search_results": {' +
                    '"listings": [' +
                        '{ "node": {' +
                            '"id": "1001",' +
                            '"areaName": "Manhattan",' +
                            '"street": "123 Main St",' +
                            '"state": "NY",' +
                            '"zipCode": "10001",' +
                            '"price": 2500,' +
                            '"fullBathroomCount": 1,' +
                            '"bedroomCount": 2,' +
                            '"geoPoint": {"latitude": 40.7128, "longitude": -74.0060},' +
                            '"photos": [' +
                                '{"key":"1","url":"https://example.com/img1.jpg","description":"Front View"},' +
                                '{"key":"2","url":"https://example.com/img2.jpg","description":"Living Room"}' +
                            '],' +
                            '"availableAt": "2025-12-01",' +
                            '"furnished": true,' +
                            '"tier": "premium"' +
                        '}}' +
                    ']' +
                '}' +
            '}';

            res.setBody(mockJson);
            return res;
        }
    }

    // Mock class to simulate a failed API response
    private class StreetEasyMockFailure implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Server Error');
            return res;
        }
    }

    @IsTest
    static void testFetchRentals_Success() {
        // Setup HTTP mock
        Test.setMock(HttpCalloutMock.class, new StreetEasyMock());

        // Create a dummy Rental_Application__c record to simulate an already-existing rental
        Rental_Application__c existing = new Rental_Application__c(
            Name = 'Existing Rental', 
            Rental_ID__c = '9999'
        );
        insert existing;

        Test.startTest();
        List<StreetEasyRentalService.RentalWrapper> rentals = StreetEasyRentalService.fetchRentals(
            'New York', '1000-3000', '2', '1', 'price'
        );
        Test.stopTest();

        // Assertions
        System.assertNotEquals(0, rentals.size(), 'Rentals list should not be empty');
        StreetEasyRentalService.RentalWrapper rental = rentals[0];
        System.assertEquals('123 Main St', rental.address);
        System.assertEquals('NY', rental.state);
        System.assertEquals(2, rental.beds);
        System.assertEquals(1, rental.baths);
        System.assertEquals(2500, rental.price);
        System.assertEquals(true, rental.furnished);
        System.assertEquals('premium', rental.tier);
        System.assertEquals('Room in Manhattan', rental.name);
        System.assertEquals(40.7128, rental.latitude);
        System.assertEquals('https://example.com/img1.jpg', rental.photoUrls[0]);
    }

    @IsTest
    static void testFetchRentals_Failure() {
        // Set failure mock
        Test.setMock(HttpCalloutMock.class, new StreetEasyMockFailure());

        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            StreetEasyRentalService.fetchRentals('New York', '1000-3000', '2', '1', 'price');
            Test.stopTest();
        } catch (Exception e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Failed API response'), 'Should throw expected exception');
        }
        System.assertEquals(true, exceptionThrown, 'Exception should be thrown for failed response');
    }
}