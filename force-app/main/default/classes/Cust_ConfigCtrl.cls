public without sharing class Cust_ConfigCtrl {
  @AuraEnabled
  public static List<String> getVendorTypeForCustomers(){
    try {
        List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      String accountId = users[0].AccountId;
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ accountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        List<String> vendorTypes = new List<String>();
        if (accounts[0].Applicable_Vendor_Types__c != null) {
          for (String vendorType : accounts[0].Applicable_Vendor_Types__c.split(';')) {
            String trimmedType = vendorType.trim();
            if (!String.isBlank(trimmedType)) {
              vendorTypes.add(trimmedType);
            }
          }
        }
        return vendorTypes;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<String> getApplicableAgreementTypeForCustomer(){
    try {
        List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      String accountId = users[0].AccountId;
      
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ accountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        List<String> agreementTypes = new List<String>();
        if (accounts[0].Applicable_Agreement_Types__c != null) {
          for (String agreementType : accounts[0].Applicable_Agreement_Types__c.split(';')) {
            String trimmedType = agreementType.trim();
            if (!String.isBlank(trimmedType)) {
              agreementTypes.add(trimmedType);
            }
          }
        }
        return agreementTypes;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<String> getApplicableOnboardingDocumentsForCustomer(){
    try {
        List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      String accountId = users[0].AccountId;
      
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ accountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        List<String> onboardingDocuments = new List<String>();
        if (accounts[0].Required_Onboarding_Documents__c != null) {
          for (String onboardingDocument : accounts[0].Required_Onboarding_Documents__c.split(';')) {
            String trimmedDocument = onboardingDocument.trim();
            if (!String.isBlank(trimmedDocument)) {
              onboardingDocuments.add(trimmedDocument);
            }
          }
        }
        return onboardingDocuments;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<String> getCustomerPaymentType(){
    try {
        List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        
      // Check if current user was found
      if (users.isEmpty()) {
        return new List<String>();
      }
      
      String accountId = users[0].AccountId;
      
      // Check if user has an associated account
      if (String.isBlank(accountId)) {
        return new List<String>();
      }
      
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ accountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        List<String> customerPaymentTypes = new List<String>();
        
        // Check if account was found before accessing it
        if (!accounts.isEmpty() && accounts[0].Customer_Payment_Type__c != null) {
          for (String customerPaymentType : accounts[0].Customer_Payment_Type__c.split(';')) {
            String trimmedType = customerPaymentType.trim();
            if (!String.isBlank(trimmedType)) {
              customerPaymentTypes.add(trimmedType);
            }
          }
        }
        return customerPaymentTypes;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }


  @AuraEnabled
  public static List<String> getApplicableAgreementTypeByVendorId( Id vendorId){
    try {
      List<Account> vendorAccounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithSharingInstance()
        );
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorAccounts[0].Client_Account__c },
          VenlinkDatabase.getWithSharingInstance()
        );
        List<String> agreementTypes = new List<String>();
        if (accounts[0].Applicable_Agreement_Types__c != null) {
          for (String agreementType : accounts[0].Applicable_Agreement_Types__c.split(';')) {
            String trimmedType = agreementType.trim();
            if (!String.isBlank(trimmedType)) {
              agreementTypes.add(trimmedType);
            }
          }
        }
        return agreementTypes;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
}