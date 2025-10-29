public with sharing class StreetEasyRentalService {

    public class RentalWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String address;
        @AuraEnabled public String state;
        @AuraEnabled public String zip;
        @AuraEnabled public Decimal price;
        @AuraEnabled public Integer beds;
        @AuraEnabled public Integer baths;
        @AuraEnabled public Decimal latitude;
        @AuraEnabled public Decimal longitude;
        @AuraEnabled public List<String> photoUrls;
        @AuraEnabled public String availableAt;
        @AuraEnabled public Boolean furnished;
        @AuraEnabled public String tier;
        @AuraEnabled public String name;  
    }

    @AuraEnabled(cacheable=false)
    public static List<RentalWrapper> fetchRentals(String location, String priceRange, String beds, String baths, String sortBy) {
        List<RentalWrapper> rentals = new List<RentalWrapper>();

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        String endpoint = 'callout:StreetEasyAPI/search/rent?'
                + 'location=' + EncodingUtil.urlEncode(location, 'UTF-8')
                + '&priceRange=' + EncodingUtil.urlEncode(priceRange, 'UTF-8')
                + '&beds=' + EncodingUtil.urlEncode(beds, 'UTF-8')
                + '&baths=' + EncodingUtil.urlEncode(baths, 'UTF-8')
                + '&sort_by=' + EncodingUtil.urlEncode(sortBy, 'UTF-8')
                + '&open_house=no_preference'
                + '&move_in_date_type=on_or_before'
                + '&status=any'
                + '&prewar=no_preference'
                + '&new_developments=no_preference';

        request.setMethod('GET');
        request.setEndpoint(endpoint);
        request.setHeader('x-rapidapi-host', 'streeteasy-api1.p.rapidapi.com');
        request.setHeader('x-rapidapi-key', '2f0bb853d4msh9f18a49c9b1dea3p1d9f2djsn017150fabfc2');

        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {
            StreetEasyRentalParser.ApiResponse parsed = StreetEasyRentalParser.parse(response.getBody());
            Integer count = 0;
            
            //Collect all external Ids from API.
            Set<String> externalIdsFromApi = new Set<String>();
            for(StreetEasyRentalParser.ListingWrapper lw : parsed.search_results.listings){
                externalIdsFromApi.add(lw.node.id);
            }
            
            //Query existing records in Salesforce.
            Set<String> existingIds = new Set<String>();
            for(Rental_Application__c rental : [SELECT Rental_ID__c FROM Rental_Application__c WHERE Rental_ID__c IN :externalIdsFromApi]){
                existingIds.add(rental.Rental_ID__c);
            }

            for (StreetEasyRentalParser.ListingWrapper lw : parsed.search_results.listings) {
                if (count >= 10) break;

                StreetEasyRentalParser.ListingNode node = lw.node;
                
                //Skipping existing rental.
                if(existingIds.contains(node.id)){
                    continue;
                }
                    
                RentalWrapper rw = new RentalWrapper();
                rw.id = node.id;
                rw.address = node.street;
                rw.state = node.state;
                rw.zip = node.zipCode;
                rw.price = node.price;
                rw.beds = node.bedroomCount;
                rw.baths = node.fullBathroomCount;
                rw.latitude = node.geoPoint != null ? node.geoPoint.latitude : null;
                rw.longitude = node.geoPoint != null ? node.geoPoint.longitude : null;
                rw.availableAt = node.availableAt;
                rw.furnished = node.furnished;
                rw.tier = node.tier;
                rw.name = 'Room in ' + node.areaName;
                
                // Extract photo URLs
                rw.photoUrls = new List<String>();
                if (node.photos != null) {
                    for (StreetEasyRentalParser.Photo p : node.photos) {
                        rw.photoUrls.add(p.url);
                    }
                }

                rentals.add(rw);
                System.debug(rw.address);
                System.debug(rw.beds);

                count++;
            }
        } else {
            throw new CalloutException('Failed API response: ' + response.getStatusCode());
        }

        return rentals;

    }
    
}