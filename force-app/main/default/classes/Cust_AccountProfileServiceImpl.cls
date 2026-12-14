public without sharing class Cust_AccountProfileServiceImpl implements Cust_AccountProfileService.API {
  public Cust_AccountProfileServiceImpl() {
  }
  public AccountWrapper getAccountProfileDetails(String AccountId) {
    AccountWrapper accountWrapper = null;
    try {
      List<Account> AccountDetail = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ AccountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      if (AccountDetail != null && !AccountDetail.isEmpty()) {
        Account vendorAccount = AccountDetail[0];

        Map<String, String> statusLabels = new Map<String, String>();
        statusLabels.put('Active', 'Active');
        statusLabels.put('Inactive', 'Inactive');

        accountWrapper = new AccountWrapper(vendorAccount, statusLabels);
      }
    } catch (Exception e) {
      System.debug('Error retrieving account details: ' + e.getMessage());
      return null;
    }
    return accountWrapper;
  }

  public String updateAccountProfileInformation(
    AccountWrapper accountInformation
  ) {
    Account accountProfileDetail = new Account();
    accountProfileDetail.Name = accountInformation.name;
    accountProfileDetail.SWIFT_BIC_Code__c	 = accountInformation.swiftBicCode;
    accountProfileDetail.IBAN__c = accountInformation.iban;
    accountProfileDetail.Phone = accountInformation.Phone;
    accountProfileDetail.Website = accountInformation.Website;
    accountProfileDetail.Legal_Entity_Name__c = accountInformation.LegalEntityName;
    accountProfileDetail.ShippingStreet = accountInformation.physicalStreet;
    accountProfileDetail.ShippingCity = accountInformation.physicalCity;
    accountProfileDetail.ShippingState = accountInformation.physicalState;
    accountProfileDetail.ShippingPostalCode = accountInformation.physicalPin;
    accountProfileDetail.ShippingCountry = accountInformation.physicalCountry;
    accountProfileDetail.BillingStreet = accountInformation.remitStreet;
    accountProfileDetail.BillingCity = accountInformation.remitCity;
    accountProfileDetail.BillingState = accountInformation.remitState;
    accountProfileDetail.BillingPostalCode = accountInformation.remitPin;
    accountProfileDetail.BillingCountry = accountInformation.remitCountry;
    accountProfileDetail.Payment_Type__c = accountInformation.PaymentType;
    accountProfileDetail.Bank_Name__c = accountInformation.BankName;
    accountProfileDetail.Payment_Term__c = accountInformation.PaymentTerm;
    accountProfileDetail.Account_Type__c = accountInformation.AccountType;
    accountProfileDetail.Account_Number__c = accountInformation.AccountNumber;
    // accountProfileDetail.Account_Number__c = String.valueOf(accountInformation.AccountNumber);
    accountProfileDetail.Routing_Number__c = accountInformation.RoutingNumber;
    accountProfileDetail.Tax_ID_Type__c = accountInformation.TaxIDType;
    accountProfileDetail.X1099_Override__c = accountInformation.X1099Override;
    accountProfileDetail.Tax_Classification__c = accountInformation.TaxClassification;
    accountProfileDetail.LLC_Classification__c = accountInformation.LLCClassification;
    accountProfileDetail.Other_Tax_Classification__c = accountInformation.OtherTaxClassification;
    accountProfileDetail.Id = accountInformation.accountId;
    accountProfileDetail.Instagram__c = accountInformation.instagram;
    accountProfileDetail.Facebook__c = accountInformation.facebook;
    accountProfileDetail.LinkedIn__c = accountInformation.linkedIn;
    accountProfileDetail.Subsidiaries__c = accountInformation.subsidiaries;
    accountProfileDetail.Assessment_Requirements__c = accountInformation.assessmentRequirements;
    accountProfileDetail.Auto_Insurance_Verification_Override__c = accountInformation.autoInsuranceVerificationOverride;
    // System.debug('AccountBeforeUpdate' + JSON.serialize(accountProfileDetail));
    update accountProfileDetail;
    return accountProfileDetail.Id;
  }
}