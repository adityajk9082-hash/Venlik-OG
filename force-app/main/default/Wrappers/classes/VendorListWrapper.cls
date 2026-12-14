/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 03-11-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
global class VendorListWrapper implements Comparable {
  @AuraEnabled
  global Id accountId { get; set; }
  @AuraEnabled
  global String accountStatus { get; set; }
  @AuraEnabled
  global String registrationStatus { get; set; }
  @AuraEnabled
  global boolean isFavAccount { get; set; }
  @AuraEnabled
  global String clientVendorId { get; set; }
  @AuraEnabled
  global String clientVendorName { get; set; }
  @AuraEnabled
  global String overallAccountCompliance { get; set; }
  @AuraEnabled
  global String name { get; set; }
  @AuraEnabled
  global String status { get; set; }
  @AuraEnabled
  global List<String> vendorLocationNames { get; set; }
  @AuraEnabled
  global List<String> vendorProduct { get; set; }
  @AuraEnabled
  global String billingCity { get; set; }
  @AuraEnabled
  global String billingPostalCode { get; set; }
  @AuraEnabled
  global String complianceStatus { get; set; }
  @AuraEnabled
  global String billingState { get; set; }
  @AuraEnabled
  global String billingStreet { get; set; }
  @AuraEnabled
  global String billingCountry { get; set; }
  @AuraEnabled
  global String overAllComplianceStatus { get; set; }
  @AuraEnabled
  global Integer caseCount { get; set; }
  @AuraEnabled
  global DateTime createdDate { get; set; }
  @AuraEnabled
  global Boolean isVendorRequest { get; set; }
  @AuraEnabled
  global String CertificialRequestId { get; set; }
  @AuraEnabled
  global String PolicyRequestId { get; set; }

  global VendorListWrapper(
    Account account,
    Boolean isFavAccount,
    Map<String, String> statusLabels,
    List<Vendor_Product__c> vendorProducts,
    List<Vendor_Location__c> vendorLocations,
    Integer caseCount
  ) {
    this.accountId = account.Id;
    this.isFavAccount = isFavAccount;
    this.accountStatus = statusLabels.get(account.Account_Status__c) != null
      ? statusLabels.get(account.Account_Status__c)
      : account.Account_Status__c;
   /* this.overallAccountCompliance = 'Verified';
    if (
      account.Overall_Account_Compliance__c == null ||
      account.Overall_Account_Compliance__c == 'Non-Compliant' ||
      account.Overall_Account_Compliance__c == 'Expired' ||
      account.Overall_Account_Compliance__c == 'Pending Agent Response' ||
      account.Overall_Account_Compliance__c == 'Missing Agent Contact'
    ) {
      this.overallAccountCompliance = 'High Risk';
    } */

    this.overallAccountCompliance = account.Status__c;
    
    this.name = account.Name;
    this.clientVendorName = account.Client_Account__r.Name;
    this.status = account.Status__c;
    this.registrationStatus = account.Registration_Status__c;
    // this.CertificialRequestId = account.Certificial_Request_Id__c;
    // this.PolicyRequestId = account.PolicyRequestId__c;
    this.vendorLocationNames = new List<String>();
    this.vendorProduct = new List<String>();
    this.billingCity = account.BillingCity;
    this.billingPostalCode = account.BillingPostalCode;
    // this.complianceStatus = account.Compliance_Status__c;
    this.clientVendorId = account.Client_Vendor_Code_Number__c;
    this.overAllComplianceStatus = account.Overall_Account_Compliance__c;
    this.billingState = account.BillingState;
    this.billingStreet = account.BillingStreet;
    this.billingCountry = account.BillingCountry;
    // this.caseCount = caseCount == null ? 0 : caseCount;
    this.caseCount = 0; //TODO: Uncomment the above line.
    this.createdDate = account.CreatedDate;

    if (vendorLocations != null && !vendorLocations.isEmpty()) {
      for (Vendor_Location__c location : vendorLocations) {
        this.vendorLocationNames.add(location.Location__r.Name);
      }
    }

    if (vendorProducts != null && !vendorProducts.isEmpty()) {
      for (Vendor_Product__c product : vendorProducts) {
        this.vendorProduct.add(product.Venlink_Product__r.Name);
      }
    }
  }

  global VendorListWrapper(
    Vendor_Request__c vendorRequest,
    Map<String, String> statusLabels,
    List<Vendor_Product__c> vendorProducts,
    List<Vendor_Location__c> vendorLocations
  ) {
    this.accountId = vendorRequest.Id;

    this.name = vendorRequest.Account_Name__c;
    this.overallAccountCompliance = '';
    // this.overallAccountCompliance = 'Caution';

    this.createdDate = vendorRequest.CreatedDate;
    this.isVendorRequest = true;
    this.accountStatus = statusLabels.get(vendorRequest.Request_Status__c) !=
      null
      ? statusLabels.get(vendorRequest.Request_Status__c)
      : vendorRequest.Request_Status__c;

    this.vendorLocationNames = new List<String>();
    this.vendorProduct = new List<String>();

    if (vendorLocations != null && !vendorLocations.isEmpty()) {
      for (Vendor_Location__c location : vendorLocations) {
        this.vendorLocationNames.add(location.Location__r.Name);
      }
    }

    if (vendorProducts != null && !vendorProducts.isEmpty()) {
      for (Vendor_Product__c product : vendorProducts) {
        this.vendorProduct.add(product.Venlink_Product__r.Name);
      }
    }
  }

  global VendorListWrapper(
    Vendor_Request__c vendorRequest,
    Map<String, String> statusLabels,
    List<Vendor_Request_Service__c> vendorProducts,
    List<Vendor_Request_Location__c> vendorLocations
  ) {
    this.accountId = vendorRequest.Id;

    this.name = vendorRequest.Account_Name__c;
    this.overallAccountCompliance = '';
    this.createdDate = vendorRequest.CreatedDate;
    this.isVendorRequest = true;
    this.accountStatus = statusLabels.get(vendorRequest.Request_Status__c) !=
      null
      ? statusLabels.get(vendorRequest.Request_Status__c)
      : vendorRequest.Request_Status__c;

    this.vendorLocationNames = new List<String>();
    this.vendorProduct = new List<String>();

    if (vendorLocations != null && !vendorLocations.isEmpty()) {
      for (Vendor_Request_Location__c location : vendorLocations) {
        this.vendorLocationNames.add(location.Vendor_Location__r.Name);
      }
    }

    if (vendorProducts != null && !vendorProducts.isEmpty()) {
      for (Vendor_Request_Service__c product : vendorProducts) {
        this.vendorProduct.add(product.Venlink_Product__r.Name);
      }
    }
  }

  global Integer compareTo(Object other) {
    VendorListWrapper otherVendor = (VendorListWrapper) other;

    if (this.createdDate == null) {
      return 1;
    }

    if (otherVendor.createdDate == null) {
      return -1;
    }

    if (this.createdDate == otherVendor.createdDate) {
      return 0;
    }

    if (this.createdDate > otherVendor.createdDate) {
      return -1;
    }

    return 1;
  }
}