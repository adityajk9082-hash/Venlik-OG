public with sharing class LocationWrapper {
    @AuraEnabled
    public Id locationId { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String locationType { get; set; }
    @AuraEnabled
    public String description { get; set; }
    @AuraEnabled
    public Boolean isActive { get; set; }

    @AuraEnabled
    public Id parentLocationId { get; set; }
    @AuraEnabled
    public String parentLocationName { get; set; }

    @AuraEnabled
    public Id clientAccountId { get; set; }

    @AuraEnabled
    public Boolean isVendorLocation { get; set; }

    public LocationWrapper() {
        this.isActive = true;
    }

    // Constructor for Location SObject
    public LocationWrapper(Schema.Location location) {
        this.locationId = location.Id;
        this.name = location.Name;
        this.locationType = location.LocationType;
        this.description = location.Description;
        this.isActive = location.Is_Active__c != null ? location.Is_Active__c : true;
        this.isVendorLocation = false;

        // Use ONLY ParentLocation__c
        this.parentLocationId = (Id)location.get('ParentLocation__c');
        // Handle client account lookup field
        this.clientAccountId = (Id)location.get('Client_Account__c');
    }
}