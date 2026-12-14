public with sharing class VendorLocationWrapper {
  @AuraEnabled
  public String Id { get; set; }
  @AuraEnabled
  public String Name { get; set; }
  @AuraEnabled
  public String AccountId { get; set; }
  @AuraEnabled
  public String LocationName { get; set; }
  @AuraEnabled
  public String LocationId { get; set; }

  public VendorLocationWrapper() {
    // Default constructor
  }

  public VendorLocationWrapper(Vendor_Location__c location) {
    this.Id = location.Id;
    this.Name = location.Name;
    this.AccountId = location.Account__c;
    this.LocationName = location.Location__r.Name;
    this.LocationId = location.Location__c;
  }
}
