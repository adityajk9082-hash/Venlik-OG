/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_RequestHistoryCtrl {
  @AuraEnabled(cacheable=true)
  public static List<VendorRequestListWrapper> getVendorRequestList() {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      return Cust_VendorRequestService.getVendorRequestList(
        users.get(0).AccountId
      );
    } catch (Exception ex) {
      new CustomAuraHandledException().throwException(ex);
      return null;
    }
  }

  @AuraEnabled
  public static void approveVendorRequest(String vendorRequestId) {
    try {
    Vendor_Account_Creation__e  vendorEvent = new Vendor_Account_Creation__e();
    vendorEvent.Vendor_Request_Id__c = vendorRequestId;
    vendorEvent.Completed_By__c = UserInfo.getUserId();
    EventBus.publish(vendorEvent);
    System.debug('### Vendor Conversion Event published for vendorRequestId: ' + vendorRequestId);
    System.debug('#### Vendor Conversion Event published for vendorRequestId: ' + vendorEvent.Vendor_Request_Id__c);
    } catch (Exception ex) {
      new CustomAuraHandledException().throwException(ex);
    }
  }

  @AuraEnabled
public static String getvendorIdbyVendorRequestId(String vendorRequestId) {

    List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
        .selectById(
            new Set<Id>{ vendorRequestId },
            VenlinkDatabase.getWithoutSharingInstance()
        );
  String vendorId = vendorRequests[0].Account__c;
    return vendorId;
}


  @AuraEnabled
  public static String rejectVendorRequest(
    string vendorRequestId,
    String reason
  ) {
    try {
      return Cust_VendorService.rejectVendorRequest(vendorRequestId, reason);
    } catch (Exception ex) {
      new CustomAuraHandledException().throwException(ex);
      return null;
    }
  }

  @AuraEnabled(cacheable=true)
  public static VendorRequestWrapper getVendorRequestDetail(
    String vendorRequestId
  ) {
    try {
      return Cust_VendorRequestService.getVendorRequestDetails(
        vendorRequestId
      )[0];
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<VendorRequestWrapper> saveVendorRequest(VendorRequestWrapper vendorRequest) {
    try {
      return Cust_VendorRequestService.saveVendorRequest(vendorRequest);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> deleteContentDocument(
    String contentDocumentId
  ) {
    try {
      return Cust_VendorRequestService.deleteContentDocument(contentDocumentId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String getCurrentUserAccountId() {
    try {
      return UserSelector.newInstance()
          .selectById(
            new Set<Id>{ UserInfo.getUserId() },
            VenlinkDatabase.getWithoutSharingInstance()
          )[0]
        .AccountId;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void moveFile(List<String> sourceKey, string destinationKey) {
    System.debug('### sourceKey: ' + sourceKey);
    System.debug('### destinationKey: ' + destinationKey);
    try {
      Cust_AgreementService.moveFile(sourceKey, destinationKey);
    } catch (Exception ex) {
      new CustomAuraHandledException().throwException(ex);
    }
  }

  @AuraEnabled
  public static List<VendorDetailWrapper.Folder> getVendorRequestDocumentByVendorRequestId(
    String vendorRequestId
  ) {
    try {
    
      return Cust_VendorRequestService.getVendorRequestDocumentByVendorRequestId(vendorRequestId);
      
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

    @AuraEnabled
  public static List<VendorDetailWrapper.Folder> getVendorRequestDocumentsByUserSession(
    String userTempFolder
  ) {
    try {
    
      return Cust_VendorRequestService.getVendorRequestDocumentsByUserSession(userTempFolder);
      
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String saveVendorType(VendorTypeWrapper vendorType) {
      try {
        System.debug('VendorType received: ' + JSON.serialize(vendorType));
        User user = UserSelector.newInstance()
          .selectById(
            new Set<Id>{ UserInfo.getUserId() },
            VenlinkDatabase.getWithoutSharingInstance()
          )[0];
          String ClientAccountId = user.AccountId;
          Vendor_Type__c vendorTypeObj = new Vendor_Type__c();
          vendorTypeObj.Client_Account__c = ClientAccountId;
          vendorTypeObj.Name = vendorType.name;
          // vendorTypeObj.Contract_Type__c = vendorType.contractType;
          vendorTypeObj.Manager_Approval_Required_for_AVL__c = vendorType.managerApprovalRequiredforAVLc;
          vendorTypeObj.Customer_Provides_Onboarding_Docs__c = vendorType.customerProvidesOnboardingDocs;
          vendorTypeObj.Does_Vendor_Require_Agreement__c = vendorType.agreementRequired;
          vendorTypeObj.Bank_Verification_Required__c = vendorType.bankVerificationRequired;
          vendorTypeObj.IRS_Verification_Required__c = vendorType.iRSVerificationRequired;
          vendorTypeObj.Comprehensive_Due_Diligence_Required__c	 = vendorType.comprehensiveDueDiligenceRequired;
          vendorTypeObj.Health_Safety_Verification_Required__c = vendorType.healthSafetyVerificationRequired;
          vendorTypeObj.Cyber_Security_Verification_Required__c = vendorType.cyberSecurityVerificationRequired;
          vendorTypeObj.Insurance_Verification_Required__c = vendorType.insuranceVerificationRequired;
          vendorTypeObj.Accounting_Review_Before_Onboard__c = vendorType.accountingReviewBeforeOnboard;
          vendorTypeObj.Vendor_Data_Entry_in_Accounting_System__c	 = vendorType.vendorDataEntryinAccountingSystem;
          vendorTypeObj.Is_Active__c = vendorType.isActive != null ? vendorType.isActive : false;
          vendorTypeObj.IRS_Verification__c = vendorType.irsVerification != null ? vendorType.irsVerification : false;
          vendorTypeObj.Bank_Verification__c = vendorType.bankVerification != null ? vendorType.bankVerification : false;
          vendorTypeObj.Environmental_Health_and_Safety__c = vendorType.environmentalHealthandSafety != null ? vendorType.environmentalHealthandSafety : false;
          vendorTypeObj.Cyber_Security__c = vendorType.cyberSecurity != null ? vendorType.cyberSecurity : false;
          vendorTypeObj.Transportation__c = vendorType.transportation != null ? vendorType.transportation : false;
          vendorTypeObj.Regulatory__c = vendorType.regulatory != null ? vendorType.regulatory : false;
          vendorTypeObj.Permitting_Regulatory__c = vendorType.permittingAndRegulatory != null ? vendorType.permittingAndRegulatory : false;
          vendorTypeObj.Business_Registration__c = vendorType.businessRegistration != null ? vendorType.businessRegistration : false;
          vendorTypeObj.Professional_Licenses__c = vendorType.professionalLicences != null ? vendorType.professionalLicences : false;
          vendorTypeObj.Contract_to_be_executed_for_vendor_type__c = vendorType.agreementType;
          vendorTypeObj.Ownership_and_Management_Structure__c = vendorType.ownershipAndManagementStructure != null ? vendorType.ownershipAndManagementStructure : false;
          vendorTypeObj.Sanctions_and_Watchlists__c = vendorType.sanctionsWatchlist != null ? vendorType.sanctionsWatchlist : false;
          vendorTypeObj.Skip_Vendor_Request_Approval__c = vendorType.skipVendorRequestApproval != null ? vendorType.skipVendorRequestApproval : false;
          vendorTypeObj.Credit_Worthiness__c = vendorType.creditWorthiness != null ? vendorType.creditWorthiness : false;
          vendorTypeObj.Financial_Statement_Review__c = vendorType.financialStatementReview != null ? vendorType.financialStatementReview : false;
          insert vendorTypeObj;
          return 'Vendor Type saved successfully with ID: ' + vendorTypeObj.Id;
      } catch (Exception e) {
          throw new CustomAuraHandledException('Error saving Vendor Type: ' + e.getMessage());
      }
  }

  @AuraEnabled(cacheable=true)
  public static List<String> getVendorDataEntryInAccountingSystemPicklistValues() {
      List<String> picklistValues = new List<String>();
      Schema.DescribeFieldResult fieldResult = Vendor_Type__c.Vendor_Data_Entry_in_Accounting_System__c.getDescribe();
      for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
          picklistValues.add(entry.getLabel());
      }
      return picklistValues;
  }

    @AuraEnabled
    public static List<VendorTypeWrapper> getVendorTypeNames() {
        try {
            // Get current user with AccountId
            User user = UserSelector.newInstance()
                .selectById(
                    new Set<Id>{ UserInfo.getUserId() },
                    VenlinkDatabase.getWithoutSharingInstance()
                )[0];

            String clientAccountId = user.AccountId;

            // Get Vendor Types for this Account
            List<Vendor_Type__c> vendorTypes = VendorTypeSelector.newInstance()
                .selectByClientAccountId(
                    new Set<Id>{ clientAccountId },
                    VenlinkDatabase.getWithoutSharingInstance()
                );

            Set<Id> vendorTypeIds = new Set<Id>();
            for (Vendor_Type__c vt : vendorTypes) {
                vendorTypeIds.add(vt.Id);
            }

            Set<Id> usedVendorTypeIds = new Set<Id>();
            if (!vendorTypeIds.isEmpty()) {
                List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
                    .selectByVendorTypeId(
                        vendorTypeIds,
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                for (Vendor_Request__c vr : vendorRequests) {
                    usedVendorTypeIds.add(vr.Vendor_Type_Lkp__c);
                }
            }

            // Build wrapper list
            List<VendorTypeWrapper> wrapperList = new List<VendorTypeWrapper>();
            for (Vendor_Type__c vendorType : vendorTypes) {
                VendorTypeWrapper wrap = new VendorTypeWrapper(vendorType);
                if (usedVendorTypeIds.contains(vendorType.Id)) {
                    wrap.isRequested = true; // mark requested if found
                }
                wrapperList.add(wrap);
            }

            return wrapperList;
        } catch (Exception e) {
            new CustomAuraHandledException().throwException(e);
            return null;
        }
    }


   @AuraEnabled
  public static List<VendorTypeWrapper> getVendorTypeById(String vendorTypeId) {
    try {
          List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
            .selectByVendorTypeId(
              new Set<Id>{ vendorTypeId },
              VenlinkDatabase.getWithoutSharingInstance()
            );

          List<VendorTypeWrapper> wrapperList = new List<VendorTypeWrapper>();
          List<Vendor_Type__c> vendorTypes = VendorTypeSelector.newInstance()
            .selectById(
              new Set<Id>{ vendorTypeId },
              VenlinkDatabase.getWithoutSharingInstance()
            );
            
          for (Vendor_Type__c vendorType : vendorTypes) {
              wrapperList.add(new VendorTypeWrapper(vendorType, vendorRequests));
          }
          return wrapperList;
        } catch (Exception e) {
          new CustomAuraHandledException().throwException(e);
          return null;
        }
  }  

  @AuraEnabled
  public static String updateVendorTypeRecord(VendorTypeWrapper vendorType) {
      try {
          List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
            .selectByVendorTypeId(
              new Set<Id>{ vendorType.vendorTypeId },
              VenlinkDatabase.getWithoutSharingInstance()
            );
        if (vendorRequests != null && !vendorRequests.isEmpty()) {
            throw new CustomAuraHandledException('Cannot deactivate this Vendor Type because it is linked to existing Vendor Requests.');
        }

        if (vendorType == null || String.isBlank(vendorType.vendorTypeId)) {
            throw new CustomAuraHandledException('Missing Vendor Type Id');
        }
        Vendor_Type__c VendorTypeRecord = new Vendor_Type__c();
          VendorTypeRecord.Id = vendorType.vendorTypeId;
          if (vendorType.name != null) VendorTypeRecord.Name = vendorType.name;
          // if (vendorType.contractType != null) VendorTypeRecord.Contract_Type__c = vendorType.contractType;
          if (vendorType.isActive != null) VendorTypeRecord.Is_Active__c = vendorType.isActive;
          if (vendorType.managerApprovalRequiredforAVLc != null) VendorTypeRecord.Manager_Approval_Required_for_AVL__c = vendorType.managerApprovalRequiredforAVLc;
          if (vendorType.agreementRequired != null) VendorTypeRecord.Does_Vendor_Require_Agreement__c = vendorType.agreementRequired;
          if (vendorType.customerProvidesOnboardingDocs != null) VendorTypeRecord.Customer_Provides_Onboarding_Docs__c = vendorType.customerProvidesOnboardingDocs;
          if (vendorType.bankVerificationRequired != null) VendorTypeRecord.Bank_Verification_Required__c = vendorType.bankVerificationRequired;
          if (vendorType.iRSVerificationRequired != null) VendorTypeRecord.IRS_Verification_Required__c = vendorType.iRSVerificationRequired;
          if (vendorType.comprehensiveDueDiligenceRequired != null) VendorTypeRecord.Comprehensive_Due_Diligence_Required__c	 = vendorType.comprehensiveDueDiligenceRequired;
          if (vendorType.healthSafetyVerificationRequired != null) VendorTypeRecord.Health_Safety_Verification_Required__c = vendorType.healthSafetyVerificationRequired;
          if (vendorType.cyberSecurityVerificationRequired != null) VendorTypeRecord.Cyber_Security_Verification_Required__c = vendorType.cyberSecurityVerificationRequired;
          if (vendorType.insuranceVerificationRequired != null) VendorTypeRecord.Insurance_Verification_Required__c = vendorType.insuranceVerificationRequired;
          if (vendorType.accountingReviewBeforeOnboard != null) VendorTypeRecord.Accounting_Review_Before_Onboard__c = vendorType.accountingReviewBeforeOnboard;
          if (vendorType.vendorDataEntryinAccountingSystem != null) VendorTypeRecord.Vendor_Data_Entry_in_Accounting_System__c	 = vendorType.vendorDataEntryinAccountingSystem;
          if (vendorType.irsVerification != null) VendorTypeRecord.IRS_Verification__c = vendorType.irsVerification;
          if (vendorType.bankVerification != null) VendorTypeRecord.Bank_Verification__c = vendorType.bankVerification;
          if (vendorType.environmentalHealthandSafety != null) VendorTypeRecord.Environmental_Health_and_Safety__c = vendorType.environmentalHealthandSafety;
          if (vendorType.cyberSecurity != null) VendorTypeRecord.Cyber_Security__c = vendorType.cyberSecurity;
          if (vendorType.transportation != null) VendorTypeRecord.Transportation__c = vendorType.transportation;
          if (vendorType.regulatory != null) VendorTypeRecord.Regulatory__c = vendorType.regulatory;
          if (vendorType.agreementType != null) VendorTypeRecord.Contract_to_be_executed_for_vendor_type__c = vendorType.agreementType;
          if (vendorType.permittingAndRegulatory != null) VendorTypeRecord.Permitting_Regulatory__c = vendorType.permittingAndRegulatory;
          if (vendorType.businessRegistration != null) VendorTypeRecord.Business_Registration__c = vendorType.businessRegistration;
          if (vendorType.professionalLicences != null) VendorTypeRecord.Professional_Licenses__c = vendorType.professionalLicences;
          if (vendorType.ownershipAndManagementStructure != null) VendorTypeRecord.Ownership_and_Management_Structure__c = vendorType.ownershipAndManagementStructure;
          if (vendorType.sanctionsWatchlist != null) VendorTypeRecord.Sanctions_and_Watchlists__c = vendorType.sanctionsWatchlist;
          if (vendorType.skipVendorRequestApproval != null) VendorTypeRecord.Skip_Vendor_Request_Approval__c = vendorType.skipVendorRequestApproval;
          if (vendorType.creditWorthiness != null) VendorTypeRecord.Credit_Worthiness__c = vendorType.creditWorthiness;
          if (vendorType.financialStatementReview != null) VendorTypeRecord.Financial_Statement_Review__c = vendorType.financialStatementReview;
          update VendorTypeRecord;
          return 'Vendor Type updated successfully with ID: ' + vendorType.vendorTypeId;
      } catch (CustomAuraHandledException e) {
        throw e;
      } catch (Exception e) {
          throw new CustomAuraHandledException('Error updating Vendor Type: ' + e.getMessage());
      }
  }

   @AuraEnabled
  public static List<VendorDetailWrapper.Folder> getVendorRequestAgreementDocumentsByUserSession(
     String userTempFolder
  ) {
    try {
    
      return Cust_VendorRequestService.getVendorRequestAgreementDocumentsByUserSession(userTempFolder);
      
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

    @AuraEnabled
  public static List<VendorRequestWrapper.VendorWrapper> checkDuplicateVendorName(VendorRequestWrapper vendorRequest) {
    try {
            return Cust_VendorRequestService.checkDuplicateVendorName(vendorRequest);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
}
