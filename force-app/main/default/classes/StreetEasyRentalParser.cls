public class StreetEasyRentalParser {

    public class ApiResponse {
        public SearchResults search_results;
    }

    public class SearchResults {
        public List<ListingWrapper> listings;
    }

    public class ListingWrapper {
        public ListingNode node;
    }

    public class ListingNode {
        public String id;
        public String areaName;
        public String street;
        public String state;
        public String zipCode;
        public Decimal price;
        public Integer fullBathroomCount;
        public Integer bedroomCount;
        public GeoPoint geoPoint;
        public List<Photo> photos;
        public String availableAt;
        public Boolean furnished;
        public String tier;
        
    }
    
    public class Photo{
        public string key; 
        public string url;
        public string description;
    }

    public class GeoPoint {
        public Decimal latitude;
        public Decimal longitude;
    }

    public static ApiResponse parse(String jsonBody) {
        return (ApiResponse) JSON.deserialize(jsonBody, ApiResponse.class);
    }
}