/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-14-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_VendorCtrl {
  @AuraEnabled
  public static List<VendorListWrapper> getVendors(String requestStr) {
    System.debug('vendors---------------------------++' + requestStr);
    try {
      Cust_VendorService.VendorListRequest request = null;
      // Debug: Start of the method
      if (requestStr != null) {
        request = (Cust_VendorService.VendorListRequest) JSON.deserialize(
          requestStr,
          Cust_VendorService.VendorListRequest.class
        );
      }
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      request.customerId = users[0].AccountId;
      List<VendorListWrapper> vendorListWrapper = Cust_VendorService.getAssociatedVendors(
        request
      );
      if (
        request.locations.isEmpty() &&
        request.vendorTypes.isEmpty() &&
        request.services.isEmpty() &&
        request.accountStatus.isEmpty() &&
        request.onboardingStatus.isEmpty() &&
        request.coiStatus.isEmpty() &&
        request.contractStatus.isEmpty() &&
        (request.venlinkStatus.contains('High Risk') ||
        request.venlinkStatus.isEmpty())
      ) {
        List<VendorListWrapper> vendorRequestList = Cust_VendorRequestService.getVendorRequestListForVendors(
          users[0].AccountId
        );
        vendorListWrapper.addAll(vendorRequestList);
        vendorListWrapper.sort();
      }
      return vendorListWrapper;
    } catch (Exception e) {
      System.debug('Exception in getVendors method: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String checkPaymentTypeForClientAccount() {
    try {
         User user = UserSelector.newInstance()
                .selectById(
                    new Set<Id>{ UserInfo.getUserId() },
                    VenlinkDatabase.getWithoutSharingInstance()
                )[0];

            String clientAccountName = user.Account.Name;
        if (clientAccountName != null) {
            // List<Account> accounts = AccountSelector.newInstance()
            //     .selectByIds(
            //         new Set<Id>{ clientAccountId },
            //         VenlinkDatabase.getWithoutSharingInstance()
            //     );
            // if (!accounts.isEmpty()) {
                // return accounts[0].Name; 
                return clientAccountName;
            // }
        }
        return null;
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
    }
  }

  @AuraEnabled
  public static VendorDetailWrapper getVendorDetail(String vendorId) {
    try {
      return Cust_VendorService.getVendorDetails(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled(cacheable=true)
  public static String getVeriforceContractorId(Id vendorId) {
    try {
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      return !accounts.isEmpty() ? accounts[0].Veriforce_Contractor_ID__c : null;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<AccountContactRelationWrapper> getVendorContacts(String vendorId) {
    try {
      return Cust_VendorService.getContactsByVendorId(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<ContactWrapper> checkContactOnParent(ContactWrapper contactWrapper) {
    try {
      return Cust_VendorService.checkContactOnParent(contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
@AuraEnabled
public static Boolean createOrDeleteFavouriteAccount(Boolean isFavAccount, Id accountId, Id userId) {
    try {
        return Cust_VendorService.createOrDeleteFavouriteAccount(isFavAccount, accountId, userId);
    } catch (Exception ex) {
        throw new CustomAuraHandledException('Error while updating favourite account: ' + ex.getMessage());
    }
}

  @AuraEnabled
  public static Map<String, Object> getContactbyId(String contactId, ContactWrapper contactWrapper) {
      try {
      return Cust_VendorService.getContactbyId(contactId, contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String saveExistingContact(String contactId , String AccountId , String contactType) {
    try {
      return Cust_VendorService.saveExistingContact(contactId, AccountId, contactType);
    } catch (Exception e) {
      throw new CustomAuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static String updateExistingContactOnParent(String contactId , ContactWrapper contactWrapper) {
    try {
      return Cust_VendorService.updateExistingContactOnParent(contactId, contactWrapper);
    } catch (Exception e) {
      throw new CustomAuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static List<BActionItemsWrapper> getActionItemsByVendorId(
    String vendorId
  ) {
    try {
      return Cust_VendorService.getActionItemsByVendorId(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void addContactAgentForVendor(
    String vendorId,
    String contactId
  ) {
    try {
      Cust_VendorService.addContactAgentForVendor(
        vendorId,
        new Set<Id>{ contactId }
      );
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static void changeContactAgentForVendor(
    String vendorId,
    String contactId,
    string oldContactId
  ) {
    try {
      Cust_VendorService.changeContactAgentForVendor(
        vendorId,
        contactId,
        oldContactId
      );
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static List<AccountContactRelationWrapper> getInActiveInsuranceBrokerContacts(
    String vendorId
  ) {
    try {
      //List<ContactWrapper> conWrapper = new List<ContactWrapper>();
      List<AccountContactRelationWrapper> acrWrapper = new List<AccountContactRelationWrapper>();
      // Old Contact query approach - commented out
      // List<Contact> contacts = ContactSelector.newInstance()
      //   .selectByAccountIdWithInActiveInsuranceBroker(
      //     new Set<Id>{ vendorId },
      //     VenlinkDatabase.getWithoutSharingInstance()
      //   );
      // for (Contact con : contacts) {
      //   conWrapper.add(new ContactWrapper(con));
      // }
      
      // New ACR approach
      List<AccountContactRelation> accountContactRelations = AccountContactRelationSelector.newInstance()
        .getAccountContactFromVendorIdAndContactType(
          new Set<Id>{ vendorId },
          new Set<String>{ 'Insurance Broker' },
          VenlinkDatabase.getWithoutSharingInstance()
        );

      // Filter for inactive contacts
      for (AccountContactRelation acr : accountContactRelations) {
        if (!acr.IsActive) {
          acrWrapper.add(new AccountContactRelationWrapper(acr));
        }
      }
      system.debug('### acrWrapper Inactive: ' + acrWrapper);
      return acrWrapper;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<AccountContactRelationWrapper> getActiveInsuranceBrokerContacts(
    String vendorId
  ) {
    try {
      //List<ContactWrapper> conWrapper = new List<ContactWrapper>();

      List<AccountContactRelationWrapper> acrWrapper = new List<AccountContactRelationWrapper>();
      // Old Contact query approach - commented out
      // List<Contact> contacts = ContactSelector.newInstance()
      //   .selectByAccountIdWithActiveInsuranceBroker(
      //     new Set<Id>{ vendorId },
      //     VenlinkDatabase.getWithoutSharingInstance()
      //   );
      // for (Contact con : contacts) {
      //   conWrapper.add(new ContactWrapper(con));
      // }
      
      // New ACR approach - 
      List<AccountContactRelation> accountContactRelations = AccountContactRelationSelector.newInstance()
        .getAccountContactFromVendorIdAndContactType(
          new Set<Id>{ vendorId },
          new Set<String>{ 'Insurance Broker' },
          VenlinkDatabase.getWithoutSharingInstance()
        );

      // Filter for active contacts
      for (AccountContactRelation acr : accountContactRelations) {
        if (acr.IsActive) {
          //conWrapper.add(new ContactWrapper(acr.Contact));
          acrWrapper.add(new AccountContactRelationWrapper(acr));
        }
      }
      system.debug('### acrWrapper Active: ' + acrWrapper);
      return acrWrapper;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<VendorDetailWrapper.Document> getContentVersionRecord(
    List<Id> contentDocumentIds
  ) {
    try {
      return Cust_VendorService.getContentVersionRecord(contentDocumentIds);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<VendorDetailWrapper.Document> getVendorDocuments(
    String vendorId
  ) {
    try {
      return Cust_VendorService.getVendorDocuments(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static map<String, Object> saveVendorContact(
    ContactWrapper contactWrapper
  ) {
    try {
      return Cust_VendorService.saveVendorContact(contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static map<String, Object> saveNewVendorContact(
    ContactWrapper contactWrapper
  ) {
    try {
      return Cust_VendorService.saveNewVendorContact(contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static map<String, Object> showExistingContact(
    ContactWrapper contactWrapper
  ) {
    try {
      return Cust_VendorService.showExistingContact(contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> checkAcrOnSameVendorAccount(
    String email, String accountId
  ) {
    try {
      return Cust_VendorService.checkAcrOnSameVendorAccount(email, accountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> saveInsuranceBrokerContact(
    ContactWrapper contactWrapper
  ) {
    try {
      return Cust_VendorService.saveInsuranceBrokerContact(contactWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> getInsuranceBrokerContactForEdit(
    String contactId,
    String vendorAccountId
  ) {
    try {
      return Cust_VendorService.getInsuranceBrokerContactForEdit(contactId, vendorAccountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> getContactByEmail(String email) {
    try {
      return Cust_VendorService.getContactByEmail(email);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void enrollForVendor(String vendorId) {
    try {
      Account vendor = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];
      if (vendor.Certificial_Request_Id__c != null) {
        throw new CustomException('Vendor is already enrolled');
      }

      // List<Contact> contacts = ContactSelector.newInstance()
      //   .selectByAccountIdWithType(
      //     new Set<Id>{ vendorId },
      //     'Insurance Broker',
      //     VenlinkDatabase.getWithoutSharingInstance()
      //   );

      // if (contacts.isEmpty()) {
      //   throw new CustomException(
      //     'Broker not found. Please add broker on Vendor.'
      //   );
      // }
List<AccountContactRelation> accountContactRelations =
    AccountContactRelationSelector.newInstance()
    .getAccountContactFromVendorIdAndContactType(
        new Set<Id>{ vendorId },
        new Set<String>{ 'Insurance Broker' },
        VenlinkDatabase.getWithoutSharingInstance()
    );


      if (accountContactRelations.isEmpty()) {
        throw new CustomException(
          'Broker not found. Please add broker on Vendor.'
        );
      }


      Cust_VendorService.enrollVendor(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static List<Insurance__c> getInsuranceByAccountId(String accountId) {
    try {
      return InsuranceSelector.newInstance()
        .selectByAccountId(new Set<Id>{accountId}, VenlinkDatabase.getWithoutSharingInstance());
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<InsuranceRequirementWrapper> getInsuranceRequirementsByVendorId(String vendorId) {
    try {
      List<Insurance_Requirement__c> requirements = InsuranceRequirementSelector.newInstance()
        .selectByVendorId(new Set<Id>{vendorId}, VenlinkDatabase.getWithoutSharingInstance());
      
      List<InsuranceRequirementWrapper> wrappers = new List<InsuranceRequirementWrapper>();
      for (Insurance_Requirement__c requirement : requirements) {
        wrappers.add(new InsuranceRequirementWrapper(requirement));
      }
      return wrappers;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> uploadCOI(String vendorId, String fileName, String base64Data) {
    system.debug('### fileName---------: ' + fileName);

    try {
      Blob fileBody = EncodingUtil.base64Decode(base64Data);
      system.debug('### fileName---------: ' + fileName);

      String jsonResponse = new Cust_VendorService().uploadCOI(vendorId, fileName, fileBody);
      system.debug('JSON Response: ' + jsonResponse);
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
      system.debug('responseMap: ' + responseMap);
          
      return responseMap;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static VendorRequestWrapper getVendorRequestDetails(String vendorId) {
    try {
      return Cust_VendorRequestService.getVendorRequestForVendor(vendorId)[0];
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  // Product-related methods
  @AuraEnabled
  public static List<VenlinkProductWrapper> getProductNames() {
    try {
      return Cust_VendorService.getProductNames();
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled  
  public static String saveProduct(VenlinkProductWrapper product) {
    try {
      return Cust_VendorService.saveProduct(product);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String updateProductRecord(VenlinkProductWrapper product) {
    try {
      return Cust_VendorService.updateProductRecord(product);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> saveCategory(String categoryJson) {
    try {
      CategoryWrapper categoryWrapper = (CategoryWrapper) JSON.deserialize(categoryJson, CategoryWrapper.class);
      return Cust_VendorService.saveCategory(categoryWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<NotesWrapper> getAssociatedNotesForAccount(Id accountId) {
    try {
      return Cust_VendorService.getAssociatedNotesForAccount(accountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
  @AuraEnabled
  public static Id creatNewNoteForAccount(NotesWrapper notesWrapper) {
    try {
      return Cust_VendorService.creatNewNoteForAccount(notesWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
  @AuraEnabled
  public static void deleteAssessmentRecord(String recordId, String accountId) {
    try {
      Cust_VendorService.deleteAssessmentRecord(recordId, accountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }
  @AuraEnabled
  public static Id createNewTaskForAccount(BActionItemsWrapper task) {
    try {
      return Cust_VendorService.createNewTaskForAccount(task);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
 @AuraEnabled
  public static Id createNewTaskForContractNegotiation(BActionItemsWrapper task) {
    try {
      return Cust_VendorService.createNewTaskForContractNegotiation(task);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
 @AuraEnabled
  public static Id createNewTaskForContractNegotiationApproval(BActionItemsWrapper task) {
    try {
      return Cust_VendorService.createNewTaskForContractNegotiationApproval(task);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
  @AuraEnabled
  public static Id saveVendorAccountInformation(
    VendorDetailWrapper vendorDetailWrapper
  ) {
    try {
      return Cust_VendorService.saveVendorAccountInformation(
        vendorDetailWrapper
      );
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

    /**
   * Get AccountContactRelation records for a specific Contact
   * @param contactId The Contact Id to query relations for
   * @return List of AccountContactRelation with Account details
   */
  @AuraEnabled(cacheable=true)
  public static List<AccountContactRelation> getAccountContactRelations(Id contactId) {
      try {
          return [
              SELECT Id, AccountId, Account.Name, Account.Client_Account__r.Name 
              FROM AccountContactRelation 
              WHERE ContactId = :contactId AND Account.RecordType.Name = 'Vendor'
              ORDER BY Account.Name ASC
          ];
      } catch (Exception e) {
          throw new CustomAuraHandledException('Error retrieving account relations: ' + e.getMessage());
      }
  }

  /**
   * Resend vendor registration link for a specific Account and Contact combination
   * @param contactId The Contact Id
   * @param accountId The specific Account Id to send the registration link for
   * @return Success or error message
   */
  @AuraEnabled
  public static String resendVendorRegistrationLinkByAccount(Id contactId, Id accountId) {
      try {
          // Get the Ruby App Base URL
          String rubyAppBaseUrl = Cust_KeyValueHelper.getTextValueForJS('Ruby_App_Base_Url');
          String accountUpdatedUrl = Cust_KeyValueHelper.getTextValueForJS('Webhook_Url_Invite_Vendor');
  
          // Construct the webhook URL
          String webhookUrl = rubyAppBaseUrl + accountUpdatedUrl;
  
          // Query the specific Account for the given accountId
          List<Account> account = [
              SELECT Id, Vendor_ID__c, Vendor_Request__c, Client_Account__c
              FROM Account 
              WHERE Id = :accountId 
              LIMIT 1
          ];

          if (account.isEmpty()) {
              return 'No account found for the given account ID.';
          }

          // Verify that the contact is related to this account
          List<AccountContactRelation> relations = [
              SELECT Id 
              FROM AccountContactRelation 
              WHERE ContactId = :contactId AND AccountId = :accountId 
              LIMIT 1
          ];

          if (relations.isEmpty()) {
              return 'Contact is not associated with the selected account.';
          }
  
          Map<String, Object> payload = new Map<String, Object>();
          payload.put('vendor_id__c', account[0].Vendor_ID__c);
          payload.put('client_account__c', account[0].Client_Account__c);
          payload.put('vendor_request__c', account[0].Vendor_Request__c);
          payload.put('contact_id__c', contactId);
          payload.put('id', accountId);

          // Wrap in a list to send as array
          List<Map<String, Object>> payloadList = new List<Map<String, Object>>();
          payloadList.add(payload);

          // Serialize the list (array)
          String jsonPayload = JSON.serialize(payloadList);
  
          // Send the webhook
          // VenlinkWebhook.sendWebhook(webhookUrl, jsonPayload);
  
          return 'Vendor registration link sent successfully for account: ' + account[0].Id;
      } catch (Exception e) {
          throw new CustomAuraHandledException('Error sending registration link: ' + e.getMessage());
      }
  }

  @AuraEnabled
  public static Id saveVendorProduct(
    VendorProductWrapper vendorProductWrapper
  ) {
    try {
      return Cust_VendorService.saveVendorProduct(vendorProductWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Id saveProductLocation(
    VendorLocationWrapper vendorLocationWrapper
  ) {
    try {
      return Cust_VendorService.saveProductLocation(vendorLocationWrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void deleteVendorProducts(List<Id> productIds) {
    try {
      Cust_VendorService.deleteVendorProducts(productIds);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static void deleteVendorLocations(List<Id> locationIds) {
    try {
      Cust_VendorService.deleteVendorLocations(locationIds);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static List<VendorDetailWrapper.Folder> getVendorDocumentsByVendorId(
    Id vendorId
  ) {
    try {
      return Cust_VendorService.getVendorDocumentsByVendorId(vendorId);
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
      Cust_VendorService.moveFile(sourceKey, destinationKey);
    } catch (Exception ex) {
      new CustomAuraHandledException().throwException(ex);
    }
  }

  @AuraEnabled
  public static string getBasePathToUploadAssessmentFiles(String vendorId) {
    try {
      Account vendor = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];


      if (vendor.Client_Account__r.S3_Bucket_Folder_Name__c == null) {
        throw new CustomException('S3 bucket Name not found');
      }
      return 'vendor_documents/' +
        vendor.Client_Account__r.S3_Bucket_Folder_Name__c +
        '/' + 'temp/'+
        vendor.Vendor_ID__c;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<IssueWrapper> getIssueByAccountId(String accountId) {
    try {
      return Cust_VendorService.getIssueByAccountId(accountId);
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static List<IssueWrapper> getOverriddenIssuesByAccountId(String accountId) {
    try {
      List<IssueWrapper> allIssues = Cust_VendorService.getIssueByAccountId(accountId);
      List<IssueWrapper> overriddenIssues = new List<IssueWrapper>();
      for (IssueWrapper w : allIssues) {
        if (w.issueStatus == 'Overridden') {
          overriddenIssues.add(w);
        }
      }
      return overriddenIssues;
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static string getBasePathToUploadForVendor(String vendorId) {
    try {
      Account vendor = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];
      if (vendor.Client_Account__r.S3_Bucket_Folder_Name__c == null) {
        throw new CustomException('S3 bucket Name not found');
      }
      return 'vendor_documents/' +
        vendor.Client_Account__r.S3_Bucket_Folder_Name__c +
        '/' +
        vendor.Vendor_ID__c;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }  

  @AuraEnabled
  public static string getBasePathToUploadForIRSverification(String AssessmentId) {
    try {
      List<Assessments__c> assessments = AssessmentSelector.newInstance()
        .selectByIds(
          new Set<Id>{ AssessmentId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      Assessments__c assessment = assessments[0];
      
      List<Account> vendorAccounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ assessment.Account__c },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      Account vendor = vendorAccounts[0];
      if (vendor.Client_Account__r.S3_Bucket_Folder_Name__c == null) {
        throw new CustomException('S3 bucket Name not found');
      }
      return 'vendor_documents/' +
        vendor.Client_Account__r.S3_Bucket_Folder_Name__c +
        '/' +
        vendor.Vendor_ID__c +
        '/Assessments/IRS Verification'+
        '/' + assessment.Name;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }    

  /*@AuraEnabled
  public static void updateDocumentType(
    List<Id> contentVersionIds,
    String documentType,
    String vendorId
  ) {
    try {
      List<ContentVersion> contentVersions = [
        SELECT Id, Document_Type__c, ContentDocumentId
        FROM ContentVersion
        WHERE Id IN :contentVersionIds
      ];
      for (ContentVersion cv : contentVersions) {
        cv.Document_Type__c = documentType;
        // Call uploadFileToS3 method
        Cust_VendorService.uploadFileToS3(
          vendorId,
          documentType,
          cv.ContentDocumentId
        );
      }
      update contentVersions;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }*/

  @AuraEnabled
  public static Map<String, String> downloadFileFromS3(String key) {
    try {
      return Cust_VendorService.downloadFileFromS3(key);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<IssueWrapper> getIssueByAssessmentId(String assessmentId) {
    try {
      return Cust_VendorService.getIssueByAssessmentId(assessmentId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void deleteFileFromS3(String key) {
    try {
      Cust_VendorService.deleteFileFromS3(key);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static void deleteVendorDocuments(List<Id> documentIds) {
    try {
      Cust_VendorService.deleteVendorDocuments(documentIds);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static Id updateVendorOnboardingToApproved(String vendorId) {
    try {
      return Cust_VendorService.updateVendorOnboardingToApproved(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Id rejectVendor(String vendorRequestId, String reason) {
    try {
      return Cust_VendorService.rejectVendor(vendorRequestId, reason);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
  public class CustomException extends Exception {
  }

  @AuraEnabled
  public static VenlinkProductWrapper getVendorProduct(String vendorProductId) {
    try {
      Venlink_Product__c VenlinkProduct = VenlinkProductSelector.newInstance()
        .selectedByVenlinkId(
          new Set<Id>{ vendorProductId },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];
      return new VenlinkProductWrapper(VenlinkProduct);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  // @AuraEnabled
  // public static List<AccountHitoryWrapper> getAccountHistory(String vendorId) {
  //   // Debug log for method entry
  //   System.debug('Entered getAccountHistory method with vendorId: ' + vendorId);

  //   try {
  //     // Debug log before fetching account history
  //     System.debug('Fetching account history for vendorId: ' + vendorId);

  //     List<AccountHistory> accountHistory = AccountHistorySelector.newInstance()
  //       .getallAccountHistoryVendorId(
  //         vendorId,
  //         VenlinkDatabase.getWithoutSharingInstance()
  //       );

  //     // Debug log for fetched account history size
  //     System.debug(
  //       'Fetched ' +
  //         accountHistory.size() +
  //         ' account history records for vendorId: ' +
  //         vendorId
  //     );

  //     // Converting AccountHistory records to AccountHistoryWrapper
  //     List<AccountHitoryWrapper> accountHistoryWrapper = new List<AccountHitoryWrapper>();
  //     for (AccountHistory accHistoryRecord : accountHistory) {
  //       System.debug('Processing AccountHistory record: ' + accHistoryRecord);
  //       accountHistoryWrapper.add(new AccountHitoryWrapper(accHistoryRecord));
  //     }

  //     // Debug log after wrapping records
  //     System.debug(
  //       'Converted ' +
  //         accountHistoryWrapper.size() +
  //         ' records into AccountHistoryWrapper.'
  //     );

  //     return accountHistoryWrapper;
  //   } catch (Exception e) {
  //     // Debug log for exception
  //     System.debug(
  //       'Exception occurred in getAccountHistory method: ' + e.getMessage()
  //     );

  //     // Handle exception and rethrow as a CustomAuraHandledException
  //     new CustomAuraHandledException().throwException(e);

  //     // Returning null after exception (execution halts here)
  //     return null;
  //   }
  // }

 @AuraEnabled
public static List<AccountHitoryWrapper> getAccountHistory(String vendorId) {
    // System.debug('Entered getAccountHistory method with vendorId: ' + vendorId);
    try {
        // System.debug('Fetching account history for vendorId: ' + vendorId);
        List<AccountHistory> accountHistory = AccountHistorySelector.newInstance()
            .getallAccountHistoryVendorId(
                vendorId,
                VenlinkDatabase.getWithoutSharingInstance()
            );

        // System.debug(
        //     'Fetched ' +
        //     accountHistory.size() +
        //     ' account history records for vendorId: ' +
        //     vendorId
        // );

        // ✅ Filter and include only UPDATED records (OldValue not null)
        List<AccountHitoryWrapper> accountHistoryWrapper = new List<AccountHitoryWrapper>();

        for (AccountHistory accHistoryRecord : accountHistory) {
            // Include only if OldValue is NOT null → means record was UPDATED
            if (accHistoryRecord.OldValue != null) {
                accountHistoryWrapper.add(new AccountHitoryWrapper(accHistoryRecord));
            } 
            // else {
            //     System.debug(
            //         'Skipped record (field was newly created): ' + accHistoryRecord.Id
            //     );
            // }
        }

        // System.debug('Returning ' + accountHistoryWrapper.size() + ' updated AccountHistoryWrapper records.');

        return accountHistoryWrapper;
    } catch (Exception e) {
        // System.debug('Exception occurred in getAccountHistory: ' + e.getMessage());
        new CustomAuraHandledException().throwException(e);
        return null;
    }
}

  @AuraEnabled
  public static List<CaseWrapper> getVendorCases(String vendorId) {
    try {
      // Validate the vendorId
      if (String.isBlank(vendorId)) {
        throw new CustomAuraHandledException('Vendor ID cannot be blank.');
      }

      // Fetch related cases for the vendor
      List<Case> cases = CaseSelector.newInstance()
        .selectByVendorCasesWithSearchString(
          new Set<Id>{ vendorId },
          '',
          VenlinkDatabase.getWithoutSharingInstance()
        );

      // Wrap each Case in a CaseWrapper
      List<CaseWrapper> caseWrapperList = new List<CaseWrapper>();
      for (Case c : cases) {
        caseWrapperList.add(new CaseWrapper(c));
      }

      return caseWrapperList;
    } catch (Exception e) {
      // Log and throw a custom exception
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled(cacheable=true)
  public static Map<String, String> fetchVendorType() {
    Map<String, String> getVendorType = new Map<String, String>();
    Schema.DescribeFieldResult fieldResult = Vendor_Request__c.Vendor_Type_Text__c.getDescribe();
    List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
    for (Schema.PicklistEntry entry : picklistEntries) {
      if (entry.isActive()) {
        getVendorType.put(entry.getValue(), entry.getLabel());
      }
    }
    return getVendorType;
  }

  @AuraEnabled(cacheable=true)
  public static Map<String, String> fetchAccountStatus() {
    Map<String, String> getAccountType = new Map<String, String>();
    Schema.DescribeFieldResult fieldResult = Account.Account_Status__c.getDescribe();
    List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
    for (Schema.PicklistEntry entry : picklistEntries) {
      if (entry.isActive()) {
        getAccountType.put(entry.getValue(), entry.getLabel());
      }
    }
    return getAccountType;
  }

  @AuraEnabled(cacheable=true)
  public static Map<String, String> fetchRegisterStatus() {
    Map<String, String> getRegisterStatus = new Map<String, String>();
    Schema.DescribeFieldResult fieldResult = Account.Registration_Status__c.getDescribe();
    List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
    for (Schema.PicklistEntry entry : picklistEntries) {
      if (entry.isActive()) {
        getRegisterStatus.put(entry.getValue(), entry.getLabel());
      }
    }
    return getRegisterStatus;
  }

  @AuraEnabled(cacheable=true)
  public static Map<String, Object> getVenlinkProductsAndLocations() {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      return Cust_VendorService.getAssociatedLocations(users[0].AccountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Id saveApplicableVendorType(
    VendorDetailWrapper vendorDetailWrapperStr
  ) {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      vendorDetailWrapperStr.accountId = users[0].AccountId;
      return Cust_VendorService.saveApplicableVendorType(
        vendorDetailWrapperStr
      );
    } catch (Exception e) {
      System.debug('Exception in saveApplicableVendorType: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static void deleteVendorDetail(String vendorId) {
    try {
      Cust_VendorService.deleteVendorDetails(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static void inactivateVendor(String vendorId) {
    try {
      Cust_VendorService.inactivateVendor(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static List<AssessmentWrapper> getAssessmentsRecords(String vendorId) {
    try {
      return Cust_VendorService.getAssessmentsRecords(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
    return null;
  }

  @AuraEnabled
  public static String getURLToUploadFileForVendor(String fileName) {
    try {
      return Cust_VendorService.getURLToUploadFile(fileName);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
    return null;
  }

  @AuraEnabled
  public static Assessments__c upsertAssessments(AssessmentWrapper wrapper) {
    System.debug('wrapper---------------------------' + wrapper);
    try {
      return Cust_VendorService.upsertAssessments(wrapper);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
    return null;
  }

  @AuraEnabled
  public static List<ExportData__c> getExportData() {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      String clientAccountId = users[0].AccountId;

      List<ExportData__c> exportDataList = [
        SELECT Id, Name, CreatedDate, File_Size__c, File_Type__c,File_Name__c,File_Path__c
        FROM ExportData__c  WHERE ClientAccount__c = :clientAccountId
        ORDER BY CreatedDate DESC
      ];
      return exportDataList;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static Map<String, Object> exportDataWithLambda(String clientId, String exportType, String userId) {
    try {
      return Cust_VendorService.exportDataWithLambda(clientId, exportType, userId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
    return null;
  }

  @AuraEnabled
  public static void reactivateVendor(String vendorId) {
    try {
      Cust_VendorService.reactivateVendor(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static String uploadProfilePicture(
    String fileName,
    String base64Data,
    Id userId
  ) {
    if (String.isEmpty(base64Data)) {
      throw new CustomAuraHandledException('File data is empty.');
    }
    ContentVersion cv = new ContentVersion();
    cv.Title = fileName;
    cv.PathOnClient = '/' + fileName;
    cv.VersionData = EncodingUtil.base64Decode(base64Data);
    cv.FirstPublishLocationId = userId;
    insert cv;
    return cv.Id;
  }
  @AuraEnabled(cacheable=true)
  public static String getFile() {
    ContentVersion cv = [
      SELECT Id
      FROM ContentVersion
      ORDER BY CreatedDate DESC
      LIMIT 1
    ];
    return cv.Id;
  }

  @AuraEnabled
  public static Id getCurrentUserId() {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      return users[0].accountId;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<String> getCurrentUserAssessmentRequirements(){
    try {
      return Cust_VendorService.getCurrentUserAssessmentRequirements();
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static String getDestinationPath (Id vendorId) {

    Account acc = [SELECT Id, vendor_Id__c ,parentId,Client_Account__c, 	Client_Account__r.S3_Bucket_Folder_Name__c FROM Account WHERE Id = :vendorId LIMIT 1];

    if (acc.Client_Account__c != null && acc.parentId != null ) {

    return 'vendor_documents/'+acc.Client_Account__r.S3_Bucket_Folder_Name__c+'/'+ acc.vendor_Id__c+'/Assessments/';
    }
    return 'vendor_documents/parentaccount/'+ acc.vendor_Id__c+'/Assessments/';
  }

  @AuraEnabled
  public static String getDestinationPathForHealthAndCyber(Id vendorId) {
    VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
    List<Account> accounts = AccountSelector.newInstance()
      .selectByIdWithParentS3Info(new Set<Id>{ vendorId }, db);

    if (accounts.isEmpty()) {
      return null;
    }
    Account acc = accounts[0];

    if (acc.ParentId != null && acc.Parent.Vendor_ID__c != null) {
      return 'vendor_documents/'+acc.Client_Account__r.S3_Bucket_Folder_Name__c +'/' + acc.Vendor_ID__c + '/Assessments/';
    }
    return 'vendor_documents/parentaccount/' + acc.Vendor_ID__c + '/Assessments/';
  }
      

  @AuraEnabled
  public static String getParentAccountAssessmentPath(Id vendorId) {
    try {
      VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
      List<Account> accounts = AccountSelector.newInstance()
        .selectByIdWithParentS3Info(new Set<Id>{ vendorId }, db);

      if (accounts.isEmpty()) {
        return null;
      }

      Account acc = accounts[0];

      // Return parent's assessment path only if this is a child account with a valid parent vendor ID
      if (acc.ParentId != null && acc.client_Account__c != null) {
        return 'vendor_documents/parentaccount/' + acc.Parent.Vendor_ID__c + '/Assessments/';
      }

      return null;
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

   @AuraEnabled(cacheable=false)
  public static List<AssessmentTypeWrapper> getAvailableAssessmentTypes(String accountId) {
    try {
      List<AssessmentTypeWrapper> availableTypes = new List<AssessmentTypeWrapper>();

      if (String.isBlank(accountId)) {
        return getDefaultAssessmentTypes();
      }

      // Get vendor type for this account
      VendorTypeSelector.API vendorTypeSelector = VendorTypeSelector.newInstance();
      VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();

      List<Vendor_Type__c> vendorTypes = vendorTypeSelector.selectByAccountId(
        new Set<Id>{accountId}, 
        db
      );

      if (vendorTypes.isEmpty()) {
        // If no vendor type found, show default assessment types
        return getDefaultAssessmentTypes();
      }

      Vendor_Type__c vendorType = vendorTypes[0];

      // Check each assessment type based on vendor type fields
      if (vendorType.Health_Safety_Verification_Required__c == 'Yes') {
        availableTypes.add(new AssessmentTypeWrapper('Health and Safety', 'Health and Safety'));
      }

      if (vendorType.Cyber_Security_Verification_Required__c == 'Yes') {
        availableTypes.add(new AssessmentTypeWrapper('Cyber Security', 'Cyber Security'));
      }

      if (vendorType.Comprehensive_Due_Diligence_Required__c == 'Yes') {
        availableTypes.add(new AssessmentTypeWrapper('Due Diligence', 'Due Diligence'));
      }

      if (vendorType.Insurance_Verification_Required__c == 'Yes') {
        availableTypes.add(new AssessmentTypeWrapper('Risk', 'Risk'));
      }

      // if (vendorType.Bank_Verification_Required__c == 'Yes') {
      //   availableTypes.add(new AssessmentTypeWrapper('ACH Authorization', 'ACH Authorization'));
      // }

      // if (vendorType.IRS_Verification_Required__c == 'Yes') {
      //   availableTypes.add(new AssessmentTypeWrapper('TIN Verification', 'TIN Verification'));
      // }

      availableTypes.add(new AssessmentTypeWrapper('ACH Authorization', 'ACH Authorization'));
     // availableTypes.add(new AssessmentTypeWrapper('TIN Verification', 'TIN Verification'));

      System.debug('Available assessment types for account ' + accountId + ': ' + availableTypes);
      return availableTypes;

    } catch (Exception e) {
      System.debug('Error in getAvailableAssessmentTypes: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  private static List<AssessmentTypeWrapper> getDefaultAssessmentTypes() {
    return new List<AssessmentTypeWrapper>{
      new AssessmentTypeWrapper('Health and Safety', 'Health and Safety'),
      new AssessmentTypeWrapper('Risk', 'Risk'),
      new AssessmentTypeWrapper('ACH Authorization', 'ACH Authorization'),
      new AssessmentTypeWrapper('TIN Verification', 'TIN Verification'),
      new AssessmentTypeWrapper('Due Diligence', 'Due Diligence'),
      new AssessmentTypeWrapper('Cyber Security', 'Cyber Security')
      //new AssessmentTypeWrapper('IRS Verification', 'IRS Verification'),
      //new AssessmentTypeWrapper('Bank Verification', 'Bank Verification')
    };
  }

  public class AssessmentTypeWrapper {
    @AuraEnabled public String label { get; set; }
    @AuraEnabled public String value { get; set; }
    @AuraEnabled public Boolean isDisabled { get; set; }

    public AssessmentTypeWrapper(String label, String value) {
      this.label = label;
      this.value = value;
      this.isDisabled = false;
    }
  }


  @AuraEnabled
  public static String resendVendorRegistrationLink(Id contactId) {
      try {
          // Get the Ruby App Base URL
          String rubyAppBaseUrl = Cust_KeyValueHelper.getTextValueForJS('Ruby_App_Base_Url');
          System.debug('rubyAppBaseUrl: ' + rubyAppBaseUrl);
          
          String accountUpdatedUrl = Cust_KeyValueHelper.getTextValueForJS('Webhook_Url_Invite_Vendor');
          System.debug('accountUpdatedUrl: ' + accountUpdatedUrl);
  
          // Construct the webhook URL
          String webhookUrl = rubyAppBaseUrl + accountUpdatedUrl;
          System.debug('webhookUrl: ' + webhookUrl);
  
          // Query Contact + related Account
          Contact contact = [
              SELECT Account.Vendor_ID__c, 
                    Account.Vendor_Request__c, 
                    Account.Client_Account__c ,
                    AccountId
              FROM Contact 
              WHERE Id = :contactId 
              LIMIT 1
          ];
  
          if (contact == null || contact.Account == null) {
              return 'No vendor request found for the given contact.';
          }
  
          Map<String, Object> payload = new Map<String, Object>();
          payload.put('vendor_id__c', contact.Account.Vendor_ID__c);
          payload.put('client_account__c', contact.Account.Client_Account__c);
          payload.put('vendor_request__c', contact.Account.Vendor_Request__c);
          payload.put('contact_id__c', contactId);
          payload.put('id', contact.AccountId);

          // Wrap in a list to send as array
          List<Map<String, Object>> payloadList = new List<Map<String, Object>>();
          payloadList.add(payload);

          // Serialize the list (array)
          String jsonPayload = JSON.serialize(payloadList);
          System.debug('jsonPayload: ' + jsonPayload);
  
          // Send the webhook
          // VenlinkWebhook.sendWebhook(webhookUrl, jsonPayload);
  
          return 'Webhook sent successfully.';
      } catch (Exception e) {
          System.debug('Error in resendVendorRegistrationLink: ' + e.getMessage());
          return 'Error: ' + e.getMessage();
      }
  }

  @AuraEnabled 
  public static String getDocumentURLToPriview(String objectKey){
    try {
      return Cust_VendorService.getDocumentURLToPriview(objectKey);

    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static List<VendorDetailWrapper.FilePreviewWrapper> getDocumentURLToPreviewFiles(List<String> FileNames) {
      try {
          return Cust_VendorService.getDocumentURLToPreviewFiles(FileNames);
      } catch (Exception e) {
          new CustomAuraHandledException().throwException(e);
          return null;
      }
  }

  @AuraEnabled
  public static void recreateFolderStructure(
    String folderName
  ) {
    try {
      Cust_VendorService.recreateFolderStructure(folderName);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
    }
  }

  @AuraEnabled
  public static void sendInviteToVendorLink(String accountId) {
    try {
        Cust_NotificationService.inviteToVendorEmail(accountId);
    }
    catch (Exception e) {
          System.debug('Error in sendInviteToVendorLink: ' + e.getMessage());

      }
    }
  
   @AuraEnabled
  public static String resendAssessmentLink(Id contactId) {
      try {
          // Get the Ruby App Base URL
          String rubyAppBaseUrl = Cust_KeyValueHelper.getTextValueForJS('Ruby_App_Base_Url');
          System.debug('rubyAppBaseUrl: ' + rubyAppBaseUrl);
          
          String accountUpdatedUrl = Cust_KeyValueHelper.getTextValueForJS('Webhook_Resend_Assessment_Submission');
          System.debug('accountUpdatedUrl: ' + accountUpdatedUrl);
  
          // Construct the webhook URL
          String webhookUrl = rubyAppBaseUrl + accountUpdatedUrl;
          System.debug('webhookUrl: ' + webhookUrl);
  
          // Query Contact + related Account
          Contact contact = [
              SELECT Account.Vendor_ID__c, 
                    Account.Vendor_Request__c, 
                    Account.Client_Account__c ,
                    AccountId
              FROM Contact 
              WHERE Id = :contactId 
              LIMIT 1
          ];
  
          if (contact == null || contact.Account == null) {
              return 'No vendor request found for the given contact.';
          }
  
          Map<String, Object> payload = new Map<String, Object>();
          payload.put('id', contact.AccountId);
          payload.put('vendor_request__c', contact.Account.Vendor_Request__c);
          // Wrap in a list to send as array
          List<Map<String, Object>> payloadList = new List<Map<String, Object>>();
          payloadList.add(payload);

          // Serialize the list (array)
          String jsonPayload = JSON.serialize(payloadList);
          System.debug('jsonPayload: ' + jsonPayload);
  
          // Send the webhook
          // VenlinkWebhook.sendWebhook(webhookUrl, jsonPayload);
  
          return 'Webhook sent successfully.';
      } catch (Exception e) {
          System.debug('Error in resendVendorRegistrationLink: ' + e.getMessage());
          return 'Error: ' + e.getMessage();
      }
  }

  @AuraEnabled(cacheable=true)
  public static Map<String, Object> getAssessmentDetails(Id assessmentId) {
    try {
      return Cust_VendorService.getAssessmentDetails(assessmentId);
    } catch (Exception e) {
      // System.debug('Exception in getAssessmentDetails method: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled(cacheable=false)
  public static Map<String, Object> completeAssessment(Id assessmentId) {
    try {
      return Cust_VendorService.completeAssessment(assessmentId);
    } catch (Exception e) {
      // System.debug('Exception in completeAssessment method: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
  //  @AuraEnabled(cacheable=true)
  //  public static List<String> getPicklistValuesForLocation() {
  //       List<String> picklistValues = new List<String>();
  //       // Describe the field dynamically
  //       Schema.SObjectType objType = Schema.getGlobalDescribe().get('Location');
  //       Schema.DescribeSObjectResult describeResult = objType.getDescribe();
  //       Schema.DescribeFieldResult fieldResult = describeResult.fields.getMap().get('LocationType').getDescribe();      
  //       // Get picklist entries
  //       for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
  //           picklistValues.add(entry.getLabel());
  //       }
  //       return picklistValues;
  //   }
@AuraEnabled
public static String saveLocation(LocationWrapper locationWrapper) {
    try {
  return (String)Cust_LocationService.saveLocation(locationWrapper);
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
    }
}

@AuraEnabled
public static List<LocationWrapper> getLocationNames() {
    try {
      return (List<LocationWrapper>)Cust_LocationService.getLocationNames();
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return new List<LocationWrapper>();
    }
}

@AuraEnabled
public static void deleteLocation(Id locationId) {
    try {
        Cust_LocationService.deleteLocation(locationId);
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
    }
}

  @AuraEnabled(cacheable=true)
  public static List<Map<String, String>> getRiskTierPicklistValues() {
    try {
      List<Map<String, String>> picklistOptions = new List<Map<String, String>>();
      
      // Get the Risk_Tier__c field from Venlink_Product__c object
      Schema.DescribeFieldResult fieldResult = Venlink_Product__c.Risk_Tier__c.getDescribe();
      List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
      
      for (Schema.PicklistEntry entry : picklistEntries) {
        if (entry.isActive()) {
          Map<String, String> option = new Map<String, String>();
          option.put('label', entry.getLabel());
          option.put('value', entry.getValue());
          picklistOptions.add(option);
        }
      }
      
      return picklistOptions;
    } catch (Exception e) {
      System.debug('Exception in getRiskTierPicklistValues method: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
   @AuraEnabled(cacheable=true)
    public static List<String> getStatusPicklistValues() {
        List<String> picklistValues = new List<String>();
        
        try {
            // Describe the field on your custom object
            Schema.DescribeFieldResult fieldResult = Assessments__c.Status__c.getDescribe();
            
            // Get all picklist entries
            List<Schema.PicklistEntry> entries = fieldResult.getPicklistValues();
            
            for (Schema.PicklistEntry entry : entries) {
                picklistValues.add(entry.getValue());
            }
        } catch (Exception e) {
            System.debug('Error fetching picklist values: ' + e.getMessage());
        }
        
        return picklistValues;
    }

  @AuraEnabled(cacheable=true)
  public static String getRequiredOnboardingDocuments(String vendorId) {
    try {
      return Cust_VendorService.getRequiredOnboardingDocuments(vendorId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
}