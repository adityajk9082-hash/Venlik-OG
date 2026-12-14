/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-17-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class AccountWrapper {
  @AuraEnabled
  public Id accountId { get; set; }
  @AuraEnabled
  public String accountStatus { get; set; }
  @AuraEnabled
  public List<Id> caseIds { get; set; }
  @AuraEnabled
  public String name { get; set; }
  @AuraEnabled
  public String Phone { get; set; }
  @AuraEnabled
  public String Website { get; set; }
  @AuraEnabled
  public String LegalEntityName { get; set; }
  @AuraEnabled
  public String ClientVendorCodeNumber { get; set; }
  @AuraEnabled
  public String PaymentType { get; set; }
  @AuraEnabled
  public String BankName { get; set; }
  @AuraEnabled
  public String PaymentTerm { get; set; }
  @AuraEnabled
  public String AccountType { get; set; }
  @AuraEnabled
  public String AccountNumber { get; set; }
  @AuraEnabled
  public String RoutingNumber { get; set; }
  @AuraEnabled
  public String TaxIDType { get; set; }
  @AuraEnabled
  public String X1099Override { get; set; }
  @AuraEnabled
  public String TaxClassification { get; set; }
  @AuraEnabled
  public String LLCClassification { get; set; }
  @AuraEnabled
  public String OtherTaxClassification { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String remitStreet { get; set; }
  @AuraEnabled
  public String remitCity { get; set; }
  @AuraEnabled
  public String remitState { get; set; }
  @AuraEnabled
  public String remitPin { get; set; }
  @AuraEnabled
  public String physicalStreet { get; set; }
  @AuraEnabled
  public String physicalCity { get; set; }
  @AuraEnabled
  public String physicalState { get; set; }
  @AuraEnabled
  public String physicalPin { get; set; }
  @AuraEnabled
  public String physicalCountry { get; set; }
  @AuraEnabled
  public String remitCountry { get; set; }
  @AuraEnabled
  public String instagram { get; set; }
  @AuraEnabled
  public String linkedIn { get; set; }
  @AuraEnabled
  public String facebook { get; set; }
  @AuraEnabled
  public String vendorType { get; set; }
  @AuraEnabled
  public String subsidiaries { get; set; }
  @AuraEnabled
  public String assessmentRequirements { get; set; }
  @AuraEnabled
  public String autoInsuranceVerificationOverride { get; set; }
  @AuraEnabled
  public String iban { get; set; }
  @AuraEnabled
  public String swiftBicCode { get; set; }
  @AuraEnabled
  public List<String> vendorLocationNames { get; set; }
  @AuraEnabled
  public List<String> vendorProduct { get; set; }
  public AccountWrapper() {
  }

  public AccountWrapper(Account account, Map<String, String> statusLabels) {
    this.accountId = account.Id;
    this.accountStatus = statusLabels.get(account.Account_Status__c);
    this.caseIds = new List<Id>();
    this.name = account.Name;
    this.status = account.Status__c;
    this.vendorLocationNames = new List<String>();
    this.vendorProduct = new List<String>();
    this.Phone = account.Phone;
    this.Website = account.Website;
    // this.LegalEntityName = account.Legal_Entity_Name__c;
    this.ClientVendorCodeNumber = account.Client_Vendor_Code_Number__c;
    this.PaymentType = account.Payment_Type__c;
    this.BankName = account.Bank_Name__c;
    // this.PaymentTerm = account.Payment_Term__c;
    // this.AccountType = account.Account_Type__c;
    this.AccountNumber = account.Account_Number__c;
    // this.RoutingNumber = account.Routing_Number__c;
    // this.TaxIDType = account.Tax_ID_Type__c;
    this.X1099Override = account.X1099_Override__c;
    // this.TaxClassification = account.Tax_Classification__c;
    // this.LLCClassification = account.LLC_Classification__c;
    // this.OtherTaxClassification = account.Other_Tax_Classification__c;
    this.physicalStreet = account.ShippingStreet;
    this.physicalCity = account.ShippingCity;
    this.physicalState = account.ShippingState;
    this.physicalPin = account.ShippingPostalCode;
    this.remitStreet = account.BillingStreet;
    this.remitCity = account.BillingCity;
    this.remitState = account.BillingState;
    this.remitPin = account.BillingPostalCode;
    this.physicalCountry = account.ShippingCountry;
    this.remitCountry = account.BillingCountry;
    this.instagram = account.Instagram__c;
    this.linkedIn = account.LinkedIn__c;
    this.vendorType = account.Vendor_Type_Text__c;
    this.facebook = account.Facebook__c;
    this.subsidiaries = account.Subsidiaries__c;
    this.assessmentRequirements = account.Assessment_Requirements__c;
    this.autoInsuranceVerificationOverride = account.Auto_Insurance_Verification_Override__c;
    this.iban = account.IBAN__c;
    this.swiftBicCode = account.SWIFT_BIC_Code__c;
    
    for (Case c : account.Cases) {
      this.caseIds.add(c.Id);
    }

    for (Vendor_Location__c location : account.Vendor_Locations__r) {
      this.vendorLocationNames.add(location.Location__r.Name);
    }

    for (Vendor_Product__c product : account.Vendor_Products__r) {
      this.vendorProduct.add(product.Product__r.Name);
    }
  }
}
