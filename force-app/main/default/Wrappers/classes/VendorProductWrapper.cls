public with sharing class VendorProductWrapper {
  @AuraEnabled
  public String Id { get; set; }
  @AuraEnabled
  public String Name { get; set; }
  @AuraEnabled
  public String Category { get; set; }
  @AuraEnabled
  public String VenlinkProduct { get; set; }
  @AuraEnabled
  public String AccountId { get; set; } // Added AccountId property

  // Default constructor
  public VendorProductWrapper() {
  }

  // Parameterized constructor
  public VendorProductWrapper(Vendor_Product__c product) {
    this.Id = product.Id;
    this.Category = product.Product_Category__c;
    this.Name = product.Venlink_Product__r.Name;
    this.VenlinkProduct = product.Venlink_Product__c;
    this.AccountId = product.Account__c; // Assuming 'Account__c' is the field for the Account relationship
  }
}
