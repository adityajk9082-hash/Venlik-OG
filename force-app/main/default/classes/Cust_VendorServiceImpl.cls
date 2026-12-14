/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-14-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class Cust_VendorServiceImpl implements Cust_VendorService.API {
  public void enrollVendor(String vendorId) {
    new Cust_VendorEnrollHelper().enrollVendor(vendorId);
  }

  public string uploadCOI(String vendorId, String fileName, Blob fileBody) {
    return new Cust_VendorEnrollHelper().uploadCOI(vendorId, fileName, fileBody);
  }

  public List<VendorListWrapper> getAssociatedVendors(
    Cust_VendorService.VendorListRequest request
  ) {
    System.debug('vendors---------------------------11111111' + request);
    List<VendorListWrapper> vendorAccounts = new List<VendorListWrapper>();
    List<String> filters = new List<String>();
    List<Object> filterValues = new List<Object>();
    Integer filterIndex = 2;
    if (
      request.onboardingStatus != null && !request.onboardingStatus.isEmpty()
    ) {
      filters.add(' Registration_Status__c IN :p' + filterIndex);
      filterValues.add(request.onboardingStatus);
      filterIndex++;
    }
    
    if (
      request.venlinkStatus != null && !request.venlinkStatus.isEmpty()
    ) {
      filters.add(' Status__c IN :p' + filterIndex);
      filterValues.add(request.venlinkStatus);
      filterIndex++;
    }

    if (request.accountStatus != null && !request.accountStatus.isEmpty()) {
      filters.add(' Account_Status__c IN :p' + filterIndex);
      filterValues.add(request.accountStatus);
      filterIndex++;
    }
    if (request.vendorTypes != null && !request.vendorTypes.isEmpty()) {
      filters.add(' Vendor_Type__c IN :p' + filterIndex);
      filterValues.add(request.vendorTypes);
      filterIndex++;
    }

    if (request.vendorRequestStatus != null && !request.vendorRequestStatus.isEmpty()) {
      filters.add(' ID IN (Select Account__c from Vendor_Request__c Where Request_Status__c IN :p' + filterIndex + ')');
      filterValues.add(request.vendorRequestStatus);
      filterIndex++;
    }

    if (request.services != null && !request.services.isEmpty()) {
      filters.add(
        ' ID IN (Select Account__c from Vendor_Product__c Where Venlink_Product__c IN :p' +
          filterIndex +
          ')'
      );
      filterValues.add(request.services);
      filterIndex++;
    }
    if (request.locations != null && !request.locations.isEmpty()) {
      filters.add(
        ' ID IN (Select Account__c from Vendor_Location__c Where Location__c IN :p' +
          filterIndex +
          ')'
      );
      filterValues.add(request.locations);
      filterIndex++;
    }

    if (
      request.coiStatus != null &&
      request.coiStatus.contains('Missing Agent Contact')
    ) {
      filters.add(' Missing_Agent_Contact__c =true');
    }

    if (
      request.coiStatus != null &&
      request.coiStatus.contains('Missing Second Agent Contact')
    ) {
      filters.add(' Missing_Second_Agent_Contact__c =true');
    }

    if (request.coiStatus != null && !request.coiStatus.isEmpty()) {
      List<String> coiStatus = new List<String>();
      for (String status : request.coiStatus) {
        if (
          status != 'Missing Agent Contact' &&
          status != 'Missing Second Agent Contact'
        ) {
          coiStatus.add(status);
        }
      }
      request.coiStatus = coiStatus;
    }
    if (request.coiStatus != null && !request.coiStatus.isEmpty()) {
      filters.add(' Overall_Account_Compliance__c IN :p' + filterIndex);
      filterValues.add(request.coiStatus);
      filterIndex++;
    }
    if (request.contractStatus != null && !request.contractStatus.isEmpty()) {
      filters.add(
        ' ID IN (Select AccountId from Contract Where Status IN :p' +
          filterIndex +
          ')'
      );
      filterValues.add(request.contractStatus);
      filterIndex++;
    }
    if (
      request.contractExpirationStatus != null &&
      !request.contractExpirationStatus.isEmpty()
    ) {
      filters.add(
        ' ID IN (Select AccountId from Contract Where Expiration_Due_N_Days__c IN :p' +
          filterIndex +
          ')'
      );
      filterValues.add(request.contractExpirationStatus);
      filterIndex++;
    }
    if (
      request.insuranceExpirationStatus != null &&
      !request.insuranceExpirationStatus.isEmpty()
    ) {
      filters.add(
        ' ID IN (Select Account__c from Insurance__c Where Insurance_Expiration_Status__c IN :p' +
          filterIndex +
          ')'
      );
      filterValues.add(request.insuranceExpirationStatus);
      filterIndex++;
    }
    if (request.showVendorsWithInsurance == true) {
      filters.add(
        ' (PolicyRequestId__c != null  OR  Certificial_Request_Id__c != null)'
      );
      filterValues.add(request.showVendorsWithInsurance);
    }
    if (request.showVendorsWithAgreement == true) {
      filters.add(
        ' ID IN (Select AccountId from Contract where AccountId != null)'
      );
      filterValues.add(request.showVendorsWithAgreement);
    }
    filters.add(' Account_Status__c != \'Archived\' ');
    String filterClause = '';
    if (!filters.isEmpty()) {
      filterClause = ' AND ' + String.join(filters, ' AND ');
    }
    List<Account> vendors = AccountSelector.newInstance()
      .selectVendorsByFilter(
        new Set<String>{ request.customerId },
        new Set<String>{UserInfo.getUserId()},
        filterClause,
        filterValues,
        // new Set<String>{UserInfo.getUserId()},
        VenlinkDatabase.getWithoutSharingInstance()
      );
    System.debug('vendors---------------------------222222222222222222' + vendors);
    if (vendors.isEmpty()) {
      return vendorAccounts;
    }

    Map<String, String> statusLabels = new Map<String, String>();
    for (
      Schema.PicklistEntry entry : Account.Account_Status__c.getDescribe()
        .getPicklistValues()
    ) {
      statusLabels.put(entry.getValue(), entry.getLabel());
    }
    System.debug('statusLabels---------------------------' + statusLabels);

    Map<Id, Integer> getCaseCountByAccountId = new Map<Id, Integer>();
    List<AggregateResult> caseCounts = [
      SELECT AccountId, COUNT(Id) caseCount
      FROM Case
      WHERE AccountId IN :vendors
      GROUP BY AccountId
    ];
    for (AggregateResult ar : caseCounts) {
      getCaseCountByAccountId.put(
        (Id) ar.get('AccountId'),
        (Integer) ar.get('caseCount')
      );
    }

    Map<Id, List<Vendor_Product__c>> vendorProductByAcctId = getVendorProductsByAccountId(
      vendors
    );

    Map<Id, List<Vendor_Location__c>> vendorLocationByAcctId = getVendorLocationsByAccountId(
      vendors
    );

    Set<Id> accountIds = new Set<Id>();
    for (Account account : vendors) {
      accountIds.add(account.Id);
    }

    List<FavouriteAccount__c> favAccounts = FavouriteAccountSelector.newInstance()
      .selectByAccountIdsAndUserId(accountIds, UserInfo.getUserId(), VenlinkDatabase.getWithoutSharingInstance());

    Set<Id> favAccountIds = new Set<Id>();
    for (FavouriteAccount__c fav : favAccounts) {
      favAccountIds.add(fav.Account__c);
    }

    for (Account account : vendors) {
      Boolean isFavAccount = favAccountIds.contains(account.Id);
      vendorAccounts.add(
        new VendorListWrapper(
          account,
          isFavAccount,
          statusLabels,
          vendorProductByAcctId.get(account.Id),
          vendorLocationByAcctId.get(account.Id),
          getCaseCountByAccountId.get(account.Id)
        )
      );
    }
    System.debug('vendors---------------------------123456' + vendorAccounts);
    System.debug('vendors---------------------------' + vendors);
    return vendorAccounts;
  }

  private Boolean getIsFavAccount(
    Account account
  ) {
      // Query FavouriteAccount__c records for current user and this account
      List<FavouriteAccount__c> favAccounts = FavouriteAccountSelector.newInstance()
          .selectByAccountIdAndUserId(account.Id, UserInfo.getUserId());
      return !favAccounts.isEmpty();
  }
  public void updateVendorAccountInformation(VendorDetailWrapper vendorDetail) {
    try {
      if (String.isBlank(vendorDetail.accountId)) {
        throw new CustomApexException('Vendor Id is required.');
      }
      if (String.isBlank(vendorDetail.clientVendorId)) {
        throw new CustomApexException('Client Vendor Id not found in request.');
      }
      Account vendorAccount = new Account();
      vendorAccount.Id = vendorDetail.accountId;
      vendorAccount.Client_Vendor_Code_Number__c = vendorDetail.clientVendorId;
      update vendorAccount;
    } catch (Exception ex) {
      throw new CustomApexException(ex.getMessage());
    }
  }

  // public List<IssueWrapper> getIssueByAccountId(String accountId) {

  //        Set<Id> recordParentIdSet = new Set<Id>();
  //    Set<Id>  recordIdSetWithRecordId = new Set<Id>{accountId};
  //    Set<String> recordTypeNames = new Set<String>();
  //   List<Account> accList = AccountSelector.newInstance()
  //    .selectByIds(new Set<Id>{ accountId }, VenlinkDatabase.getWithoutSharingInstance());
  //     for(Account acc:accList){
  //         if(!recordParentIdSet.contains(acc.ParentId)) recordParentIdSet.add(acc.ParentId);
  //     }
  //     List<Assessments__c> assessments = AssessmentSelector.newInstance()
  //      .selectAssessmentByClientId(recordParentIdSet, VenlinkDatabase.getWithoutSharingInstance());
  //     for(Assessments__c ass:assessments) {
  //           recordTypeNames.add(ass.RecordType.DeveloperName);
  //     } 
  //     if(recordTypeNames.contains('Health_and_Safety') || recordTypeNames.contains('Cyber_Security') || recordTypeNames.contains('Risk')){
  //         recordIdSetWithRecordId.addAll(recordParentIdSet);
  //     }

  //   List<Issue__c> issues = IssueSelector.newInstance()
  //     .selectIssueByAccountId(recordIdSetWithRecordId, VenlinkDatabase.getWithoutSharingInstance());
  //   List<IssueWrapper> wrappers = new List<IssueWrapper>();
  //   for (Issue__c issue : issues) {
  //     wrappers.add(new IssueWrapper(issue));
  //   }
  //   return wrappers;
  // }
    public List<IssueWrapper> getIssueByAccountId(String accountId) {

      Set<Id> recordParentIdSet = new Set<Id>();
      Set<Id> recordIdSetWithRecordId = new Set<Id>{accountId};
      Set<String> recordTypeNames = new Set<String>();

      // 🔹 Get Account
      List<Account> accList = AccountSelector.newInstance()
          .selectByIds(new Set<Id>{ accountId }, VenlinkDatabase.getWithoutSharingInstance());

      for (Account acc : accList) {
          if (acc.ParentId != null) {
              recordParentIdSet.add(acc.ParentId);
          }
      }

      // 🔹 Get Assessments
      List<Assessments__c> assessments = AssessmentSelector.newInstance()
          .selectAssessmentByClientId(recordParentIdSet, VenlinkDatabase.getWithoutSharingInstance());

      for (Assessments__c ass : assessments) {
          recordTypeNames.add(ass.RecordType.DeveloperName);
      }

      if (recordTypeNames.contains('Health_and_Safety') || 
          recordTypeNames.contains('Cyber_Security') || 
          recordTypeNames.contains('Risk')) {

          recordIdSetWithRecordId.addAll(recordParentIdSet);
      }

      // 🔹 Get Issues (ALL)
      List<Issue__c> issues = IssueSelector.newInstance()
          .selectIssueByAccountId(recordIdSetWithRecordId, VenlinkDatabase.getWithoutSharingInstance());

      System.debug('TOTAL ISSUES: ' + issues.size());

      // 🔥 🔹 Build Queue Set using ONLY Custom Permissions
      Set<String> allQueues = new Set<String>();

      if (FeatureManagement.checkPermission('Customer_Portal_Request_Approver')) {
          allQueues.add('Customer_Portal_Request_Approver');
      }

      if (FeatureManagement.checkPermission('Customer_Portal_Accounting')) {
          allQueues.add('Customer_Portal_Accounting');
      }

      if (FeatureManagement.checkPermission('Customer_Portal_Accounts_Payable')) {
          allQueues.add('Customer_Portal_Accounts_Payable');
      }

      if (FeatureManagement.checkPermission('Customer_Portal_Insurance')) {
          allQueues.add('Customer_Portal_Insurance');
      }

      if (FeatureManagement.checkPermission('Customer_Portal_Legal')) {
          allQueues.add('Customer_Portal_Legal');
      }

      if (FeatureManagement.checkPermission('Customer_Portal_Security')) {
          allQueues.add('Customer_Portal_Security');
      }

      if (FeatureManagement.checkPermission('Health_and_Safety')) {
          allQueues.add('Health_and_Safety');
      }

      System.debug('ALL QUEUES (Permissions): ' + allQueues);

      // 🔥 🔹 Fetch Custom Metadata
      List<Issue_Category_Type_Mapping__mdt> metadataList = [
          SELECT Permission_Name__c, Category__c, Issue_Type__c
          FROM Issue_Category_Type_Mapping__mdt
          WHERE Override__c = true
      ];

      System.debug('METADATA SIZE: ' + metadataList.size());

      // 🔥 🔹 Build Map (Queue → Category+Type combinations)
      // Using composite key format: "category|type"
      Map<String, Set<String>> queueToCategoryTypeMap = new Map<String, Set<String>>();

      for (Issue_Category_Type_Mapping__mdt rec : metadataList) {

          String queueKey = rec.Permission_Name__c != null
              ? rec.Permission_Name__c.trim().toLowerCase()
              : '';

          String categoryVal = rec.Category__c != null 
              ? rec.Category__c.trim().toLowerCase() 
              : '';

          String typeVal = rec.Issue_Type__c != null 
              ? rec.Issue_Type__c.trim().toLowerCase() 
              : '';

          // Create composite key: category|type
          String compositeKey = categoryVal + '|' + typeVal;

          if (!queueToCategoryTypeMap.containsKey(queueKey)) {
              queueToCategoryTypeMap.put(queueKey, new Set<String>());
          }

          queueToCategoryTypeMap.get(queueKey).add(compositeKey);
      }

      System.debug('QUEUE → CATEGORY+TYPE MAP: ' + queueToCategoryTypeMap);

      // 🔥 🔹 Get Allowed Category+Type combinations
      Set<String> allowedCategoryTypes = new Set<String>();

      for (String queueName : allQueues) {

          String normalizedQueue = queueName.trim().toLowerCase();

          if (queueToCategoryTypeMap.containsKey(normalizedQueue)) {
              allowedCategoryTypes.addAll(queueToCategoryTypeMap.get(normalizedQueue));
          }
      }

      System.debug('ALLOWED CATEGORY+TYPE COMBINATIONS: ' + allowedCategoryTypes);

      // 🔥 🔹 Prepare Wrappers (RETURN ALL)
      List<IssueWrapper> wrappers = new List<IssueWrapper>();

      for (Issue__c issue : issues) {

          IssueWrapper wrap = new IssueWrapper(issue);

          String issueCategory = issue.Issue_Category__c != null 
              ? issue.Issue_Category__c.trim().toLowerCase() 
              : '';

          String issueType = issue.Issue_Type__c != null 
              ? issue.Issue_Type__c.trim().toLowerCase() 
              : '';

          // Create composite key for this issue: category|type
          String issueCompositeKey = issueCategory + '|' + issueType;

          // ✅ Override flag - check if both category AND type match
          wrap.canOverride = allowedCategoryTypes.contains(issueCompositeKey);

          System.debug('Issue: ' + issue.Id + 
                      ' | Category: ' + issueCategory + 
                      ' | Type: ' + issueType + 
                      ' | Composite Key: ' + issueCompositeKey + 
                      ' | Can Override: ' + wrap.canOverride);

          wrappers.add(wrap);
      }

      return wrappers;
  }

  public void deleteVendorLocations(List<Id> locationIds) {
    List<Vendor_Location__c> vendorLocations = [
      SELECT Id
      FROM Vendor_Location__c
      WHERE Id IN :locationIds
    ];
    delete vendorLocations;
  }

  public void deleteVendorProducts(List<Id> productIds) {
    List<Vendor_Product__c> vendorProducts = [
      SELECT Id
      FROM Vendor_Product__c
      WHERE Id IN :productIds
    ];
    delete vendorProducts;
  }

  private Map<Id, List<Vendor_Product__c>> getVendorProductsByAccountId(
    List<Account> vendors
  ) {
    Map<Id, List<Vendor_Product__c>> venodrAcctsByVebdorId = new Map<Id, List<Vendor_Product__c>>();

    Set<Id> vendorIds = new Set<Id>();
    for (Account vendor : vendors) {
      vendorIds.add(vendor.Id);
    }

    List<Vendor_Product__c> vendorAccounts = VendorProductSelector.newInstance()
      .selectByAccountId(
        vendorIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Vendor_Product__c vendor : vendorAccounts) {
      if (
        venodrAcctsByVebdorId.get(vendor.Account__c) != null &&
        vendor.Account__c != null
      ) {
        venodrAcctsByVebdorId.get(vendor.Account__c).add(vendor);
      } else {
        venodrAcctsByVebdorId.put(
          vendor.Account__c,
          new List<Vendor_Product__c>{ vendor }
        );
      }
    }
    return venodrAcctsByVebdorId;
  }

  private Map<Id, List<Vendor_Location__c>> getVendorLocationsByAccountId(
    List<Account> vendors
  ) {
    Map<Id, List<Vendor_Location__c>> venodrAcctsByVebdorId = new Map<Id, List<Vendor_Location__c>>();

    Set<Id> vendorIds = new Set<Id>();
    for (Account vendor : vendors) {
      vendorIds.add(vendor.Id);
    }

    List<Vendor_Location__c> vendorAccounts = VendorLocationSelector.newInstance()
      .selectByAccountId(
        vendorIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Vendor_Location__c vendor : vendorAccounts) {
      if (
        venodrAcctsByVebdorId.get(vendor.Account__c) != null &&
        vendor.Account__c != null
      ) {
        venodrAcctsByVebdorId.get(vendor.Account__c).add(vendor);
      } else {
        venodrAcctsByVebdorId.put(
          vendor.Account__c,
          new List<Vendor_Location__c>{ vendor }
        );
      }
    }
    return venodrAcctsByVebdorId;
  }

  

  public Id convertVendorRequestToVendor(Id vendorRequestId , Id completedById) {
    // System.debug(
    //   '### Starting convertVendorRequestToVendor with vendorRequestId: ' +
    //   vendorRequestId
    // );


    validateIfVendorRequestConvertable(vendorRequestId);
    // System.debug('### Vendor request validated.');

    Account vendorAccount = createVendorFromVendorRequestId(vendorRequestId , completedById);
    // System.debug('### Vendor Account created: ' + vendorAccount);
       // Get vendor request data for email logic
    List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<Account> vendorAccList = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorAccount.Id },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    // Step 1: Get the Group (Queue) using GroupSelector
    Set<String> queueNames = new Set<String>{ 'Support_Vendor_Registration' };

    List<Group> queues = GroupSelector.newInstance()
        .selectGroupByDeveloperName(queueNames, VenlinkDatabase.getWithoutSharingInstance());

    Id ownerId;
    if (!queues.isEmpty()) {
        ownerId = queues[0].Id;
    } else {
        // Optional: fallback to current user or log
        ownerId = UserInfo.getUserId();
    }

    // Step 2: Create onboarding case
    Case onboardingCase;
    try {
      onboardingCase = new Case();
      onboardingCase.AccountId = vendorAccount.Id;
      onboardingCase.Subject = 'Vendor Registration - Vendor Onboarding for Account - ' + vendorAccount.Name;
      onboardingCase.Type = 'Vendor Onboarding';
      onboardingCase.Subtype__c = 'Vendor Registration';
      onboardingCase.OwnerId = ownerId;
      onboardingCase.Status = 'New';
      onboardingCase.Priority = 'Medium';
      onboardingCase.Origin = 'Timeline Tracker';
      insert onboardingCase;
      // System.debug('### Onboarding Case created successfully: ' + onboardingCase.Id);
    } catch (Exception e) {
      // System.debug('### Error creating onboarding case: ' + e.getMessage());
      // System.debug('### Exception Type: ' + e.getTypeName());
      if (e instanceof DmlException) {
        DmlException dmlEx = (DmlException) e;
        // System.debug('### DML Exception details: ' + dmlEx.getDmlMessage(0));
      }
      // Continue with vendor creation even if case creation fails
      // System.debug('### Continuing with vendor creation despite case creation failure');
    }
      String emailtemplateName;
    if(vendorRequests != null && !vendorRequests.isEmpty() && vendorRequests[0].Answer_1__c == 'No'){
      // Check if a contact with the same email exists on the vendor parent account
      // Get vendorAccount's primary contact's email
      String email = null;
        List<AccountContactRelation> accountContactRelations = AccountContactRelationSelector.newInstance()
        .selectByAccountIdAndContactType(
          new Set<Id>{ vendorAccount.Id },
          new Set<String>{ 'Primary' },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      if (!accountContactRelations.isEmpty()) {
        email = accountContactRelations[0].Contact.Email;
      }
      //System.debug('### Vendor Primary Contact Email: ' + email);
      Id parentId = vendorAccount.ParentId;
      //System.debug('### Vendor Parent Account Id: ' + parentId);
      List<Contact> existingContacts = new List<Contact>();
      if (parentId != null && String.isNotBlank(email)) {
        existingContacts = ContactSelector.newInstance().selectByEmailOnParentAccount(email, parentId, VenlinkDatabase.getWithoutSharingInstance());
      }
      //System.debug('### Existing Contacts found: ' + existingContacts.size());
      if (!existingContacts.isEmpty() && existingContacts[0].User_Created__c == true) {
        emailtemplateName = 'Vendor_Connection_Request';
      } else {
        emailtemplateName = 'Register_With_Venlink';
      }
      String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
      String registrationUrl;
      if (emailtemplateName == 'Vendor_Connection_Request') {
        registrationUrl = rubyBaseURL + '/signin?email=' + vendorAccList[0].Vendor_Request__r.Email__c + '&id=' + vendorAccList[0].id;
        
      } else {
        String encodedEmail = EncodingUtil.urlEncode(vendorRequests[0].Email__c, 'UTF-8');
        registrationUrl = rubyBaseURL + '/create-account/?email=' + vendorAccList[0].Vendor_Request__r.Email__c + '&id=' + vendorAccList[0].id;
      }
      Cust_EmailService.sendVendorRegistrationEmail(vendorAccount.Id , emailtemplateName, registrationUrl, onboardingCase);
      copyFilesFromVendorRequestToVendor(vendorRequestId, vendorAccount.Id );
    }
    copyVendorLocationsFromVendorRequestToVendor(
      vendorRequestId,
      vendorAccount.Id
    );
    // System.debug('### Vendor locations copied.');

    copyVendorProductsFromVendorRequestToVendor(
      vendorRequestId,
      vendorAccount.Id
    );
    // System.debug('### Vendor products copied.');

    Cust_NotificationService.newVendorNotification(vendorAccount.Id);
    // System.debug('### Vendor notification sent.');

    // Process vendor registration assessments (Bank & IRS verification)
    VendorRegistrationHelper.processVendorRegistrationAssessments(vendorAccount.Id);

    List<Task> tasks = TaskSelector.newInstance()
      .selectOpenTaskByWhatId(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    // System.debug('### Open tasks fetched: ' + tasks.size());

    for (Task task : tasks) {
      // System.debug('### Updating Task: ' + task.Id);
      task.Status = 'Completed';
      task.Completed_By__c = completedById;
      task.Completed_On__c = System.now();
      task.WhatId = vendorAccount.Id;
      update task;
    }

    // System.debug('### Tasks updated successfully.');

     List<Vendor_Request__c> vendorRequest = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId},
        VenlinkDatabase.getWithoutSharingInstance()
      );
     List<Account> Acc = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorAccount.Id },
        VenlinkDatabase.getWithoutSharingInstance()
      );


    String sourceFolder = 'vendor_request/' +
    vendorRequest[0].Name ;

    String destinationFolder = 'vendor_documents/' + Acc[0].Client_Account__r.S3_Bucket_Folder_Name__c + '/' + Acc[0].Vendor_ID__c ;

   // System.debug('### Source Folder: ' + sourceFolder);
    // System.debug('### Destination Folder: ' + destinationFolder);

    copyfilesvendorRequestToVendor(sourceFolder , destinationFolder, vendorAccount.Id);
    // System.debug('### Files copied from Vendor Request to Vendor.');

    // System.debug('### Syncing Salesforce files with AWS.');

    // Check for Veriforce registration requirement
    //checkAndSendVeriforceRegistrationEmail(vendorRequest[0], vendorAccount.Id);

    // System.debug(
    //   '### Finished convertVendorRequestToVendor with vendorAccountId: ' +
    //   vendorAccount.Id
    // );

    return vendorAccount.Id;
  }

  
public static final String copyUplodefiles = '/services/vendorFile/copyFiles?sourceFolder={0}&destinationFolder={1}';
public void copyfilesvendorRequestToVendor(String sourceFolder, String destinationFolder, String vendorAccountId) {
try {
        // Validate input parameters
        if (String.isBlank(sourceFolder) || String.isBlank(destinationFolder)) {
            System.debug('### Error: Source or Destination folder cannot be blank.');
            return;
        }

        // Enqueue the Queueable job
        System.enqueueJob(new CopyFilesQueueable(sourceFolder, destinationFolder, vendorAccountId));
        // System.debug('### Enqueued CopyFilesQueueable job for sourceFolder: ' + sourceFolder + ' and destinationFolder: ' + destinationFolder);
    } catch (Exception e) {
        System.debug('### Error in copyfilesvendorRequestToVendor: ' + e.getMessage());
        System.debug('### Stack trace: ' + e.getStackTraceString());
    }
}

public class CopyFilesQueueable implements Queueable, Database.AllowsCallouts {
    private String sourceFolder;
    private String destinationFolder;
    private String vendorAccountId;

    public CopyFilesQueueable(String sourceFolder, String destinationFolder, String vendorAccountId) {
        this.sourceFolder = sourceFolder;
        this.destinationFolder = destinationFolder;
        this.vendorAccountId = vendorAccountId;
    }

    public void execute(QueueableContext context) {
    try {
        // Encode the sourceFolder and destinationFolder strings
        String encodedSourceKey = EncodingUtil.urlEncode(sourceFolder, 'UTF-8');
        String encodedDestinationKey = EncodingUtil.urlEncode(destinationFolder, 'UTF-8');

        // Construct the API URL
        String url = String.format(Cust_VendorServiceImpl.copyUplodefiles, new List<String>{ encodedSourceKey, encodedDestinationKey });

        // Prepare the request body
        Map<String, Object> requestBody = new Map<String, Object>{
            'sourceFolder' => sourceFolder,
            'destinationFolder' => destinationFolder
        };

        String requestBodyJson = JSON.serialize(requestBody);

        // Call the external API
        String response = AWSAPIService.postAPICall(url, requestBodyJson);

        // Validate response before parsing
        if (String.isNotBlank(response)) {
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
            
            // Check for success either by 'success' field or by 'message' containing success indicators
            Boolean success = false;
            if (responseMap.containsKey('success')) {
                success = (Boolean) responseMap.get('success');
            } else if (responseMap.containsKey('message')) {
                String message = (String) responseMap.get('message');
                success = message != null && (message.toLowerCase().contains('success') || message.toLowerCase().contains('copied'));
            }
            
            // If file copying was successful and vendorAccountId is provided, call getVendorDocumentsByVendorId
            if (success && String.isNotBlank(vendorAccountId)) {
                System.debug('### File copying completed successfully. Calling getVendorDocumentsByVendorId for vendor: ' + vendorAccountId);
                Cust_VendorServiceImpl vendorService = new Cust_VendorServiceImpl();
                vendorService.getVendorDocumentsByVendorId(vendorAccountId);
                // System.debug('### getVendorDocumentsByVendorId completed for vendor: ' + vendorAccountId);
            }
        }
    } catch (Exception e) {
        // Silent failure - errors will be logged by the platform
}
    }
}

  private void validateIfVendorRequestConvertable(Id vendorRequestId) {
    // check if vendor request is already converted
    // check if files are uploaded
  }

  /**
   * @description Checks if Veriforce registration email needs to be sent based on vendor request and client account configuration
   * @param vendorRequest The vendor request being approved
   * @param vendorAccountId The ID of the created vendor account
   */
  private void checkAndSendVeriforceRegistrationEmail(Vendor_Request__c vendorRequest, Id vendorAccountId) {
    try {
     List<Vendor_Request__c> vRequests = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequest.Id },
        VenlinkDatabase.getWithoutSharingInstance()
      );
  
      if (String.isBlank(vRequests[0].Client_Account__r.Veriforce_Formentera_ID__c)) {
        System.debug('### Client account does not use Veriforce - skipping Veriforce check');
        return;
      }
      
      // Get the vendor account to check Veriforce registration status with explicit field query for email template
      List<Account> vendorAccounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorAccountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
    
      if (vendorAccounts.isEmpty()) {
        return;
      }
      Account vendorAccount = vendorAccounts[0]; 
      // Check if Veriforce registration is already completed (Veriforce_Contractor_ID__c is filled)
      if (String.isNotBlank(vendorAccount.Veriforce_Contractor_ID__c)) {
        return;
      }
      
      // Send Veriforce registration email - let email service determine recipients
      Cust_EmailService.sendVeriforceRegistrationNotification(vendorAccount, vRequests[0]);
       // System.debug('### Veriforce registration email sent');
      
    } catch (Exception e) {
      //System.debug('### Error in checkAndSendVeriforceRegistrationEmail: ' + e.getMessage());
      //System.debug('### Stack trace: ' + e.getStackTraceString());
      // Don't re-throw to prevent breaking vendor conversion process
    }
  }

  public Id rejectVendorRequest(Id vendorRequestId, String reason) {
    List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    vendorRequests[0].Request_Status__c = 'Rejected';
    vendorRequests[0].Rejection_Reason__c = reason;
    update vendorRequests[0];

    // Account vendorAcc = [SELECT Id , Vendor_Request__r.Email__c FROM Account WHERE Vendor_Request__c =: vendorRequestId LIMIT 1];

    Cust_EmailService.newVendorRequestRejection(
      vendorRequests[0].Id,
      vendorRequests[0].CreatedBy.Email
    );
    Cust_NotificationService.VendorRequestRejectNotification(
      vendorRequests[0].Id
    );

    return vendorRequests[0].Id;
  }

  private Account createVendorFromVendorRequestId(Id vendorRequestId, String requestApproverId) {
    List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    Vendor_Request__c vReq = vendorRequests[0];

    Set<String> publicDomains = new Set<String>{
      'gmail.com',
      'yahoo.com',
      'outlook.com',
      'hotmail.com',
      'aol.com',
      'icloud.com',
      'me.com',
      'mac.com',
      'protonmail.com',
      'zoho.com',
      'yandex.com',
      'mail.com',
      'gmx.com',
      'inbox.com',
      'live.com',
      'msn.com',
      'yahoo.co.uk',
      'yahoo.ca',
      'yahoo.co.in',
      'googlemail.com',
      'rediffmail.com',
      'fastmail.com',
      'tutanota.com',
      'Venlink.com'
    };

    String userDomain = vendorRequests[0].Client_Account__r.Domain__c;

    // Convert comma-separated domains into List and normalize for case-insensitive comparison
    List<String> userDomainList = new List<String>();

    if (String.isNotBlank(userDomain)) {
        String[] domains = userDomain.split(',', 0);
        for (String domain : domains) {
            if (String.isNotBlank(domain)) {
                userDomainList.add(domain.trim().toLowerCase());
            }
        }
    }

    // Check if vendor domain matches any client domain (case-insensitive)
    String vendorDomain = String.isNotBlank(vReq.Domain__c) ? vReq.Domain__c.toLowerCase() : '';
    Boolean isDomainMatched = String.isNotBlank(vendorDomain) && userDomainList.contains(vendorDomain);

    // ✅ Get Vendor Parent based on Domain
    List<Account> vendorParent = AccountSelector.newInstance()
        .getVendorParentId(
            vReq.Domain__c,
            VenlinkDatabase.getWithoutSharingInstance()
        );
    String parentVendorId;

    // Create new vendor parent if:
    // 1. No existing vendor parent found, OR
    // 2. Domain is a public domain, OR  
    // 3. Domain matches client domain (same organization - should get separate parent)
    if (vendorParent.isEmpty() || 
        (String.isNotBlank(vReq.Domain__c) && publicDomains.contains(vReq.Domain__c.toLowerCase())) || 
        isDomainMatched) {
        
        Account vendorParentAccount = new Account();
        vendorParentAccount.Name = vReq.Account_Name__c + ' Vendor Parent';
        vendorParentAccount.Domain__c = vReq.Domain__c;
        vendorParentAccount.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Vendor_Parent')
            .getRecordTypeId();
        insert vendorParentAccount;
        parentVendorId = vendorParentAccount.Id;
    } else {
        parentVendorId = vendorParent[0].Id;
    }

      System.debug('### Vendor Parent Account: ' + vendorParent);

    //Account Acc = [SELECT Id FROM Account Where RecordType.DeveloperName = 'Vendor_Parent' AND Name = 'Howard Campell' LIMIT 1];
    vendorRequests[0].Request_Status__c = 'Assigned';
   
    update vendorRequests[0];

    Account vendorAccount = new Account();
    if(vendorRequests[0].Client_Account__r.Name == 'FORMENTERA OPERATIONS'){
        vendorAccount.Payment_Type__c = 'Check';
    }
    vendorAccount.Name = vendorRequests[0].Account_Name__c;
    vendorAccount.Client_Account__c = vendorRequests[0].Client_Account__c;
    vendorAccount.Name = vendorRequests[0].Account_Name__c;
    vendorAccount.Type = vendorRequests[0].Vendor_Type__c;
    vendorAccount.ParentId = parentVendorId;  
    // vendorAccount.ParentId = vendorParent[0].Id;
    vendorAccount.Vendor_Type_Text__c = vendorRequests[0].Vendor_Type_Text__c;
    // vendorAccount.Name = vendorRequests[0].Account_Name__c;
    // vendorAccount.Type = vendorRequests[0].Vendor_Type__c;
    vendorAccount.Vendor_Type__c = vendorRequests[0].Vendor_Type_Lkp__r.Id;
    vendorAccount.Account_Status__c = 'Onboarding In Process';
    vendorAccount.Answer_1__c = vendorRequests[0].Answer_1__c; // Will you be responsible for collecting onboarding documents for this vendor type?
    vendorAccount.Answer_2__c = vendorRequests[0].Answer_2__c; // Will this vendor type require a comprehensive due diligence investigation?
    vendorAccount.Answer_3__c = vendorRequests[0].Answer_3__c; // Do you have an agreement that you want to upload?
    vendorAccount.Answer_4__c = vendorRequests[0].Answer_4__c; // Does this vendor type require a bank verification?
    vendorAccount.Has_W9_Pricing_Deposit_Slip__c = vendorRequests[0].Has_W9_Pricing_Deposit_Slip__c;
    vendorAccount.Vendor_Request__c = vendorRequestId;
    vendorAccount.Domain__c = vendorRequests[0].Domain__c;
    vendorAccount.New_UI_Record__c = true;
    vendorAccount.Request_Approver__c = requestApproverId;
    vendorAccount.Registration_Status__c = 'Vendor Registration';
    vendorAccount.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Vendor')
      .getRecordTypeId();
        insert vendorAccount;

    // Create Health & Safety and Cyber Security assessments on parent account if needed
    if (String.isNotBlank(vendorAccount.ParentId)) {
        try {
            createParentAssessmentsBasedOnVendorType(vendorAccount.Id, vendorAccount.ParentId);
        } catch (Exception e) {
            System.debug('Error creating parent assessments: ' + e.getMessage());
            // Don't break vendor creation if assessment creation fails
        }
    }
 
        TimelineTrackerController.updateVendorAccount(
      vendorRequests[0].Id,
      vendorAccount.Id
    );  

    if(vendorRequests != null && !vendorRequests.isEmpty() &&vendorRequests[0].Vendor_Affiliated_Or_Related__c == 'Yes'){
      try {
        createConflictOfInterestIssueIfNeeded(vendorAccount.Id, 'Vendor Onboarding Assessments', 'Conflict of Interest');
        System.debug('### Conflict of Interest issue created successfully for vendor: ' + vendorAccount.Id);
      } catch (Exception e) {
        System.debug('### Error creating Conflict of Interest issue: ' + e.getMessage());
        // Log the error but don't break the vendor conversion process
        // The vendor should still be created even if the issue creation fails
      }
    }

    // TimelineTrackerController.updateVendorAccount(
    //   vendorRequests[0].Id,
    //   vendorAccount.Id
    // );  
    try {
        TimelineTrackerController.processTimelineTrackers( vendorAccount.Id, new List<String>{TimelineTrackerConstants.APPROVE_VENDOR_REQUEST}, // approve vendor request is get completed and then only other steps will be processed
          new List<String>{ TimelineTrackerConstants.CREATE_USERNAME_AND_PASSWORD,
            TimelineTrackerConstants.COMPLETE_COMPANY_PROFILE,
            TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION,
            TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS
          }
        );
        System.debug('### Timeline tracker processed successfully for vendor approval: ' + vendorAccount.Id);
    } catch (Exception e) {
        System.debug('### Error processing timeline tracker in createVendorFromVendorRequestId: ' + e.getMessage());
        // Don't re-throw the exception to prevent breaking the vendor creation flow
    }

    vendorRequests[0].Account__c = vendorAccount.Id;
    update vendorRequests[0];

    // Contact contact = new Contact();
    // if (vendorParent != null && !vendorParent.isEmpty()) {
    //   contact.AccountId = vendorParent[0].Id;
    // }else{
    //   contact.AccountId = NewCreatedvendorParent[0].Id;
    // }
    // // contact.AccountId = vendorParent[0].Id;
    // contact.FirstName = vendorRequests[0].First_Name__c;
    // contact.LastName = vendorRequests[0].Last_Name__c;
    // contact.Email = vendorRequests[0].Email__c;
    // contact.Phone = vendorRequests[0].Phone__c;
    // contact.Title = vendorRequests[0].Title__c;
    // contact.Contact_Type__c = 'Primary';
    // contact.Active__c = true;
    // insert contact;

    // List<AccountContactRelation> acrUpdateList = AccountContactRelationSelector.newInstance()
    //     .selectByAccountAndContactId(
    //         new Set<Id>{ contact.AccountId },
    //         new Set<Id>{ contact.Id },
    //         VenlinkDatabase.getWithoutSharingInstance()
    //     );

    // if (!acrUpdateList.isEmpty()) {
    //     for (AccountContactRelation acr : acrUpdateList) {
    //         acr.Contact_Type__c = contact.Contact_Type__c;
    //     }
    //     update acrUpdateList;
    // }
      
        // ✅ Check if contact already exists under Vendor Parent
    Contact existingContact = null;
    if (vendorParent != null && !vendorParent.isEmpty()) {
        List<Contact> existingContacts = ContactSelector.newInstance().selectByEmailAndTypeAndAccountId(
           new Set<String>{ vendorRequests[0].Email__c },
            'Primary',
            new Set<Id>{ vendorParent[0].Id },
            VenlinkDatabase.getWithoutSharingInstance()
        );
        if (!existingContacts.isEmpty()) {
            existingContact = existingContacts[0];
        }
    } else {
        List<Contact> existingContacts = ContactSelector.newInstance().selectByEmailAndTypeAndAccountId(
            new Set<String>{ vendorRequests[0].Email__c },
            'Primary',
            new Set<Id>{ parentVendorId },
            VenlinkDatabase.getWithoutSharingInstance()
        );
        if (!existingContacts.isEmpty()) {
            existingContact = existingContacts[0];
        }
    }

    Contact contact;
    if (existingContact == null) {
        // 🚀 Create new Contact
        contact = new Contact();
        // if (vendorParent != null && !vendorParent.isEmpty()) {
        //     contact.AccountId = vendorParent[0].Id;
        // } else {
        //     contact.AccountId = newCreatedVendorParent[0].Id;
        // }
        contact.AccountId = parentVendorId;
        contact.FirstName = vendorRequests[0].First_Name__c;
        contact.LastName = vendorRequests[0].Last_Name__c;
        contact.Email = vendorRequests[0].Email__c;
        contact.Phone = vendorRequests[0].Phone__c;
        contact.Title = vendorRequests[0].Title__c;
        contact.Contact_Type__c = 'Primary';
        contact.Active__c = true;
        insert contact;

        // ✅ Update ACR for Vendor Parent if needed
        List<AccountContactRelation> acrUpdateList = AccountContactRelationSelector.newInstance()
            .selectByAccountAndContactId(
                new Set<Id>{ contact.AccountId },
                new Set<Id>{ contact.Id },
                VenlinkDatabase.getWithoutSharingInstance()
            );

        if (!acrUpdateList.isEmpty()) {
            for (AccountContactRelation acr : acrUpdateList) {
                acr.Contact_Type__c = contact.Contact_Type__c;
            }
            update acrUpdateList;
        }
    } else {
        // 🔄 Reuse existing contact
        contact = existingContact;
    }

    AccountContactRelation acr = new AccountContactRelation();
    acr.AccountId = vendorAccount.Id; // Vendor Account Id
    acr.ContactId = contact.Id;
    acr.Contact_Type__c = 'Primary';
    acr.IsActive = true;
    insert acr;
    
    // Timeline Tracker - Provide Contact Information should be complete after creating primary contact
    if( contact.Contact_Type__c =='Primary' &&  acr.Contact_Type__c == 'Primary'  && vendorRequests[0].Answer_1__c == 'Yes'){
      try {
        TimelineTrackerController.processTimelineTrackers( vendorAccount.Id, new List<String>{TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION},
          new List<String>{ TimelineTrackerConstants.CREATE_USERNAME_AND_PASSWORD,
            TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS
          }
        );
        System.debug('### Timeline tracker processed successfully for vendor approval: ' + vendorAccount.Id);
      } 
      catch (Exception e) {
        System.debug('### Error processing timeline tracker in createVendorFromVendorRequestId: ' + e.getMessage());
      // Don't re-throw the exception to prevent breaking the vendor creation flow
      }
    }
     

    return vendorAccount;
  }

  private void copyFilesFromVendorRequestToVendor(
    Id vendorRequestId,
    String vendorId
  ) {
    List<ContentDocumentLink> contentDocumentLinks = ContentDocumentLinkSelector.newInstance()
      .selectByParentId(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    List<ContentDocumentLink> newContentDocumentLinks = new List<ContentDocumentLink>();
    for (ContentDocumentLink contentDocumentLink : contentDocumentLinks) {
      ContentDocumentLink newContentDocumentLink = new ContentDocumentLink();
      newContentDocumentLink.ContentDocumentId = contentDocumentLink.ContentDocumentId;
      newContentDocumentLink.LinkedEntityId = vendorId;
      newContentDocumentLinks.add(newContentDocumentLink);
    }
    insert newContentDocumentLinks;
  }

  private List<ContentVersion> getVendorDocumentsByRequestId(String vendorId) {
    Set<Id> vendorIds = new Set<Id>();
    vendorIds.add(vendorId);

    List<ContentDocumentLink> contentDocumentLinks = ContentDocumentLinkSelector.newInstance()
      .selectByParentId(vendorIds, VenlinkDatabase.getWithoutSharingInstance());

    Set<Id> contentDocumentIds = new Set<Id>();
    for (ContentDocumentLink cdl : contentDocumentLinks) {
      contentDocumentIds.add(cdl.ContentDocumentId);
    }

    List<ContentNote> contentNotes = ContentNoteSelector.newInstance()
      .selectById(
        contentDocumentIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );

    Set<Id> existingContentNoteIds = new Set<Id>();
    for (ContentNote note : contentNotes) {
      existingContentNoteIds.add(note.Id);
    }

    Set<Id> filteredContentDocumentIds = new Set<Id>();
    for (Id originalContentDocId : contentDocumentIds) {
      if (existingContentNoteIds.contains(originalContentDocId)) {
        filteredContentDocumentIds.add(null);
      } else {
        filteredContentDocumentIds.add(originalContentDocId);
      }
    }

    if (filteredContentDocumentIds.isEmpty()) {
      return new List<ContentVersion>();
    }

    List<ContentVersion> contentVersions = ContentVersionSelector.newInstance()
      .selectByContentDocumentIds(
        filteredContentDocumentIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    return contentVersions;
  }

  private void copyVendorLocationsFromVendorRequestToVendor(
    Id vendorRequestId,
    String vendorId
  ) {
    List<Vendor_Request_Location__c> vendorLocations = VendorRequestLocationSelector.newInstance()
      .selectByVendorRequestId(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<Vendor_Location__c> newVendorLocations = new List<Vendor_Location__c>();
    for (Vendor_Request_Location__c vendorLocation : vendorLocations) {
      Vendor_Location__c newVendorLocation = new Vendor_Location__c();
      newVendorLocation.Account__c = vendorId;
      newVendorLocation.Location__c = vendorLocation.Vendor_Location__c;
      newVendorLocations.add(newVendorLocation);
    }
    insert newVendorLocations;
  }

  private void copyVendorProductsFromVendorRequestToVendor(
    Id vendorRequestId,
    String vendorId
  ) {
    List<Vendor_Request_Service__c> vendorProducts = VendorRequestServiceSelector.newInstance()
      .selectByVendorRequestId(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<Vendor_Product__c> newVendorProducts = new List<Vendor_Product__c>();
    for (Vendor_Request_Service__c vendorProduct : vendorProducts) {
      Vendor_Product__c newVendorProduct = new Vendor_Product__c();
      newVendorProduct.Account__c = vendorId;
      newVendorProduct.Venlink_Product__c = vendorProduct.Venlink_Product__c;
      newVendorProducts.add(newVendorProduct);
    }
    insert newVendorProducts;
  }

  private void createConflictOfInterestIssueIfNeeded(Id vendorId, String issueCategory, String issueType) {
    try {
      // Validate input parameters
      if(vendorId == null || String.isBlank(String.valueOf(vendorId))) {
        System.debug('### Cannot create Conflict of Interest issue - Vendor ID is null or blank');
        return; // Return instead of throwing exception to not break vendor conversion
      }
      
      if(String.isBlank(issueCategory) || String.isBlank(issueType)) {
        System.debug('### Cannot create Conflict of Interest issue - Issue Category or Type is blank');
        return; // Return instead of throwing exception
      }
      // Find the APPROVE_VENDOR_REQUEST timeline tracker
      List<Timeline_Tracker__c> trackers = TimelineTrackerSelector.newInstance()
        .selectByAccountIdCodeAndRecordTypeId(
          TimelineTrackerProcessor.getRecordTypeId('Actual'),
          vendorId,
          new List<String>{'APPROVE_VENDOR_REQUEST'},
          VenlinkDatabase.getWithoutSharingInstance()
        );

      Timeline_Tracker__c tracker = (trackers.isEmpty()) ? null : trackers[0];
     // System.debug('### Found APPROVE_VENDOR_REQUEST tracker: ' + tracker);

      Issue__c issueRecord = new Issue__c();
      issueRecord.Vendor_Account__c = vendorId;
      issueRecord.Issue_category__c = issueCategory;
      issueRecord.Issue_Type__c = issueType;
      issueRecord.Issue_Status__c = 'Open'; // Default status
      
      // insert issueRecord;
      // System.debug('### Conflict of Interest issue created with ID: ' + issueRecord.Id);
       // Link to timeline tracker if found
      if(tracker != null) {
        issueRecord.Timeline_Tracker__c = tracker.Id;
        //System.debug('### Linked issue to timeline tracker: ' + tracker.Id);
      }

      SystemContextHelper.performDML(issueRecord,'insert');
      //System.debug('### Conflict of Interest issue created with ID: ' + issueRecord.Id);

      // Send email notification
      IssueEmailHelper.sendIssueCreatedNotificationToRequester(issueRecord);
      //System.debug('### Email notification sent for conflict of interest issue');

      // Get issue record with related data for task creation
      Issue__c issueRec = IssueSelector.newInstance()
        .selectById(
          new Set<Id>{ issueRecord.Id },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];

      // Get vendor request from tracker
      Vendor_Request__c vendorRequest = null;
      if(tracker != null && tracker.Vendor_Request__c != null) {
        List<Vendor_Request__c> requests = VendorRequestSelector.newInstance()
          .selectById(new Set<Id>{ tracker.Vendor_Request__c }, VenlinkDatabase.getWithoutSharingInstance());
        vendorRequest = (requests.isEmpty()) ? null : requests[0];
      }

      // Create task if vendor request exists
      if(vendorRequest != null) {
        // Get approval queue group
        Group groupRec = null;
        if(vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c != null) {
          List<Group> groups = GroupSelector.newInstance()
            .selectGroupByDeveloperName(
              new Set<String>{ vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c},
              VenlinkDatabase.getWithoutSharingInstance()
            );
          groupRec = (groups.isEmpty()) ? null : groups[0];
        }

        // Create task
        Task task = new Task();
        task.Subject = 'Review Conflict of Interest Issue';
        task.WhatId = issueRec.Vendor_Account__c;
        task.Issue__c = issueRec.Id;
        task.ActivityDate = System.today();
        task.Requester_Email__c = vendorRequest.createdBy.Email;
        task.Requester_Name__c = vendorRequest.createdBy.Name;
        task.Onboarding_Stage__c = tracker != null ? tracker.Stage__c : null;
        if(groupRec != null) task.OwnerId = groupRec.Id;
        task.Status = 'Not Started';
        task.Type = 'Action Item';
        insert task;

        //System.debug('### Task created for conflict of interest issue with ID: ' + task.Id);

        // Send notification to Vendor Request Approval Queue users
        sendIssueNotification(issueRec, vendorRequest);
      }
      
    } catch (Exception e) {
      System.debug('### Error in createConflictOfInterestIssueIfNeeded: ' + e.getMessage());
      // Log error but don't re-throw to prevent breaking vendor conversion
    }
  }

  public List<VendorDetailWrapper.Document> getVendorDocuments(
    String vendorId
  ) {
    List<ContentVersion> vendorDocuments = getVendorDocumentsByRequestId(
      vendorId
    );
    List<VendorDetailWrapper.Document> documents = new List<VendorDetailWrapper.Document>();
    Customer_Key_Value_Setting__mdt customMetadata = [
      SELECT Label, MasterLabel, DeveloperName, Value__c
      FROM Customer_Key_Value_Setting__mdt
      WHERE DeveloperName = 'Analytics_Base_URL'
    ];
    for (ContentVersion document : vendorDocuments) {
      VendorDetailWrapper.Document doc = new VendorDetailWrapper.Document();
      doc.contentSize = document.ContentSize;
      doc.pathOnClient = document.PathOnClient;
      doc.documentId = document.ContentDocumentId;
      doc.documentName = document.Title;
      doc.documentType = document.Document_Type__c;
      doc.contentVersionId = document.Id;
      doc.documentForceUrl = customMetadata.Value__c;
      documents.add(doc);
    }
    return documents;
  }

  public VendorDetailWrapper getVendorDetails(String vendorId) {
    VendorDetailWrapper vendorAccount = new VendorDetailWrapper();
    List<Account> vendorAccounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    // if (vendorAccounts.isEmpty()) {
    //   throw new CustomException('Vendor record not found');
    // }

    Map<Id, List<Vendor_Product__c>> vendorProductByAcctId = getVendorProductsByAccountId(
      vendorAccounts
    );

    Map<Id, List<Vendor_Location__c>> vendorLocationByAcctId = getVendorLocationsByAccountId(
      vendorAccounts
    );

    if (!vendorAccounts.isEmpty()) {
      Boolean isFavorite = getIsFavAccount(vendorAccounts[0]);      
      vendorAccount = new VendorDetailWrapper(
        vendorAccounts[0],
        vendorProductByAcctId.get(vendorId),
        vendorLocationByAcctId.get(vendorId),
        isFavorite
      );
    }
    return vendorAccount;
  }

  public void addContactAgentForVendor(String vendorId, Set<Id> contactIds) {
    new Cust_VendorContactHelper().addAgentForVendor(vendorId, contactIds);
  }

  public void changeContactAgentForVendor(
    String vendorId,
    String newContactId,
    String oldContactId
  ) {
    new Cust_VendorContactHelper()
      .changeAgentForVendor(vendorId, newContactId, oldContactId);
  }

  public static List<AccountContactRelationWrapper> getContactsByVendorId(String vendorId) {
    List<AccountContactRelationWrapper> contactWrappers = new List<AccountContactRelationWrapper>();
    // Account vendorAccount = AccountSelector.newInstance()
    //   .selectByIds(
    //     new Set<Id>{ vendorId },
    //     VenlinkDatabase.getWithoutSharingInstance()
    //   )[0];
    List<AccountContactRelation> contactsList = AccountContactRelationSelector.newInstance()
      .getAccountContactFromVendorId(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    for (AccountContactRelation contact : contactsList) {
      contactWrappers.add(new AccountContactRelationWrapper(contact));
    }
    return contactWrappers;
  }

  
  public List<ContactWrapper> checkContactOnParent(ContactWrapper contactWrapper) {
    
    // Validate input parameters
    if (contactWrapper == null || String.isBlank(contactWrapper.AccountId) || String.isBlank(contactWrapper.email)) {
        return new List<ContactWrapper>();
    }

    List<Account> vendorAccounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ contactWrapper.AccountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    // If account not found or no parent → return empty list
    if (vendorAccounts.isEmpty()) {
        return new List<ContactWrapper>();
    }
    
    if (vendorAccounts[0].ParentId == null) {
        return new List<ContactWrapper>();
    }
    List<Contact> contactsList = ContactSelector.newInstance()
      .selectByEmailOnParentAccount(
        contactWrapper.email,
        vendorAccounts[0].ParentId,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    // 3. Wrap results
    List<ContactWrapper> wrappers = new List<ContactWrapper>();
    for (Contact c : contactsList) {
        wrappers.add(new ContactWrapper(c));
    }

    return wrappers;
  }

  public map<String, Object> showExistingContact(ContactWrapper contactWrapper) {
      map<String, Object> returnMap = new Map<String, Object>();

      List<Account> vendorAccount = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ contactWrapper.AccountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

      if (String.isNotBlank(contactWrapper.email)) {
      // 1️⃣ Check if a contact with the same email exists on parent account
      List<Contact> existingContacts = ContactSelector.newInstance()
      .selectByEmailOnParentAccount(
        contactWrapper.email,
        vendorAccount[0].ParentId,
        VenlinkDatabase.getWithoutSharingInstance()
      );

      if (!existingContacts.isEmpty()) {
          Contact matchedContact = existingContacts[0];
          List<AccountContactRelation> existingAcrList = AccountContactRelationSelector.newInstance()
          .selectByAccountAndContactId(
              new Set<Id>{ contactWrapper.AccountId },
              new Set<Id>{ matchedContact.Id },
              VenlinkDatabase.getWithoutSharingInstance()
          );

          if (!existingAcrList.isEmpty()) {
            returnMap.put('AlreadyExist', true);
            return returnMap;
          }

          // 4️⃣ ACR exists → Return contact information to UI
          if (!existingContacts.isEmpty()) {
              List<Map<String, Object>> contactDataList = new List<Map<String, Object>>();
              Map<String, Object> contactData = new Map<String, Object>();
              contactData.put('contactId', existingContacts[0].Id);
              contactData.put('firstName', existingContacts[0].FirstName);
              contactData.put('lastName', existingContacts[0].LastName);
              contactData.put('email', existingContacts[0].Email);
              contactData.put('phone', existingContacts[0].Phone);
              contactData.put('title', existingContacts[0].Title);
              contactData.put('contactType', existingContacts[0].Contact_Type__c);
              contactData.put('isActive', existingContacts[0].Active__c);
              contactData.put('fullName', existingContacts[0].FirstName + ' ' + existingContacts[0].LastName);
              contactDataList.add(contactData);
              returnMap.put('hasExistingContacts', true);
              returnMap.put('existingContacts', contactDataList);
              return returnMap;
          }

          // 3️⃣ If ACR does NOT exist → Create it
          if (existingAcrList.isEmpty()) {
              Boolean isNewPrimaryActive = 
                  contactWrapper.contactType == 'Primary' &&
                  contactWrapper.isActive == true;
              // Check if this vendor already has an active Primary
              List<AccountContactRelation> activePrimaryList = new List<AccountContactRelation>();
              if (isNewPrimaryActive) {
                  activePrimaryList = [
                      SELECT Id, IsActive, Contact_Type__c
                      FROM AccountContactRelation
                      WHERE AccountId = :contactWrapper.AccountId
                      AND Contact_Type__c = 'Primary'
                      AND IsActive = true
                  ];
              }
              // 🔹 Only deactivate if at least ONE active primary exists
              if (!activePrimaryList.isEmpty()) {
                  for (AccountContactRelation oldPrimary : activePrimaryList) {
                      oldPrimary.IsActive = false;
                  }
                  update activePrimaryList;
              }
              // 🔹 Insert new ACR
              AccountContactRelation acr = new AccountContactRelation();
              acr.AccountId = contactWrapper.AccountId;
              acr.ContactId = matchedContact.Id;
              acr.Contact_Type__c = contactWrapper.contactType;
              acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : false;
              insert acr;
              returnMap.put('CreatedACR', true);
              return returnMap;
          }
        }
      }
      return returnMap;
  }

   public Boolean createOrDeleteFavouriteAccount(Boolean isFavAccount, Id accountId, Id userId) {
    try {
        if (isFavAccount) {
            // Account IS currently a favorite - REMOVE from favorites (DELETE)
            List<FavouriteAccount__c> favAcc = FavouriteAccountSelector.newInstance()
                .selectByAccountIdAndUserId(accountId, userId);
                        
            if (!favAcc.isEmpty()) {
                delete favAcc;
            }
            return false; // No favorite
        } else { 
            FavouriteAccount__c favAcc = new FavouriteAccount__c();
            favAcc.Account__c = accountId;
            favAcc.User__c = userId;
            insert favAcc;
            
            return true; //  favorite
        }
    } catch (Exception e) {
        return false;
    }
}
  public static Map<String, Object> getContactbyId(String contactId, ContactWrapper contactWrapper) {
    Map<String, Object> returnMap = new Map<String, Object>();
    try {
        System.debug('🔹 Incoming ContactId: ' + contactId);
        System.debug('🔹 Incoming AccountId: ' + contactWrapper.AccountId);
        // 1️⃣ Fetch Contact
        List<Contact> contactList = ContactSelector.newInstance()
            .selectById(
                new Set<Id>{ contactId },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        // 3️⃣ Check if ACR already exists
        List<AccountContactRelation> existingAcr = AccountContactRelationSelector.newInstance()
            .selectByAccountAndContactId(
                new Set<Id>{ contactWrapper.AccountId },
                new Set<Id>{ contactList[0].Id },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (!existingAcr.isEmpty()) {
            returnMap.put('status', 'exists');
            returnMap.put('message', 'This contact is already linked with the vendor.');
            returnMap.put('contactRecord', new ContactWrapper(contactList[0]));
            return returnMap;
        }
        // 4️⃣ Query existing Primary + Active ACR (to deactivate later)
        List<AccountContactRelation> existingPrimaryActive = [
            SELECT Id, ContactId, IsActive, Contact_Type__c
            FROM AccountContactRelation
            WHERE AccountId = :contactWrapper.AccountId
            AND Contact_Type__c = 'Primary'
            AND IsActive = true
            
        ];

        if (!existingPrimaryActive.isEmpty()) {
            for (AccountContactRelation acr : existingPrimaryActive) {
                acr.IsActive = false;  // deactivate old Primary contacts
            }
            
            update existingPrimaryActive;  // update all in one DML
        }
        // 6️⃣ Create new ACR
        AccountContactRelation newAcr = new AccountContactRelation(
            AccountId = contactWrapper.AccountId,
            ContactId = contactList[0].Id,
            Contact_Type__c = contactWrapper.contactType,
            IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : false
        );
        insert newAcr;
        returnMap.put('status', 'created');
        returnMap.put('message', 'New contact linked successfully.');
        returnMap.put('contactRecord', new ContactWrapper(contactList[0]));
        return returnMap;
    }
    catch (Exception e) {
        returnMap.put('status', 'error');
        returnMap.put('message', 'Error occurred: ' + e.getMessage());
        return returnMap;
    }
  }

  public String saveExistingContact (String contactId , String AccountId , String contactType) {
    try {
        List<AccountContactRelation> existingRelations = AccountContactRelationSelector.newInstance()
            .selectByAccountAndContactId(
                new Set<Id>{ AccountId },
                new Set<Id>{ contactId },
                VenlinkDatabase.getWithoutSharingInstance()
            );

        if (!existingRelations.isEmpty()) {
            AccountContactRelation existingAcr = existingRelations[0];
            existingAcr.Contact_Type__c = contactType;
            existingAcr.IsActive = true;
            update existingAcr;
            return 'updated';
        } else {
            AccountContactRelation acr = new AccountContactRelation();
            acr.AccountId = AccountId; // Vendor Account Id
            acr.ContactId = contactId;
            acr.Contact_Type__c = contactType;
            acr.IsActive = true;
            insert acr;
            return 'created';
        }
    } catch (Exception e) {
        throw new CustomAuraHandledException('Failed to save existing contact or new contact: ' + e.getMessage());
    }
  }

  public static String updateExistingContactOnParent(String contactId, ContactWrapper contactWrapper) {
      try {
          if (contactId == null || contactWrapper.accountId == null) {
              throw new CustomAuraHandledException('ContactId or AccountId missing.');
          }
          // 1️⃣ Query and update Contact object
          List<Contact> contactsToUpdate = ContactSelector.newInstance()
              .selectById(
                  new Set<Id>{ contactId },
                  VenlinkDatabase.getWithoutSharingInstance()
              );
          if (contactsToUpdate.isEmpty()) {
              throw new CustomAuraHandledException('Contact not found with the provided contactId.');
          }
          Contact contactToUpdate = contactsToUpdate[0];
          
          // Update contact fields if provided in wrapper
          if (String.isNotBlank(contactWrapper.firstName)) {
              contactToUpdate.FirstName = contactWrapper.firstName;
          }
          if (String.isNotBlank(contactWrapper.lastName)) {
              contactToUpdate.LastName = contactWrapper.lastName;
          }
          if (String.isNotBlank(contactWrapper.title)) {
              contactToUpdate.Title = contactWrapper.title;
          }
          // Update the contact
          update contactToUpdate;
          // 2️⃣ Query ACR for this contact
          List<AccountContactRelation> existingRelations = AccountContactRelationSelector.newInstance()
              .selectByAccountAndContactId(
                  new Set<Id>{ contactWrapper.accountId },
                  new Set<Id>{ contactId },
                  VenlinkDatabase.getWithoutSharingInstance()
              );
          if (!existingRelations.isEmpty()) {
              AccountContactRelation acrToUpdate = existingRelations[0];
              Boolean wantsPrimaryActive =
                  contactWrapper.contactType == 'Primary' &&
                  contactWrapper.isActive == true;

              // Get all Active Primary ACRs
              List<AccountContactRelation> activePrimaryList = [
                  SELECT Id
                  FROM AccountContactRelation
                  WHERE AccountId = :contactWrapper.accountId
                  AND Contact_Type__c = 'Primary'
                  AND IsActive = true
              ];
              Boolean isOnlyPrimaryActive =
                  activePrimaryList.size() == 1 &&
                  activePrimaryList[0].Id == acrToUpdate.Id;
              if (
                  isOnlyPrimaryActive &&
                  (
                      contactWrapper.contactType != 'Primary' || 
                      contactWrapper.isActive == false
                  )
              ) {
                  return 'cannot_change_last_primary_type';
              }
              if (
                  acrToUpdate.Contact_Type__c == 'Primary' &&
                  contactWrapper.isActive == false &&
                  activePrimaryList.size() == 1
              ) {
                  return 'cannot_disable_last_primary';
              }
              if (wantsPrimaryActive) {
                  for (AccountContactRelation oldPrimary : activePrimaryList) {
                      if (oldPrimary.Id != acrToUpdate.Id) {
                          oldPrimary.IsActive = false;
                      }
                  }
                  if (!activePrimaryList.isEmpty()) update activePrimaryList;
              }
              // Apply Updates
              if (String.isNotBlank(contactWrapper.contactType)) {
                  acrToUpdate.Contact_Type__c = contactWrapper.contactType;
              }
              if (contactWrapper.isActive != null) {
                  acrToUpdate.IsActive = contactWrapper.isActive;
              }
              update acrToUpdate;
              return 'updated';
          }
            else {
              // 3️⃣ CREATE NEW ACR — BUT APPLY ALL RULES BEFORE INSERTING
              Boolean isNewPrimary = (contactWrapper.contactType == 'Primary');
              Boolean isNewActive  = (contactWrapper.isActive == true);
              // 🔍 Fetch existing Active Primary
              List<AccountContactRelation> activePrimaryList = [
                  SELECT Id, ContactId, Contact_Type__c, IsActive
                  FROM AccountContactRelation
                  WHERE AccountId = :contactWrapper.accountId
                  AND Contact_Type__c = 'Primary'
                  AND IsActive = true
              ];
              // RULE A: Primary cannot be inactive
              if (isNewPrimary && !isNewActive) {
                  return 'primary_must_be_active';
              }
              // RULE B: If user is inserting a non-primary, but NO Primary Active exists → stop
              if (!isNewPrimary && activePrimaryList.isEmpty()) {
                  return 'must_have_one_primary_active';
              }
              // RULE C: If inserting Primary + Active → deactivate existing primary
              if (isNewPrimary && isNewActive && !activePrimaryList.isEmpty()) {
                  for (AccountContactRelation oldPrimary : activePrimaryList) {
                      oldPrimary.IsActive = false;  // deactivate old one
                  }
                  update activePrimaryList;
              }
              // CREATE the new ACR
              AccountContactRelation acr = new AccountContactRelation();
              acr.AccountId = contactWrapper.accountId;
              acr.ContactId = contactId;
              acr.Contact_Type__c = contactWrapper.contactType;
              acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : true;
              insert acr;
              return 'created';
          }
              } catch (Exception e) {
                  throw new CustomAuraHandledException(
                      'Failed to save existing contact: ' + e.getMessage()
                  );
              }
  }

  public List<BActionItemsWrapper> getActionItemsByVendorId(String vendorId) {
    // Fetch tasks related to the vendor
    List<Task> tasks = TaskSelector.newInstance()
      .getAllTasks(vendorId, VenlinkDatabase.getWithoutSharingInstance());

    // Update task with Account Registration Status
    // for (Task task : tasks) {
    //   if (
    //     task.Id == task.Id &&
    //     task.AccountId != null &&
    //     task.Account.Registration_Status__c != null &&
    //     task.Onboarding_Stage__c == null
    //   ) {
    //     task.Onboarding_Stage__c = task.Account.Registration_Status__c;
    //     update task;
    //     break;
    //   }
    // }
    // Wrap tasks into BActionItemsWrapper
    List<BActionItemsWrapper> actionItems = new List<BActionItemsWrapper>();
    for (Task task : tasks) {
      actionItems.add(new BActionItemsWrapper(task, null));
    }

    return actionItems;
  }

  //Insert a new task for the vendor
  public Id createNewTaskForAccount(BActionItemsWrapper actionItem) {
    Task task = new Task();
    task.Subject = actionItem.subject;
    task.WhatId = actionItem.whatid; // Fixed: use lowercase whatid property
    task.Status = actionItem.Status;
    task.Type = actionItem.Type; // Set the Type field from the action item
    task.taskSubtype = actionItem.taskSubtype;
    task.Description = actionItem.description;
    task.ActivityDate = actionItem.activityDate;
    task.OwnerId = actionItem.ownerId;
    if(String.isNotBlank(actionItem.timelineTrackerId)) {
      task.Timeline_Tracker__c = actionItem.timelineTrackerId;
    }
    System.debug('Creating task with WhatId: ' + actionItem.whatid);
    try{
      insert task;
      return task.Id;
    } catch (Exception e) {
      System.debug('Error creating task: ' + e.getMessage());
      throw new CustomAuraHandledException('Failed to create task: ' + e.getMessage());
    }
  }

  //Insert a new task for Contract Negotiation with vendor request validation
  public Id createNewTaskForContractNegotiation(BActionItemsWrapper actionItem) {
    Vendor_Request__c vendorRequest = null;
    Timeline_Tracker__c tracker = null;
    Issue__c issueRec = null;
    
    // Get timeline tracker if provided
    if(String.isNotBlank(actionItem.timelineTrackerId)) {
      tracker = TimelineTrackerSelector.newInstance()
        .selectById(actionItem.timelineTrackerId, VenlinkDatabase.getWithoutSharingInstance());
    }
    
    // Get vendor request from tracker
    if(tracker != null && tracker.Vendor_Request__c != null) {
      List<Vendor_Request__c> requests = VendorRequestSelector.newInstance()
        .selectById(new Set<Id>{ tracker.Vendor_Request__c }, VenlinkDatabase.getWithoutSharingInstance());
      vendorRequest = (requests.isEmpty()) ? null : requests[0];
    }
    
    //System.debug('Vendorrequest ------------'+ vendorRequest);
    //System.debug('VendorRequest.Answer_1__c ------------'+ (vendorRequest != null ? vendorRequest.Answer_1__c : 'null'));
    
    // Get approval queue group if vendor request exists
    Group groupRec = null;
    if(vendorRequest != null && vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c != null) {
      List<Group> groups = GroupSelector.newInstance()
        .selectGroupByDeveloperName(
          new Set<String>{ vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      groupRec = (groups.isEmpty()) ? null : groups[0];
    }

      // Create and insert task
      Task task = new Task();
      task.Subject = 'Contract Redline Review Request';
      task.WhatId = actionItem.whatid;
      task.Status = actionItem.Status;
      task.Type = actionItem.Type;
      task.taskSubtype = actionItem.taskSubtype;
      task.Description = actionItem.description;
      task.ActivityDate = System.today();
      task.Onboarding_Stage__c = 'Contract Negotiation';
      
      if(vendorRequest != null && vendorRequest.createdBy != null) {
        task.Requester_Name__c = vendorRequest.createdBy.Name;
        task.Requester_Email__c = vendorRequest.createdBy.Email;
      }
      
      // Set owner to group if available, otherwise use provided owner
      if(groupRec != null) {
        task.OwnerId = groupRec.Id;
      } else {
        task.OwnerId = actionItem.ownerId;
      }
      
      if(String.isNotBlank(actionItem.timelineTrackerId)) {
        task.Timeline_Tracker__c = actionItem.timelineTrackerId;
      }
      
      System.debug('Creating Contract Negotiation task with WhatId: ' + actionItem.whatid);
      
      try {
        insert task;  
        
        // Send bell notification for contract redline review request
        Cust_NotificationService.contractRedlineReviewNotification(actionItem.whatid);
          // --- Send contract redline review email notification ---
        List<Account> vendorList = AccountSelector.newInstance()
            .selectByIds(
                new Set<Id>{ actionItem.whatid },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        Account vendor = (vendorList.isEmpty()) ? null : vendorList[0];
        if(vendor != null && vendor.Client_Account__c != null) {
          List<User> legalUsers = Cust_EmailService.getActiveUsersForGroup('Legal_Team_Approval_Queue_Name', vendor.Client_Account__c);

          if(legalUsers != null && !legalUsers.isEmpty()) {
            Cust_EmailService.contractRedlineReviewNotification(vendor, legalUsers, actionItem.attachmentFiles);
          }
        }

        return task.Id;
      } catch (Exception e) {
        System.debug('Error creating Contract Negotiation task: ' + e.getMessage());
        throw new CustomAuraHandledException('Failed to create Contract Negotiation task: ' + e.getMessage());
      }
  }
  //Insert a new task for Contract Negotiation Approval Process
  public Id createNewTaskForContractNegotiationApproval(BActionItemsWrapper actionItem) {
    Vendor_Request__c vendorRequest = null;
    Timeline_Tracker__c tracker = null;
    Issue__c issueRec = null;
    
    // Get timeline tracker if provided
    if(String.isNotBlank(actionItem.timelineTrackerId)) {
      tracker = TimelineTrackerSelector.newInstance()
        .selectById(actionItem.timelineTrackerId, VenlinkDatabase.getWithoutSharingInstance());
    }
    
    // Get vendor request from tracker
    if(tracker != null && tracker.Vendor_Request__c != null) {
      List<Vendor_Request__c> requests = VendorRequestSelector.newInstance()
        .selectById(new Set<Id>{ tracker.Vendor_Request__c }, VenlinkDatabase.getWithoutSharingInstance());
      vendorRequest = (requests.isEmpty()) ? null : requests[0];
    }
    
    System.debug('Vendorrequest ------------'+ vendorRequest);
    System.debug('VendorRequest.Answer_1__c ------------'+ (vendorRequest != null ? vendorRequest.Answer_1__c : 'null'));
    
    // Get approval queue group if vendor request exists
    Group groupRec = null;
    if(vendorRequest != null && vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c != null) {
      List<Group> groups = GroupSelector.newInstance()
        .selectGroupByDeveloperName(
          new Set<String>{ vendorRequest.Client_Account__r.Legal_Team_Approval_Queue_Name__c },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      groupRec = (groups.isEmpty()) ? null : groups[0];
    }

      // Create and insert task
      Task task = new Task();
      task.Subject = 'Contract Negotiation- Approve Contract';
      task.WhatId = actionItem.whatid;
      task.Status = actionItem.Status;
      task.Type = actionItem.Type;
      task.taskSubtype = actionItem.taskSubtype;
      task.Description = actionItem.description;
      task.ActivityDate = System.today();
      task.Onboarding_Stage__c = 'Contract Negotiation';
      task.Requester_Name__c = vendorRequest.CreatedBy.Name;
      task.Requester_Email__c = vendorRequest.CreatedBy.Email;
      task.OwnerId = groupRec.Id; // Assign to queue owner
      
      // Set owner to group if available, otherwise use provided owner
      if(groupRec != null) {
        task.OwnerId = groupRec.Id;
      } else {
        task.OwnerId = actionItem.ownerId;
      }
      
      if(String.isNotBlank(actionItem.timelineTrackerId)) {
        task.Timeline_Tracker__c = actionItem.timelineTrackerId;
      }
      
      System.debug('Creating Contract Negotiation Approval task with WhatId: ' + actionItem.whatid);
      
      try {
        insert task;    
        return task.Id;
      } catch (Exception e) {
        System.debug('Error creating Contract Negotiation Approval task: ' + e.getMessage());
        throw new CustomAuraHandledException('Failed to create Contract Negotiation Approval task: ' + e.getMessage());
      }

  }

  public static List<NotesWrapper> getAssociatedNotesForAccount(Id accountId) {
    List<NotesWrapper> contentNotes = new List<NotesWrapper>();

    List<Venlink_Note__c> venlinkNotes = VenlinkNoteSelector.newInstance()
      .selectByAccountId(
        new Set<Id>{ accountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Venlink_Note__c note : venlinkNotes) {
      contentNotes.add(new NotesWrapper(note));
    }

    System.debug('-----------contentNotes' + contentNotes);
    return contentNotes;
  }

  public Id creatNewNoteForAccount(NotesWrapper notesWrapper) {
    Venlink_Note__c note = new Venlink_Note__c();
    note.Title__c = notesWrapper.title;
    note.Body__c = notesWrapper.content;
    note.Account__c = notesWrapper.accountId;
    insert note;
    return note.Id;
  }

  public map<String, Object> saveNewVendorContact(ContactWrapper contactWrapper) {
      map<String, Object> returnMap = new Map<String, Object>();
      // List<Contact> contactsList = ContactSelector.newInstance()
      //     .selectByAccountId(
      //         new Set<Id>{ contactWrapper.AccountId },
      //         VenlinkDatabase.getWithoutSharingInstance()
      //     );
      //   if (String.isNotBlank(contactWrapper.Email)) {
      //           List<Contact> existingContacts;
                
      //           if (contactWrapper.contactType == 'Insurance Broker') {
      //               // Insurance Broker: Global email validation - check across entire org
      //               existingContacts = ContactSelector.newInstance()
      //                   .selectByEmailGlobal(
      //                       contactWrapper.Email,
      //                       contactWrapper.contactId,
      //                       VenlinkDatabase.getWithoutSharingInstance()
      //                   );
      //           } else {
      //               // Other contact types (Primary, Operational, etc.): Check only parent account contacts
      //               existingContacts = ContactSelector.newInstance()
      //                   .selectByEmailOnParentAccount(
      //                       contactWrapper.Email,
      //                       contactWrapper.contactId,
      //                       contactWrapper.AccountId,
      //                       VenlinkDatabase.getWithoutSharingInstance()
      //                   );
      //           }
      //       }

      // Email validation - check if email already exists for a different contact
        // for (Contact contactRecord : contactsList) {
        //     if (
        //           String.isNotBlank(contactRecord.Email) && 
        //         String.isNotBlank(contactWrapper.Email) &&
        //         contactRecord.Email.toLowerCase() == contactWrapper.Email.toLowerCase() &&
        //         contactWrapper.contactId != contactRecord.Id ) {
        //         returnMap.put(
        //             'EmailValidationMessage',
        //             'Email address is already in use.'
        //         );
        //         return returnMap;
        //     }
        // }

      List<Account> vendorAccount = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ contactWrapper.AccountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

      // Build new or updated Contact
      if (contactWrapper != null) {
      Contact contact = new Contact();
      if (contactWrapper.contactId != null)
          contact.Id = contactWrapper.contactId;
      if (contactWrapper.accountId != null)
          contact.AccountId = vendorAccount[0].ParentId;
      if (contactWrapper.firstName != null)
          contact.FirstName = contactWrapper.firstName;
      if (contactWrapper.lastName != null)
          contact.LastName = contactWrapper.lastName;
      if (contactWrapper.email != null)
          contact.Email = contactWrapper.email;
      if (contactWrapper.phone != null)
          contact.Phone = contactWrapper.phone;
      if (contactWrapper.title != null)
          contact.Title = contactWrapper.title;
      if (contactWrapper.contactType != null)
          contact.Contact_Type__c = contactWrapper.contactType;
      if (contactWrapper.isActive != null) 
          contact.Active__c = contactWrapper.isActive != null ? contactWrapper.isActive : false;  
      insert contact;
      // STEP 1: If new contact is Primary + Active → Deactivate old Primary first
      if (contactWrapper.contactType == 'Primary' && contactWrapper.isActive == true) {
          List<AccountContactRelation> activePrimaryList = [
              SELECT Id, IsActive, Contact_Type__c
              FROM AccountContactRelation
              WHERE AccountId = :contactWrapper.AccountId
              AND Contact_Type__c = 'Primary'
              AND IsActive = true
          ];
          for (AccountContactRelation oldPrimary : activePrimaryList) {
              oldPrimary.IsActive = false;      // deactivate
          }
          if (!activePrimaryList.isEmpty()) {
              update activePrimaryList;
          }
      }
      // STEP 2: Check if ACR already exists for this contact
      List<AccountContactRelation> existingAcr = AccountContactRelationSelector.newInstance()
          .selectByAccountAndContactId(
              new Set<Id>{ contactWrapper.AccountId },
              new Set<Id>{ contact.Id },
              VenlinkDatabase.getWithoutSharingInstance()
          );

      if (existingAcr.isEmpty()) {
          // STEP 3: Create NEW ACR for this contact
          AccountContactRelation acr = new AccountContactRelation();
          acr.AccountId = contactWrapper.AccountId;
          acr.ContactId = contact.Id;
          acr.Contact_Type__c = contactWrapper.contactType;
          acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : false;
          insert acr;
      } else {
          // STEP 4: Update existing ACR for this contact
          AccountContactRelation acrToUpdate = existingAcr[0];
          acrToUpdate.Contact_Type__c = contactWrapper.contactType;
          acrToUpdate.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : false;
          update acrToUpdate;
      }
      returnMap.put('hasExistingContacts', false);
      returnMap.put('contact', contact);


      // Re-fetch contacts to include latest inserted/updated state
      List<AccountContactRelation> acrList = AccountContactRelationSelector.newInstance()
          .getAccountContactFromVendorId(
              new Set<Id>{ contactWrapper.AccountId },
              VenlinkDatabase.getWithoutSharingInstance()
          );
        Boolean hasActivePrimary = false;
        Boolean hasActiveInsuranceBroker = false;
        // Then check the other contacts from the query
        for (AccountContactRelation c : acrList) {
            if (c.IsActive == true && c.Contact_Type__c == 'Primary') {
                hasActivePrimary = true;
            } else if (c.Contact_Type__c == 'Insurance Broker') {
                // For Insurance Broker, active status doesn't matter
                hasActiveInsuranceBroker = true;
            }
            
            if (hasActivePrimary && hasActiveInsuranceBroker) {
                break;
            }
        }
        // Only now decide to update Timeline Tracker
        if (hasActivePrimary && hasActiveInsuranceBroker) {
            List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
                .selectByAccount(
                    new Set<Id>{ contactWrapper.AccountId },
                    VenlinkDatabase.getWithoutSharingInstance()
                );

            if (!vendorRequests.isEmpty() && vendorRequests[0] != null && vendorRequests[0].Answer_1__c == 'Yes') {
                try {
                    TimelineTrackerController.processTimelineTrackers(
                        vendorRequests[0].Id,
                        new List<String>{ TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION },
                        new List<String>{ TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS }
                    );
                    System.debug('### Timeline tracker processed successfully for vendor request: ' + vendorRequests[0].Id);
                } catch (Exception e) {
                    System.debug('### Error processing timeline tracker in saveVendorContact: ' + e.getMessage());
                    // Don't re-throw the exception to prevent breaking the contact save flow
                }
            }
        }

        // Update vendor request from Primary contact
        // List<Contact> contactList = ContactSelector.newInstance()
        //     .selectByAccountIdWithType(
        //         new Set<Id>{ contactWrapper.AccountId },
        //         'Primary',
        //         VenlinkDatabase.getWithoutSharingInstance()
        //     );

        // if (!contactList.isEmpty()) {
        //     List<Account> Account1 = AccountSelector.newInstance()
        //         .selectByIds(
        //             new Set<Id>{ contactList[0].AccountId },
        //             VenlinkDatabase.getWithoutSharingInstance()
        //         );

        //     List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
        //         .selectById(
        //             new Set<Id>{ Account1[0].Vendor_Request__c },
        //             VenlinkDatabase.getWithoutSharingInstance()
        //         );

        //     vendorRequests[0].First_Name__c = contactList[0].FirstName;
        //     vendorRequests[0].Last_Name__c = contactList[0].LastName;
        //     vendorRequests[0].Email__c = contactList[0].Email;
        //     vendorRequests[0].Mobile__c = contactList[0].Phone;
        //     update vendorRequests[0];
        //     returnMap.put('vendorRequests', vendorRequests);
        // }
      }
      return returnMap;
  }

  public Map<String, Object> saveVendorContact(ContactWrapper contactWrapper) {
    Map<String, Object> returnMap = new Map<String, Object>();

    List<Account> vendorAccount = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ contactWrapper.AccountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

      if (String.isNotBlank(contactWrapper.Email)) {
              List<Contact> existingContacts;
              
              if (contactWrapper.contactType == 'Insurance Broker') {
                  // Insurance Broker: Global email validation - check across entire org
                  existingContacts = ContactSelector.newInstance()
                      .selectByEmailGlobal(
                          contactWrapper.Email,
                          contactWrapper.contactId,
                          VenlinkDatabase.getWithoutSharingInstance()
                      );
              } else {
                  // Other contact types (Primary, Operational, etc.): Check only parent account contacts
                  existingContacts = ContactSelector.newInstance()
                      .selectByEmailOnParentAccount(
                          contactWrapper.Email,
                          vendorAccount[0].ParentId,
                          VenlinkDatabase.getWithoutSharingInstance()
                      );
              }

              // if (!existingContacts.isEmpty()) {
              //     returnMap.put(
              //         'EmailValidationMessage',
              //         'Email address is already in use.'
              //     );
              //     return returnMap;
              // }
          }

    // Build new or updated Contact
    if(contactWrapper.contactType != 'Insurance Broker'  ){
    Contact contact = new Contact();
    if (contactWrapper.contactId != null)
        contact.Id = contactWrapper.contactId;
    // if (contactWrapper.accountId != null)
    //     contact.AccountId = vendorAccount[0].ParentId;
    if (contactWrapper.firstName != null)
        contact.FirstName = contactWrapper.firstName;
    if (contactWrapper.lastName != null)
        contact.LastName = contactWrapper.lastName;
    if (contactWrapper.email != null)
        contact.Email = contactWrapper.email;
    if (contactWrapper.phone != null)
        contact.Phone = contactWrapper.phone;
    if (contactWrapper.title != null)
        contact.Title = contactWrapper.title;
    update contact;

    List<AccountContactRelation> existingAcr = AccountContactRelationSelector.newInstance()
        .selectByAccountAndContactId(
            new Set<Id>{ contactWrapper.AccountId },
            new Set<Id>{ contact.Id },
            VenlinkDatabase.getWithoutSharingInstance()
        );

    if (!existingAcr.isEmpty()) {
        AccountContactRelation acrToUpdate = existingAcr[0];
        // User input
        Boolean newIsPrimaryActive =
            contactWrapper.contactType == 'Primary' &&
            contactWrapper.isActive == true;
        Boolean newTypeIsPrimary = contactWrapper.contactType == 'Primary';
        Boolean newIsActive = contactWrapper.isActive == true;

        // Fetch all ACTIVE PRIMARY ACRs for this Account
        List<AccountContactRelation> activePrimaryList = [
            SELECT Id
            FROM AccountContactRelation
            WHERE AccountId = :contactWrapper.AccountId
            AND Contact_Type__c = 'Primary'
            AND IsActive = true
        ];

        Boolean isOnlyPrimaryActive =
            activePrimaryList.size() == 1 &&
            activePrimaryList[0].Id == acrToUpdate.Id;

        if (isOnlyPrimaryActive &&
            (
                contactWrapper.contactType != 'Primary' ||
                contactWrapper.isActive == false
            )
        ) {
            returnMap.put('error', 'cannot_change_last_primary');
            return returnMap;
        }

        if (newIsPrimaryActive) {
            for (AccountContactRelation acr : activePrimaryList) {
                if (acr.Id != acrToUpdate.Id) {
                    acr.IsActive = false;
                }
            }
            if (!activePrimaryList.isEmpty()) {
                update activePrimaryList;
            }
        }

        if (String.isNotBlank(contactWrapper.contactType)) {
            acrToUpdate.Contact_Type__c = contactWrapper.contactType;
        }
        if (contactWrapper.isActive != null) {
            acrToUpdate.IsActive = contactWrapper.isActive;
        }
        update acrToUpdate;
        returnMap.put('updatedACR', true);
        return returnMap;
    }
    // Re-fetch contacts to include latest inserted/updated state
      List<AccountContactRelation> acrList = AccountContactRelationSelector.newInstance()
          .getAccountContactFromVendorId(
              new Set<Id>{ contactWrapper.AccountId },
              VenlinkDatabase.getWithoutSharingInstance()
          );
        Boolean hasActivePrimary = false;
        Boolean hasActiveInsuranceBroker = false;
        // Then check the other contacts from the query
        for (AccountContactRelation c : acrList) {
            if (c.IsActive == true && c.Contact_Type__c == 'Primary') {
                hasActivePrimary = true;
            } else if (c.Contact_Type__c == 'Insurance Broker') {
                // For Insurance Broker, active status doesn't matter
                hasActiveInsuranceBroker = true;
            }
            
            if (hasActivePrimary && hasActiveInsuranceBroker) {
                break;
            }
        }
        // Only now decide to update Timeline Tracker
        if (hasActivePrimary && hasActiveInsuranceBroker) {
            List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
                .selectByAccount(
                    new Set<Id>{ contactWrapper.AccountId },
                    VenlinkDatabase.getWithoutSharingInstance()
                );

            if (!vendorRequests.isEmpty() && vendorRequests[0] != null && vendorRequests[0].Answer_1__c == 'Yes') {
                try {
                    TimelineTrackerController.processTimelineTrackers(
                        vendorRequests[0].Id,
                        new List<String>{ TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION },
                        new List<String>{ TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS }
                    );
                    System.debug('### Timeline tracker processed successfully for vendor request: ' + vendorRequests[0].Id);
                } catch (Exception e) {
                    System.debug('### Error processing timeline tracker in saveVendorContact: ' + e.getMessage());
                    // Don't re-throw the exception to prevent breaking the contact save flow
                }
            }
        }
      }
        return returnMap;
  }

  public Map<String, Object> saveInsuranceBrokerContact(ContactWrapper contactWrapper) {
    return new Cust_VendorContactHelper().saveInsuranceBrokerContact(contactWrapper);
  }

  public Map<String, Object> checkAcrOnSameVendorAccount(String email, String accountId) {
    return new Cust_VendorContactHelper().checkAcrOnSameVendorAccount(email, accountId);
  }

  public Map<String, Object> getInsuranceBrokerContactForEdit(String contactId, String vendorAccountId) {
    return new Cust_VendorContactHelper().getInsuranceBrokerContactForEdit(vendorAccountId, contactId);
  }

  public Map<String, Object> getContactByEmail(String email) {
    return new Cust_VendorContactHelper().getContactByEmail(email);
  }
 

  /**
   * Converts a private Contact to a Person Account
   * @param contactId The ID of the Contact to convert
   * @return The ID of the newly created Person Account
   */
  public Id createPersonAccountForInsuranceBroker(String FirstName, String LastName, String Email , String Phone, String Title, String AccountId, Boolean isActive) {
    try {
      // Step 2: Get the Person Account Record Type ID
      Id personAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Insurance_Broker')
        .getRecordTypeId();

      // Step 3: Create the Person Account with Contact information
      Account personAccount = new Account();
      personAccount.RecordTypeId = personAccountRecordTypeId;
      personAccount.FirstName = FirstName;
      personAccount.LastName = LastName;
      personAccount.PersonEmail = Email;
      personAccount.Phone = Phone;
      personAccount.PersonTitle = Title;
      personAccount.Active__pc = true; // Custom field to mark active Person Accounts
      // Insert the Person Account
      insert personAccount;

      Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId = :personAccount.Id LIMIT 1
      ];

      AccountContactRelation acr = new AccountContactRelation();
      acr.AccountId = AccountId;
      acr.ContactId = con.Id;
      acr.IsActive = isActive;
      acr.Contact_Type__c = 'Insurance Broker';
      insert acr;
      System.debug(' Person Account ' + personAccount.Id);
      List<AccountContactRelation> acrList= [Select Id, Contact_Type__c, IsActive FROM AccountContactRelation Where AccountId =:AccountId ];

    Boolean hasActivePrimary = false;
    Boolean hasInsuranceBroker = false;

    // Then check the other contacts from the query
    for (AccountContactRelation c : acrList) {
        if (c.Contact_Type__c == 'Primary' && c.IsActive == true) {
            hasActivePrimary = true;
        } else if (c.Contact_Type__c == 'Insurance Broker') {
            hasInsuranceBroker = true;
        }
        if (hasActivePrimary && hasInsuranceBroker) {
            break;
        }
    }

    // Only now decide to update Timeline Tracker
    if (hasActivePrimary && hasInsuranceBroker) {
        List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
            .selectByAccount(
                new Set<Id>{ AccountId },
                VenlinkDatabase.getWithoutSharingInstance()
            );

        if (!vendorRequests.isEmpty() && vendorRequests[0] != null && vendorRequests[0].Answer_1__c == 'Yes') {
            try {
                TimelineTrackerController.processTimelineTrackers(
                    vendorRequests[0].Id,
                    new List<String>{ TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION },
                    new List<String>{ TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS }
                );
                System.debug('### Timeline tracker processed successfully for vendor request: ' + vendorRequests[0].Id);
            } catch (Exception e) {
                System.debug('### Error processing timeline tracker in saveVendorContact: ' + e.getMessage());
                // Don't re-throw the exception to prevent breaking the contact save flow
            }
        }
    }
      return personAccount.Id;
    } catch (Exception e) {
      LogWrapper log = new LogWrapper();
      log.logType = 'Error';
      log.module = 'Cust_VendorServiceImpl';
      log.method= 'createPersonAccountForInsuranceBroker';
      log.errorMessage = 'Failed to create Person Account for Insurance Broker: ' + e.getMessage();
      log.stackTrace = e.getStackTraceString();
      log.parameters = 'FirstName: ' + FirstName + ', LastName: ' + LastName + ', Email: ' + Email + ', Phone: ' + Phone + ', Title: ' + Title + ', AccountId: ' + AccountId + ', isActive: ' + isActive;

      LogController.createLog(log);
      System.debug('### LogWrapper created: ' + log);
      throw new CustomException('Failed to create Person Account for Insurance Broker: ' + e.getMessage());
    }
  }

  public Id saveVendorAccountInformation(VendorDetailWrapper vendorDetail) {
    Account vendorAccount = new Account();
    vendorAccount.Name = vendorDetail.name;
    vendorAccount.Legal_Entity_Name__c = vendorDetail.legalEntityName;
    vendorAccount.Phone = vendorDetail.phone;
    vendorAccount.Website = vendorDetail.website;
    vendorAccount.Client_Vendor_Code_Number__c = vendorDetail.clientVendorId;
    vendorAccount.Non_Compliant_Reason__c = vendorDetail.nonCompliantReason;
    vendorAccount.Business_Units__c = vendorDetail.businessUnits;
    vendorAccount.ShippingStreet = vendorDetail.physicalStreet;
    vendorAccount.ShippingCity = vendorDetail.physicalCity;
    vendorAccount.ShippingState = vendorDetail.physicalState;
    vendorAccount.ShippingCountry = vendorDetail.physicalCountry;
    vendorAccount.ShippingPostalCode = vendorDetail.physicalPin;
    vendorAccount.BillingStreet = vendorDetail.remitStreet;
    vendorAccount.BillingCity = vendorDetail.remitCity;
    vendorAccount.BillingCountry = vendorDetail.remitCountry;
    vendorAccount.BillingState = vendorDetail.remitState;
    vendorAccount.BillingPostalCode = vendorDetail.remitPin;
    vendorAccount.Payment_Type__c = vendorDetail.paymentType;
    vendorAccount.Payment_Term__c = vendorDetail.paymentTerm;
    vendorAccount.Bank_Name__c = vendorDetail.bankName;
    vendorAccount.Last_Registered_By__c = vendorDetail.lastRegister;
    vendorAccount.Account_Type__c = vendorDetail.accountType;
    vendorAccount.Routing_Number__c = vendorDetail.routingNumber;
    vendorAccount.Tax_ID_Type__c = vendorDetail.taxIdType;
    vendorAccount.Tax_ID_Number__c = vendorDetail.taxIdNumber;
    vendorAccount.Tax_Classification__c = vendorDetail.taxClassification;
    vendorAccount.LLC_Classification__c = vendorDetail.llcClassification;
    vendorAccount.Other_Tax_Classification__c = vendorDetail.otherTaxClassification;
    vendorAccount.Account_Number__c = vendorDetail.accountNumber;
    vendorAccount.Routing_Number__c = vendorDetail.routingNumber;
    vendorAccount.Remit_Email_Address__c = vendorDetail.remitEmail;
    vendorAccount.ID = vendorDetail.accountId;
    // vendorAccount.Type = vendorDetail.type;
    vendorAccount.Vendor_Type__c = vendorDetail.vendorType;
    vendorAccount.Onboarding_Notes__c = vendorDetail.onboardingNotes;
    vendorAccount.parentId = vendorDetail.parentAccountId;
    vendorAccount.Account_Type__c = vendorDetail.accountType;
    vendorAccount.X1099_Override_Checkbox__c = vendorDetail.x1099Override;
    vendorAccount.X1099_Override__c = vendorDetail.x1099OverrideName;
    vendorAccount.Subcontractors__c = vendorDetail.subcontractors;
    vendorAccount.Subsidiaries__c = vendorDetail.subsidiaries;
    vendorAccount.Vendor_Request__c = vendorDetail.vendorRequestId;
    vendorAccount.IBAN__c = vendorDetail.iban;
    vendorAccount.SWIFT_BIC_Code__c = vendorDetail.swiftBicCode;
    update vendorAccount;

    List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
        .selectById(new Set<Id>{ vendorDetail.vendorRequestId }, VenlinkDatabase.getWithoutSharingInstance());

      if (areAllFieldsFilled(vendorDetail)) {
        List<Vendor_Request__c> vendorRequestsList = VendorRequestSelector.newInstance()
            .selectById(
                new Set<Id>{ vendorDetail.vendorRequestId },
                VenlinkDatabase.getWithoutSharingInstance()
            );

        if (!vendorRequestsList.isEmpty() && vendorRequestsList[0] != null && vendorRequestsList[0].Answer_1__c == 'Yes') {
            try {
                TimelineTrackerController.processTimelineTrackers(
                    vendorAccount.Id,
                    new List<String>{ TimelineTrackerConstants.COMPLETE_COMPANY_PROFILE },
                    new List<String>{
                        TimelineTrackerConstants.PROVIDE_CONTACT_INFORMATION,
                        TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS
                    }
                );
                System.debug('### Timeline tracker processed successfully for vendor account: ' + vendorAccount.Id);
            } catch (Exception e) {
                System.debug('### Error processing timeline tracker in saveVendorAccountInformation: ' + e.getMessage());
                // Don't re-throw the exception to prevent breaking the account save flow
            }
        }
    }

    return vendorAccount.Id;

  }

  private Boolean areAllFieldsFilled(VendorDetailWrapper vendorDetail) {
    // Basic required fields validation
    Boolean basicFieldsValid = !(
        String.isBlank(vendorDetail.name) ||
        String.isBlank(vendorDetail.phone) ||
        String.isBlank(vendorDetail.website) ||
        String.isBlank(vendorDetail.clientVendorId) ||
        String.isBlank(vendorDetail.physicalStreet) ||
        String.isBlank(vendorDetail.physicalCity) ||
        String.isBlank(vendorDetail.physicalState) ||
        String.isBlank(vendorDetail.physicalCountry) ||
        String.isBlank(vendorDetail.physicalPin) ||
        String.isBlank(vendorDetail.remitStreet) ||
        String.isBlank(vendorDetail.remitCity) ||
        String.isBlank(vendorDetail.remitState) ||
        String.isBlank(vendorDetail.remitCountry) ||
        String.isBlank(vendorDetail.remitPin) ||
        String.isBlank(vendorDetail.paymentType) ||
        String.isBlank(vendorDetail.paymentTerm) ||
        String.isBlank(vendorDetail.bankName) ||
        String.isBlank(vendorDetail.accountType) ||
        String.isBlank(vendorDetail.taxIdType) ||
        String.isBlank(vendorDetail.taxIdNumber) ||
        String.isBlank(vendorDetail.taxClassification) ||
        String.isBlank(vendorDetail.otherTaxClassification) ||
        String.isBlank(vendorDetail.remitEmail)
    );
    
    if (!basicFieldsValid) {
        return false;
    }
    
    // Payment type specific validation
    if ('International'.equals(vendorDetail.paymentType)) {
        // For International payment type: IBAN and BIC are required
        return !(
            String.isBlank(vendorDetail.iban) ||
            String.isBlank(vendorDetail.swiftBicCode)
        );
    } else {
        // For other payment types: Account Number and Routing Number are required
        return !(
            String.isBlank(vendorDetail.accountNumber) ||
            String.isBlank(vendorDetail.routingNumber)
        );
    }
}


  public Id saveVendorProduct(VendorProductWrapper vendorProductWrapper) {
    // Query for existing Vendor_Product__c records
    List<Vendor_Product__c> existingProducts = [
      SELECT Id
      FROM Vendor_Product__c
      WHERE
        Account__c = :vendorProductWrapper.AccountId
        AND Venlink_Product__c = :vendorProductWrapper.VenlinkProduct
      LIMIT 1
    ];

    // If an existing record is found, return its Id
    if (!existingProducts.isEmpty()) {
      return existingProducts[0].Id;
    }

    // Otherwise, insert a new record
    Vendor_Product__c vendorProduct = new Vendor_Product__c();
    vendorProduct.Account__c = vendorProductWrapper.AccountId;
    vendorProduct.Venlink_Product__c = vendorProductWrapper.VenlinkProduct;
    insert vendorProduct;

    return vendorProduct.Id;
  }

  public Id saveProductLocation(VendorLocationWrapper vendorLocationWrapper) {
    List<Vendor_Location__c> existingLocations = [
      SELECT Id
      FROM Vendor_Location__c
      WHERE
        Account__c = :vendorLocationWrapper.AccountId
        AND Location__c = :vendorLocationWrapper.LocationId
      LIMIT 1
    ];

    if (!existingLocations.isEmpty()) {
      return existingLocations[0].Id;
    }

    Vendor_Location__c vendorLocation = new Vendor_Location__c();
    if (vendorLocationWrapper.LocationId != null) {
      system.debug(
        'vendorLocationWrapper.AccountId' + vendorLocationWrapper.AccountId
      );
      vendorLocation.Account__c = vendorLocationWrapper.AccountId;
      system.debug(
        'vendorLocationWrapper.LocationId' + vendorLocationWrapper.LocationId
      );
      vendorLocation.Location__c = vendorLocationWrapper.LocationId;
      insert vendorLocation;
    }
    return vendorLocation.Id;
  }

  public List<VendorDetailWrapper.Document> getContentVersionRecord(
    List<Id> contentDocumentIds
  ) {
    Set<Id> contentDocumentIdSet = new Set<Id>(contentDocumentIds);
    List<ContentVersion> contentVersions = ContentVersionSelector.newInstance()
      .selectByContentDocumentIds(
        contentDocumentIdSet,
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<VendorDetailWrapper.Document> documents = new List<VendorDetailWrapper.Document>();
    Customer_Key_Value_Setting__mdt customMetadata = [
      SELECT Label, MasterLabel, DeveloperName, Value__c
      FROM Customer_Key_Value_Setting__mdt
      WHERE DeveloperName = 'Analytics_Base_URL'
    ];
    for (ContentVersion document : contentVersions) {
      VendorDetailWrapper.Document doc = new VendorDetailWrapper.Document();
      doc.contentSize = document.ContentSize;
      doc.pathOnClient = document.PathOnClient;
      doc.documentId = document.ContentDocumentId;
      doc.documentName = document.Title;
      doc.documentType = document.Document_Type__c;
      doc.contentVersionId = document.Id;
      doc.documentForceUrl = customMetadata.Value__c;
      documents.add(doc);
    }
    return documents;
  }

  public Id rejectVendor(String vendorRequestId, String reason) {
    Account vendorAccount = new Account(Id = vendorRequestId);
    vendorAccount.Account_Status__c = 'Canceled';
    vendorAccount.Rejection_Reason__c = reason;
    update vendorAccount;
    List<Task> tasks = TaskSelector.newInstance()
      .selectOpenTaskByWhatId(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Task task : tasks) {
      task.Status = 'Rejected';
      task.Completed_By__c = UserInfo.getUserId();
      task.Completed_On__c = System.now();
      update task;
    }

    List<Account> vendors = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    List<String> emails = new List<String>();
    emails.add(vendors[0].Vendor_Request__r.CreatedBy.Email);
    if (vendors[0].Vendor_Request__r.Email__c != null) {
      emails.add(vendors[0].Vendor_Request__r.Email__c);
    }
    // Cust_EmailService.vendorRequestRejection(
    //   vendors[0].Vendor_Request__c,
    //   emails
    // );
    Cust_NotificationService.VendorRequestRejectNotification(
      vendors[0].Vendor_Request__c
    );

    return vendorAccount.Id;
  }

  public void deleteVendorDocuments(List<Id> documentIds) {
    try {
      List<ContentDocument> contentDocuments = [
        SELECT Id
        FROM ContentDocument
        WHERE Id IN :documentIds
      ];
      delete contentDocuments;
    } catch (DmlException e) {
      throw new CustomException(
        'Failed to delete vendor documents: ' + e.getMessage()
      );
    }
  }

  public Id updateVendorOnboardingToApproved(String vendorId) {
    // Fetch tasks related to the vendor
    List<Task> tasks = TaskSelector.newInstance()
      .getAllTasks(vendorId, VenlinkDatabase.getWithoutSharingInstance());

    // Update task with Account Registration Status
    // for (Task task : tasks) {
    //   if (
    //     task.Id == task.Id &&
    //     task.AccountId != null &&
    //     task.Account.Registration_Status__c != null &&
    //     task.Onboarding_Stage__c == null
    //   ) {
    //     task.Onboarding_Stage__c = task.Account.Registration_Status__c;
    //     update task;
    //     break;
    //   }
    // }

    // Call the helper to update vendor onboarding to approved
    return new Cust_VendorApproveHelper()
      .updateVendorOnboardingToApproved(vendorId);
  }

  public class CustomException extends Exception {
  }

  public List<Venlink_Product__c> getAllVenlinkProducts() {
    List<Venlink_Product__c> venlinkProducts = VenlinkProductSelector.newInstance()
      .getAllProducts(VenlinkDatabase.getWithoutSharingInstance());
    System.debug('Venlink Products retrieved: ' + venlinkProducts);
    return venlinkProducts;
  }

  public Map<String, Object> getAssociatedLocations(String accountId) {
    Map<String, Object> returnMap = new Map<String, Object>();
    List<Venlink_Product__c> venlinkProducts = VenlinkProductSelector.newInstance()
      .getAssociatedServices(
        new Set<Id>{ accountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    returnMap.put('Venlink_Product__c', venlinkProducts);
    List<Object> Locations = [
      SELECT Id, Name
      FROM Location
      WHERE Client_Account__c = :accountId AND parentLocation__c != NULL
      ORDER BY Name ASC
    ];
    returnMap.put('Location', Locations);
    return returnMap;
  }

  public Id saveApplicableVendorType(VendorDetailWrapper vendorDetailWrapper) {
    try {
      Account vendorAccount = new Account(Id = vendorDetailWrapper.accountId);
      vendorAccount.Applicable_Vendor_Types__c = String.join(
        vendorDetailWrapper.applicableVendorTypeList,
        ';'
      );
       vendorAccount.Required_Onboarding_Documents__c = vendorDetailWrapper.applicableOnboardingDocumentsList;
      vendorAccount.Applicable_Agreement_Types__c = String.join(
        vendorDetailWrapper.applicableAgreementTypeList,
        ';'
        );
        vendorAccount.Customer_Payment_Type__c = String.join(
          vendorDetailWrapper.customerPaymentTypeList,
          ';'
        );
      update vendorAccount;
      return vendorAccount.Id;
    } catch (Exception e) {
      throw new CustomException(
        'Failed to save applicable vendor type: ' + e.getMessage()
      );
    }
  }

  public void deleteVendorDetails(Id vendorId) {
    // Fetch the vendor account
    List<Account> vendorAccounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (vendorAccounts.isEmpty()) {
      throw new CustomException('Vendor not found');
    }
    delete vendorAccounts[0];
  }

  public void inactivateVendor(Id vendorId) {
    // Fetch the vendor account
    List<Account> vendorAccounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (vendorAccounts.isEmpty()) {
      throw new CustomException('Vendor not found');
    }
    Cust_NotificationService.inactivateVendorNotification(vendorId);
    // Update the account status to "Inactivated"
    vendorAccounts[0]
      .Account_Status__c = Cust_Constants.ACCOUNT_STATUS_INACTIVE;
    update vendorAccounts;

    Task task = new Task();
    task.WhatId = vendorId;
    task.Status = 'Completed';
    task.Completed_By__c = UserInfo.getUserId();
    task.Completed_On__c = System.now();
    task.Onboarding_Stage__c = 'Vendor Inactivated';
    task.Requester_Email__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Email;
    task.Requester_Name__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Name;
    task.ActivityDate = Date.today();
    task.Type = 'Onboarding';
    task.Description = 'Vendor account has been inactivated';
    insert task;
  }

  public void reactivateVendor(Id vendorId) {
    // Fetch the vendor account
    List<Account> vendorAccounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    Cust_NotificationService.reactivatedVendorNotification(vendorId);
    vendorAccounts[0].Registration_Status__c = 'Vendor Registration';
    update vendorAccounts;
    if (vendorAccounts.isEmpty()) {
      throw new CustomException('Vendor not found');
    }

    // Update the account status to "Active"
    vendorAccounts[0]
      .Account_Status__c = Cust_Constants.ACCOUNT_STATUS_ONBOARDING_IN_PROGRESS;
    update vendorAccounts;

    Task task = new Task();
    task.WhatId = vendorId;
    task.Status = 'Completed';
    task.Completed_By__c = UserInfo.getUserId();
    task.Completed_On__c = System.now();
    task.Onboarding_Stage__c = 'Vendor Reactivated';
    task.Requester_Email__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Email;
    task.Requester_Name__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Name;
    task.ActivityDate = Date.today();
    task.Type = 'Onboarding';
    task.Description = 'Vendor account has been reactivated';
    insert task;

    Task TaskRecord = new Task();
    TaskRecord.WhatId = vendorId;
    TaskRecord.Status = 'Not Started';
    TaskRecord.Completed_By__c = UserInfo.getUserId();
    TaskRecord.Completed_On__c = System.now();
    task.Requester_Email__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Email;
    task.Requester_Name__c = vendorAccounts[0].Vendor_Request__r.CreatedBy.Name;
    TaskRecord.Onboarding_Stage__c = 'Vendor Registration (R)';
    TaskRecord.ActivityDate = Date.today();
    TaskRecord.Type = 'Onboarding';
    insert TaskRecord;
  }
  public Assessments__c upsertAssessments(AssessmentWrapper wrapper) {
    System.debug('wrapper---------------------------' + wrapper);
    String accountId = wrapper.accountId;
    Assessments__c assessment = new Assessments__c();
    if (String.isNotBlank(wrapper.assessmentId)) {
      assessment.Id = wrapper.assessmentId;
    }
    List<RecordType> getRecordType = RecordTypeSelector.newInstance()
      .selectByNameAndSObject(
        wrapper.recordType,
        'Assessments__c',
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (wrapper.assessmentId == null && wrapper.accountId != null) {
      assessment.Account__c = wrapper.accountId;
    }
    if (
      getRecordType != null &&
      !getRecordType.isEmpty() &&
      getRecordType[0].Id != null
    )
      assessment.RecordTypeId = getRecordType[0].Id;
    if (wrapper.assessmentDate != null) {
      assessment.Assessment_Completion_Date__c = wrapper.assessmentDate;
    } else {
      assessment.Assessment_Completion_Date__c = Date.today();
    }
    if (wrapper.emrRate != null)
      assessment.EMR_Rate__c = wrapper.emrRate;
    if (wrapper.yearStartedRecordingStatistics != null)
      assessment.Year_you_Started_Recording_Statistics__c = wrapper.yearStartedRecordingStatistics;
    if (wrapper.osha300AForms != null)
      assessment.OSHA_300A_Forms_for_Past_3_Years__c = wrapper.osha300AForms;
    if (wrapper.osha300Logs != null)
      assessment.OSHA_300_Logs__c = wrapper.osha300Logs;
    if (wrapper.ncciWorkersCompLetter != null)
      assessment.NCCI_Workers_Comp_Letter__c = wrapper.ncciWorkersCompLetter;
    if (wrapper.trirScore != null)
      assessment.TRIR_Score__c = wrapper.trirScore;
    if (wrapper.deliverProducts != null)
      assessment.Deliver_Products_or_Goods__c = wrapper.deliverProducts;
    if (wrapper.fatalities != null)
      assessment.Fatalities__c = wrapper.fatalities;
    if (wrapper.documentedAndSignedHSEPolicy != null)
      assessment.Documented_and_Signed_HSE_Policy__c = wrapper.documentedAndSignedHSEPolicy;
    if (wrapper.performReviewsToMakeImprovements != null)
      assessment.Perform_Reviews_to_Make_Improvements__c = wrapper.performReviewsToMakeImprovements;
    if (wrapper.companyBeenProsecuted != null)
      assessment.Company_been_Prosecuted__c = wrapper.companyBeenProsecuted;
    if (wrapper.riskManagementProcedureAndRegister != null)
      assessment.Risk_Management_Procedure_and_Register__c = wrapper.riskManagementProcedureAndRegister;
    if (wrapper.reportingMonthlySafetyStatistics != null)
      assessment.Reporting_Monthly_Safety_Statistics__c = wrapper.reportingMonthlySafetyStatistics;
    if (wrapper.documentedImplementedManagementSystem != null)
      assessment.Documented_Implemented_Management_System__c = wrapper.documentedImplementedManagementSystem;
    if (wrapper.oshaCitationsPresent != null)
      assessment.OSHA_Citations_Present__c = wrapper.oshaCitationsPresent;
    if (wrapper.utilizeContractEmployeesTempAgencies != null)
      assessment.Utilize_Contract_Employees_Temp_Agencie__c = wrapper.utilizeContractEmployeesTempAgencies;
    if (wrapper.ownRentBorrowOrLeaseEquipment != null)
      assessment.Own_Rent_Borrow_or_Lease_Equipment__c = wrapper.ownRentBorrowOrLeaseEquipment;
    if (wrapper.vendorProvideProfessionalService != null)
      assessment.Vendor_provide_professional_service__c = wrapper.vendorProvideProfessionalService;
    if (wrapper.vendorHaveVehiclesUsedForWork != null)
      assessment.Vendor_have_vehicles_used_for_work__c = wrapper.vendorHaveVehiclesUsedForWork;
    if (wrapper.vendorTransportHazardousMaterial != null)
      assessment.Vendor_transport_hazardous_material__c = wrapper.vendorTransportHazardousMaterial;
    if (wrapper.vendorUseAnyAircraftForWork != null)
      assessment.Vendor_use_any_aircraft_for_work__c = wrapper.vendorUseAnyAircraftForWork;
    if (wrapper.provideSoftwareOrAccessSystemsData != null)
      assessment.Provide_Software_or_Access_Systems_Data__c = wrapper.provideSoftwareOrAccessSystemsData;
    if (wrapper.dronesToPerformWork != null)
      assessment.Vendor_use_unmanned_aerial_vehicles__c = wrapper.dronesToPerformWork;
    if (wrapper.drillingDownholeUndergroundWork != null)
      assessment.Drilling_Downhole_Underground_Work__c = wrapper.drillingDownholeUndergroundWork;
    if (wrapper.additionalInsuredStatus != null)
      assessment.Additional_Insured_Status__c = wrapper.additionalInsuredStatus;
    if (wrapper.waiverOfSubrogation != null)
      assessment.Waiver_of_Subrogation__c = wrapper.waiverOfSubrogation;
    if (wrapper.workWithHazardousMaterial != null)
      assessment.Work_With_Hazardous_Material__c = wrapper.workWithHazardousMaterial;
    if (wrapper.conflictOfInterest != null)
      assessment.Conflict_of_Interest__c = wrapper.conflictOfInterest;
    if (wrapper.asbestosHandling != null)
      assessment.Remove_Asbestos__c = wrapper.asbestosHandling;
    if (wrapper.investigatorName != null)
      assessment.Investigator_Name__c = wrapper.investigatorName;
    if (wrapper.dateVerified != null)
      assessment.Date_Verified__c = wrapper.dateVerified;
    if (wrapper.phone != null)
      assessment.Phone__c = wrapper.phone;
    if (wrapper.sourceOfPhone != null)
      assessment.Source_of_Phone__c = wrapper.sourceOfPhone;
    if (wrapper.jobSites != null)
      assessment.Vendor_enter_job_sites__c = wrapper.jobSites;
    if (wrapper.generateAnIssue != null) {
      assessment.Generates_an_issue_and_assigns_vendor_co__c = wrapper.generateAnIssue;
      if (wrapper.generateAnIssue == 'Yes') {
        assessment.Comments__c = wrapper.comments;
      } else {
        assessment.Comments__c = null;
      }
    } else if (wrapper.comments != null) {
      assessment.Comments__c = wrapper.comments;
    }
    if (wrapper.describeYourAffiliation != null)
      assessment.list_who__c = wrapper.describeYourAffiliation;
    if (wrapper.correctiveActionFlag != null) 
      assessment.Vendor_Corrective_Action__c = wrapper.correctiveActionFlag;
    if (wrapper.notes != null)
      assessment.Notes__c = wrapper.notes;
    if (wrapper.dateOfInvestigation != null) 
      assessment.Date_of_Investigation__c = wrapper.dateOfInvestigation;
    if (wrapper.thirdPartySecurityAudits != null)
      assessment.Has_your_company_undergone_any_third_par__c = wrapper.thirdPartySecurityAudits;
    
    if (wrapper.dataHandlingthirdPartySecurityAudits != null) 
      assessment.Has_your_company_undergone_any_third_par__c = wrapper.dataHandlingthirdPartySecurityAudits;
    
    if (wrapper.encryptData != null) 
      assessment.Do_you_encrypt_data_at_rest_and_in_trans__c = wrapper.encryptData;
    
    if (wrapper.encryptionStandardsUsed != null) 
      assessment.Describe_encryption_standards_used__c = wrapper.encryptionStandardsUsed;
    
    if (wrapper.enforceMFA != null) 
      assessment.Do_you_enforce_multi_factor_authenticati__c = wrapper.enforceMFA;
    
    if (wrapper.accessControlFramework != null) 
      assessment.What_access_control_framework_do_you_fo__c	 = wrapper.accessControlFramework;
    
    if (wrapper.dataRetentionPolicy != null) 
      assessment.What_is_your_data_retention_policy__c = wrapper.dataRetentionPolicy;
    
    if (wrapper.shareClientData != null) 
      assessment.Do_you_share_client_data_with_third_part__c = wrapper.shareClientData;

    if(wrapper.doesYourCompanyComplyWithTheFollow != null) 
      assessment.Does_your_company_comply_with_the_follow__c = wrapper.doesYourCompanyComplyWithTheFollow;

    if(wrapper.supportSSO != null) 
      assessment.Do_you_support_Single_Sign_On_SSO__c = wrapper.supportSSO;
      
    if(wrapper.accessToSensitive != null)
      assessment.How_is_access_to_sensitive_data_monitore__c = wrapper.accessToSensitive;

    if(wrapper.dataStorageLocation != null)
      assessment.Where_is_your_data_stored__c = wrapper.dataStorageLocation;

    if(wrapper.regularSecurityPatches != null)
      assessment.Do_you_implement_regular_security_patche__c = wrapper.regularSecurityPatches;

    if(wrapper.ddosMitigation != null)
      assessment.How_do_you_mitigate_DDoS_attacks_and_una__c = wrapper.ddosMitigation;

    if(wrapper.incidentResponsePlan != null)
      assessment.Does_your_company_have_an_incident_res__c = wrapper.incidentResponsePlan;

    if(wrapper.notifyClientsOfDataBreach   != null)
      assessment.How_soon_do_you_notify_clients_of_a_dat__c = wrapper.notifyClientsOfDataBreach;

    if(wrapper.lastPenetrationTestReport != null)
      assessment.Can_you_provide_your_last_penetration_t__c = wrapper.lastPenetrationTestReport;
    
    if(wrapper.cyberInsuranceCoverage != null)
      assessment.Do_you_have_cyber_insurance_coverage__c = wrapper.cyberInsuranceCoverage;

    if(wrapper.whatTypeOfDataDoesYourServiceHave != null) 
      assessment.What_types_of_data_does_your_service_ha__c = wrapper.whatTypeOfDataDoesYourServiceHave;

    if(wrapper.haveDataProcessingAgreements != null)
      assessment.Do_you_have_Data_Processing_Agreements__c = wrapper.haveDataProcessingAgreements;

    if(wrapper.thirdPartyVettedForSecurity != null)
      assessment.All_third_parties_vetted_for_security__c = wrapper.thirdPartyVettedForSecurity;

    
    if(wrapper.investigationOpen != null)
      assessment.Investigation_Opened__c = wrapper.investigationOpen;

    if(wrapper.investigationClose != null)
      assessment.Investigation_Closed__c = wrapper.investigationClose;
      
    if (wrapper.summaryOfInvestigation != null)
        assessment.Summary_of_Investigation__c = wrapper.summaryOfInvestigation;

    if (wrapper.status != null)
        assessment.Status__c = wrapper.status;
      
    if(wrapper.dueDiligenceTitle != null)
      assessment.Title__c = wrapper.dueDiligenceTitle;
      
    if (wrapper.businessRegistration != null)
      assessment.Business_Registration_Entity_Verificatio__c = wrapper.businessRegistration;
    
    if (wrapper.permittingAndRegulatory != null)
        assessment.Permitting_and_Regulatory__c = wrapper.permittingAndRegulatory;
    
    if (wrapper.professionalLicences != null)
        assessment.Professional_Liscences__c = wrapper.professionalLicences;
    
    if (wrapper.transportation != null)
        assessment.Transportation_Verification__c = wrapper.transportation;
    
    if (wrapper.ownershipManagement != null)
        assessment.Ownership_and_Management_Structure__c = wrapper.ownershipManagement;
    
    if (wrapper.sanctionsWatchlist != null)
        assessment.Sanction_and_Watchlist_Screening__c = wrapper.sanctionsWatchlist;
    
    if (wrapper.openSourceInquiries != null)
        assessment.Open_Source_Inquiries__c = wrapper.openSourceInquiries;
    
    if (wrapper.creditWorthiness != null)
        assessment.Credit_Worthiness__c = wrapper.creditWorthiness;
    
    if (wrapper.financialStatementReview != null)
        assessment.Financial_Statement_Review__c = wrapper.financialStatementReview;
    
    if (wrapper.uncategorized != null)
        assessment.UnCategorized__c = wrapper.uncategorized;
    
    if (wrapper.vendorCorrectiveAction != null)
        assessment.Due_Vendor_Corrective_Action__c = wrapper.vendorCorrectiveAction;
    
    if (wrapper.dataProtectionAndAccessControl != null)
        assessment.Data_Protection_Access_Control__c = wrapper.dataProtectionAndAccessControl;
        if (wrapper.businessRegistrationDescription != null)
        assessment.Business_Registration_Description__c = wrapper.businessRegistrationDescription;
    
    if (wrapper.creditWorthinessDescription != null)
        assessment.Credit_Worthiness_Description__c = wrapper.creditWorthinessDescription;
    
    if (wrapper.dataProtectionDescription != null)
        assessment.Data_Protection_Description__c = wrapper.dataProtectionDescription;
    
    if (wrapper.financialStatementDescription != null)
        assessment.Financial_Statement_Description__c = wrapper.financialStatementDescription;
    
    if (wrapper.openSourceInquiriesDescription != null)
        assessment.Open_Source_Inquiries_Description__c = wrapper.openSourceInquiriesDescription;
    
    if (wrapper.ownershipAndManagementDescription != null)
        assessment.Ownership_and_Management_Description__c = wrapper.ownershipAndManagementDescription;
    
    if (wrapper.permittingAndRegulatoryDescription != null)
        assessment.Permitting_and_Regulatory_Description__c = wrapper.permittingAndRegulatoryDescription;
    
    if (wrapper.professionalLicensesDescription != null)
        assessment.Professional_Licenses_Description__c = wrapper.professionalLicensesDescription;
    
    if (wrapper.sanctionsAndWatchlistDescription != null)
        assessment.Sanctions_and_Watchlist_Description__c = wrapper.sanctionsAndWatchlistDescription;
    
    if (wrapper.transportationDescription != null)
        assessment.Transportation_Description__c = wrapper.transportationDescription;
    
    if (wrapper.uncategorizedDescription != null)
        assessment.Uncategorized_Description__c = wrapper.uncategorizedDescription;
    
    if (wrapper.vendorCorrectiveDescription != null)
        assessment.Vendor_Corrective_Description__c = wrapper.vendorCorrectiveDescription;

    if (wrapper.contractorId != null)
      assessment.What_Is_Your_Contractor_ID__c = wrapper.contractorId;

    if (wrapper.oiVendorId != null)
      assessment.What_Is_Your_OI_Vendor_ID__c = wrapper.oiVendorId;

    if (wrapper.subscribedToVeriforce != null)
      assessment.Are_You_Subscribed_To_Veriforce__c = wrapper.subscribedToVeriforce;

    if (wrapper.enrolledInOpenInvoice != null)
      assessment.Are_You_Enrolled_In_Open_Invoice__c = wrapper.enrolledInOpenInvoice;
    
    if (wrapper.involvesHighRiskActivities != null)
      assessment.Involves_Powered_Trucks_Hot_Work_Heigh__c = wrapper.involvesHighRiskActivities;
    
    // Health and Safety Training Section
    if (wrapper.oshaInspectionLast3Years != null)
      assessment.OSHA_Inspection_Last3Years__c = wrapper.oshaInspectionLast3Years;
    
    if (wrapper.trainingProgramsType != null)
      assessment.Training_Programs_Type__c = wrapper.trainingProgramsType;
    
    if (wrapper.trainingFrequency != null)
      assessment.Training_Frequency__c = wrapper.trainingFrequency;
    
    if (wrapper.trainingProvider != null)
      assessment.Training_Provider__c = wrapper.trainingProvider;
    
    if (wrapper.trainingDocumentationMethod != null)
      assessment.Training_Documentation_Method__c = wrapper.trainingDocumentationMethod;
    
    if (wrapper.supervisorsHazardKnowledge != null)
      assessment.Supervisors_Hazard_Knowledge__c = wrapper.supervisorsHazardKnowledge;
    
    if (wrapper.hazardKnowledgeMethod != null)
      assessment.Hazard_Knowledge_Method__c = wrapper.hazardKnowledgeMethod;
    
    if (wrapper.operatorHazardProcedures != null)
      assessment.Operator_Hazard_Procedures__c = wrapper.operatorHazardProcedures;
    
    // Job Planning Section
    if (wrapper.jobHazardAnalysisPerformed != null)
      assessment.Job_Hazard_Analysis_Performed__c = wrapper.jobHazardAnalysisPerformed;
    
    if (wrapper.planningToolUsageScope != null)
      assessment.Planning_Tool_Usage_Scope__c = wrapper.planningToolUsageScope;
    
    if (wrapper.crewInvolvedInPlanning != null)
      assessment.Crew_Involved_In_Planning__c = wrapper.crewInvolvedInPlanning;
    
    if (wrapper.planningToolInWorkArea != null)
      assessment.Planning_Tool_In_Work_Area__c = wrapper.planningToolInWorkArea;
    
    if (wrapper.hazardAnalysisMaintained != null)
      assessment.Hazard_Analysis_Maintained__c = wrapper.hazardAnalysisMaintained;
    
    // Meetings Section
    if (wrapper.safetyMeetingFrequency != null)
      assessment.Safety_Meeting_Frequency__c = wrapper.safetyMeetingFrequency;
    
    if (wrapper.emergencyHazardTrainingMethod != null)
      assessment.Emergency_Hazard_Training_Method__c = wrapper.emergencyHazardTrainingMethod;
    
    if (wrapper.safetyMeetingProcess != null)
      assessment.Safety_Meeting_Process__c = wrapper.safetyMeetingProcess;
    
    // if (wrapper.meetingDocumentationMethod != null)
    //   assessment.Meeting_Documentation_Method__c = wrapper.meetingDocumentationMethod;
    
    // if (wrapper.siteSafetyCommunication != null)
    //   assessment.Site_Safety_Communication__c = wrapper.siteSafetyCommunication;
    
    // Inspections Section
    if (wrapper.inspectionFrequency != null)
      assessment.Inspection_Frequency__c = wrapper.inspectionFrequency;
    
    if (wrapper.inspectionDocumentationMethod != null)
      assessment.Inspection_Documentation_Method__c = wrapper.inspectionDocumentationMethod;
    
    if (wrapper.inspectionFindingsClosure != null)
      assessment.Inspection_Findings_Closure__c = wrapper.inspectionFindingsClosure;

    if (wrapper.informationAccuracyAcknowledgement != null)
    assessment.Information_Accuracy_Acknowledgement__c = wrapper.informationAccuracyAcknowledgement;

    
    // Short Service Employees Section
    if (wrapper.shortServiceIdentified != null)
      assessment.Short_Service_Identified__c = wrapper.shortServiceIdentified;
    
    if (wrapper.shortServiceIdentificationMethod != null)
      assessment.Short_Service_Identification_Method__c = wrapper.shortServiceIdentificationMethod;
    
    if (wrapper.shortServiceSupervision != null)
      assessment.Short_Service_Supervision__c = wrapper.shortServiceSupervision;
    
    // Subcontractors Section
    if (wrapper.useSubcontractors != null)
      assessment.Use_Subcontractors__c = wrapper.useSubcontractors;
    
    if (wrapper.subcontractorSelectionProcess != null)
      assessment.Subcontractor_Selection_Process__c = wrapper.subcontractorSelectionProcess;
    
    if (wrapper.subcontractorComplianceVerification != null)
      assessment.Subcontractor_Compliance_Verification__c = wrapper.subcontractorComplianceVerification;

    if (wrapper.printName != null)
      assessment.Print_Name__c = wrapper.printName;

    if (wrapper.jobPlanningToolType != null)
      assessment.Job_Planning_Tool_Type__c = wrapper.jobPlanningToolType;

    if (wrapper.signatureOfOfficerPrincipal != null)
      assessment.Signature_Of_Officer_Principal__c = wrapper.signatureOfOfficerPrincipal;
    
    if (wrapper.telephoneNumber != null)
      assessment.Telephone_Number__c = wrapper.telephoneNumber;
    
    if (wrapper.signatureAddress != null)
      assessment.Signature_Address__c = wrapper.signatureAddress;
    
    if (wrapper.signatureTitle != null)
      assessment.Signature_Title__c = wrapper.signatureTitle;
    if (wrapper.signatureDate != null)
      assessment.Signature_Date__c = wrapper.signatureDate;

    if (wrapper.contractorName != null)
        assessment.Contractor_Name__c = wrapper.contractorName;

    if (wrapper.safetyStatisticsDate != null)
        assessment.Safety_Statistics_Date__c = wrapper.safetyStatisticsDate;
    if (wrapper.emrReportYear1 != null)
        assessment.EMR_Report_Year_1__c = Decimal.valueOf(wrapper.emrReportYear1);
    if (wrapper.emrReportYear2 != null)
        assessment.EMR_Report_Year_2__c = Decimal.valueOf(wrapper.emrReportYear2);
    if (wrapper.emrReportYear3 != null)
        assessment.EMR_Report_Year_3__c = Decimal.valueOf(wrapper.emrReportYear3);

    if (wrapper.numberOfFatalitiesYear1 != null)
        assessment.Number_of_Fatalities_Year_1__c = Decimal.valueOf(wrapper.numberOfFatalitiesYear1);
    if (wrapper.numberOfFatalitiesYear2 != null)
        assessment.Number_of_Fatalities_Year_2__c = Decimal.valueOf(wrapper.numberOfFatalitiesYear2);
    if (wrapper.numberOfFatalitiesYear3 != null)
        assessment.Number_of_Fatalities_Year_3__c = Decimal.valueOf(wrapper.numberOfFatalitiesYear3);

    if (wrapper.lostRestrictedCasesYear1 != null)
        assessment.Lost_Restricted_Cases_Year_1__c = Decimal.valueOf(wrapper.lostRestrictedCasesYear1);
    if (wrapper.lostRestrictedCasesYear2 != null)
        assessment.Lost_Restricted_Cases_Year_2__c = Decimal.valueOf(wrapper.lostRestrictedCasesYear2);
    if (wrapper.lostRestrictedCasesYear3 != null)
        assessment.Lost_Restricted_Cases_Year_3__c = Decimal.valueOf(wrapper.lostRestrictedCasesYear3);

    if (wrapper.lostWorkdayCasesYear1 != null)
        assessment.Lost_Workday_Cases_Year_1__c = Decimal.valueOf(wrapper.lostWorkdayCasesYear1);
    if (wrapper.lostWorkdayCasesYear2 != null)
        assessment.Lost_Workday_Cases_Year_2__c = Decimal.valueOf(wrapper.lostWorkdayCasesYear2);
    if (wrapper.lostWorkdayCasesYear3 != null)
        assessment.Lost_Workday_Cases_Year_3__c = Decimal.valueOf(wrapper.lostWorkdayCasesYear3);

    if (wrapper.numberOfLostWorkdayYear1 != null)
        assessment.Number_Of_Lost_Workday_Year_1__c = Decimal.valueOf(wrapper.numberOfLostWorkdayYear1);
    if (wrapper.numberOfLostWorkdayYear2 != null)
        assessment.Number_Of_Lost_Workday_Year_2__c = Decimal.valueOf(wrapper.numberOfLostWorkdayYear2);
    if (wrapper.numberOfLostWorkdayYear3 != null)
        assessment.Number_Of_Lost_Workday_Year_3__c = Decimal.valueOf(wrapper.numberOfLostWorkdayYear3);

    if (wrapper.restrictedWorkdaysForYear1 != null)
        assessment.Restricted_Workdays_For_Year_1__c = Decimal.valueOf(wrapper.restrictedWorkdaysForYear1);
    if (wrapper.restrictedWorkdaysForYear2 != null)
        assessment.Restricted_Workdays_For_Year_2__c = Decimal.valueOf(wrapper.restrictedWorkdaysForYear2);
    if (wrapper.restrictedWorkdaysForYear3 != null)
        assessment.Restricted_Workdays_For_Year_3__c = Decimal.valueOf(wrapper.restrictedWorkdaysForYear3);

    if (wrapper.hoursWorkedForYear1 != null)
        assessment.Hours_Worked_For_Year_1__c = Decimal.valueOf(wrapper.hoursWorkedForYear1);
    if (wrapper.hoursWorkedForYear2 != null)
        assessment.Hours_Worked_For_Year_2__c = Decimal.valueOf(wrapper.hoursWorkedForYear2);
    if (wrapper.hoursWorkedForYear3 != null)
        assessment.Hours_Worked_For_Year_3__c = Decimal.valueOf(wrapper.hoursWorkedForYear3);

    if (wrapper.recordableInjuriesForYear1 != null)
        assessment.Recordable_Injuries_For_Year_1__c = Decimal.valueOf(wrapper.recordableInjuriesForYear1);
    if (wrapper.recordableInjuriesForYear2 != null)
        assessment.Recordable_Injuries_For_Year_2__c = Decimal.valueOf(wrapper.recordableInjuriesForYear2);
    if (wrapper.recordableInjuriesForYear3 != null)
        assessment.Recordable_Injuries_For_Year_3__c = Decimal.valueOf(wrapper.recordableInjuriesForYear3);
    
    // Get Account via selector
    Account acc = null;
    if (wrapper.accountId != null) {
      List<Account> accList = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ wrapper.accountId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      if (!accList.isEmpty()) {
        acc = accList[0];
      }
    }

// Define restricted RecordType DeveloperNames
Set<String> parentOnlyDevNames = new Set<String>{
    'Cyber_Security',
    'Risk',
    'Health_Safety'
};

// Get actual DeveloperName from RecordTypeId
String recordTypeDevName;

if (assessment.RecordTypeId != null) {
    List<RecordType> rtList = RecordTypeSelector.newInstance()
        .selectByIds(
            new Set<Id>{ assessment.RecordTypeId },
            VenlinkDatabase.getWithoutSharingInstance()
        );
    if (!rtList.isEmpty()) {
        recordTypeDevName = rtList[0].DeveloperName;
    }
}

if (wrapper.assessmentId == null && acc != null) {

    if (parentOnlyDevNames.contains(recordTypeDevName)
        && acc.ParentId != null) {

        assessment.Account__c = acc.ParentId;

    } else {

        assessment.Account__c = acc.Id;
    }
}



    upsert assessment;
    
    // Query the assessment to get the Account__c field populated after upsert
    if (assessment.Id != null) {
        List<Assessments__c> queriedAssessments = AssessmentSelector.newInstance()
            .selectByIds(new Set<Id>{ assessment.Id }, VenlinkDatabase.getWithoutSharingInstance());
        if (!queriedAssessments.isEmpty()) {
            assessment = queriedAssessments[0];
        }
    }
    
    if (wrapper.contractorId != null && String.isNotBlank(accountId)) {
        // Strip non-numeric characters from contractor ID before converting to Decimal
        String contractorId = wrapper.contractorId?.replaceAll('[^0-9]', '');
        Account vendorAccount = new Account(
            Id = accountId,
            Veriforce_Company_ID__c = String.isNotBlank(contractorId) ? contractorId : null
        );
        update vendorAccount;
    }
    
    // Send email notification to accounting users if job sites question is answered "Yes"
    if (wrapper.jobSites != null && wrapper.jobSites.equalsIgnoreCase('Yes')) {
        try {
            Cust_EmailService.jobSitesAssessmentNotification(assessment.Id, assessment.Account__c);
        } catch (Exception e) {
            System.debug('Error sending job sites assessment notification: ' + e.getMessage());
            // Log the error but don't fail the entire operation
        }
    } 
    // we need to enable this code once veriforce integration is done

    if (
      wrapper.healthAndSafetyDocs != null &&
      !wrapper.healthAndSafetyDocs.isEmpty()
    ) {
      List<String> documentIdsList = wrapper.healthAndSafetyDocs;
      Set<Id> documentIdSet = new Set<Id>();

      for (String docId : documentIdsList) {
        if (String.isNotBlank(docId)) {
          documentIdSet.add((Id) docId);
        }
      }
    }

  if (wrapper.healthAndSafetyDocs != null && !wrapper.healthAndSafetyDocs.isEmpty()) {
      linkDocumentsToAssessment(wrapper.healthAndSafetyDocs, assessment.Id);
  }
  if (wrapper.cyberPenetrationReport != null && !wrapper.cyberPenetrationReport.isEmpty()) {
      linkDocumentsToAssessment(wrapper.cyberPenetrationReport, assessment.Id);
  }
  if (wrapper.cyberInsuranceDocs != null && !wrapper.cyberInsuranceDocs.isEmpty()) {
      linkDocumentsToAssessment(wrapper.cyberInsuranceDocs, assessment.Id);
  }
  if (wrapper.cyberAgreementDocs != null && !wrapper.cyberAgreementDocs.isEmpty()) {
      linkDocumentsToAssessment(wrapper.cyberAgreementDocs, assessment.Id);
  }
    
  set<Id> assessmentIds = new Set<Id>{ assessment.Id };
  
List<Assessments__c> assessments = AssessmentSelector.newInstance()
    .selectByIds(assessmentIds, VenlinkDatabase.getWithoutSharingInstance());

Assessments__c assessmentNew = (assessments.isEmpty()) ? null : assessments[0];

return assessmentNew;
  }

  private void linkDocumentsToAssessment(List<String> docIds, Id assessmentId) {
    Set<Id> documentIdSet = new Set<Id>();
    for (String docId : docIds) {
        if (String.isNotBlank(docId)) {
            documentIdSet.add((Id) docId);
        }
    }

    if (!documentIdSet.isEmpty()) {
        List<ContentVersion> contentVersions = ContentVersionSelector.newInstance()
            .selectById(documentIdSet, VenlinkDatabase.getWithoutSharingInstance());

        List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
        for (ContentVersion cv : contentVersions) {
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = cv.ContentDocumentId;
            link.LinkedEntityId = assessmentId;
            link.ShareType = 'V';
            link.Visibility = 'AllUsers';
            linksToInsert.add(link);
        }
        insert linksToInsert;
    }
  }

  public void deleteAssessmentRecord(String recordId, String accountId) {
    try {
      if (String.isBlank(recordId) || String.isBlank(accountId)) {
        throw new IllegalArgumentException('Both recordId and accountId are required');
      }
      
      // First, get the assessment record to validate ownership
      List<Assessments__c> assessments = AssessmentSelector.newInstance()
        .selectByIds(new Set<Id>{recordId}, VenlinkDatabase.getWithoutSharingInstance());
      
      if (assessments.isEmpty()) {
        throw new IllegalArgumentException('Assessment record not found: ' + recordId);
      }
      
      Assessments__c assessment = assessments[0];
      
      // Validate that the assessment belongs to the requesting account
      if (String.valueOf(assessment.Account__c) != accountId) {
        // Check if this is a child account trying to delete a parent's assessment
        List<Account> childAccounts = AccountSelector.newInstance()
          .selectByIds(new Set<Id>{accountId}, VenlinkDatabase.getWithoutSharingInstance());
          
        if (!childAccounts.isEmpty() && String.isNotBlank(childAccounts[0].ParentId)) {
          String parentAccountId = childAccounts[0].ParentId;
          
          // If the assessment belongs to the parent account, prevent deletion
          if (String.valueOf(assessment.Account__c) == parentAccountId) {
            throw new IllegalArgumentException(
              'Cannot delete assessments that belong to the parent account. ' +
              'Parent assessments are inherited and should be managed at the parent level.'
            );
          }
        }
        
        // If it doesn't belong to either the child or parent, it's unauthorized
        throw new IllegalArgumentException(
          'Unauthorized: Assessment does not belong to the specified account.'
        );
      }
      
      // If validation passes, proceed with deletion
      delete assessment;
      
      System.debug('Successfully deleted assessment ' + recordId + ' for account ' + accountId);
      
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Error deleting assessment record: ' + e.getMessage());
      throw e;
    }
  }
  public List<AssessmentWrapper> getAssessmentsRecords(String vendorId) {
    List<AssessmentWrapper> AssessmentWrapper = new List<AssessmentWrapper>();
    // Use the new method that includes parent assessments
    List<Assessments__c> assessmentsList = getAssessmentsIncludingParent(vendorId);
      list<Id> assessmentIdList = new List<Id>();
      for(Assessments__c assessment : assessmentsList){
        assessmentIdList.add(assessment.Id);
      }

      List<AggregateResult> aggregateResults = [
        SELECT Assessment__c assessmentId, COUNT(Id) total
        FROM Issue__c
        WHERE Assessment__c IN :assessmentIdList AND Issue_Status__c NOT IN ('Closed','Overridden')
        GROUP BY Assessment__c
    ];

    Map<Id, Integer> issueCountMap = new Map<Id, Integer>();
    for (AggregateResult ar : aggregateResults) {
        issueCountMap.put((Id) ar.get('assessmentId'), (Integer) ar.get('total'));
    }

    for (Assessments__c assessments : assessmentsList) {
      Integer issueCount = issueCountMap.get(assessments.Id) != null ? issueCountMap.get(assessments.Id) : 0;
      AssessmentWrapper.add(new AssessmentWrapper(assessments, issueCount));
    }
    return AssessmentWrapper;
  }

  public List<IssueWrapper> getIssueByAssessmentId(String assessmentId) {
    List<IssueWrapper> issueWrapper = new List<IssueWrapper>();
    List<Issue__c> issuesList = IssueSelector.newInstance()
      .selectIssueByAssessmentId(
        new Set<Id>{ assessmentId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Issue__c issue : issuesList) {
      issueWrapper.add(new IssueWrapper(issue));
    }
    return issueWrapper;
  }

  public static final String GET_ENROLLMENT_STATUS_URL = '/services/vendorFile/getVendorFiles?vendorId={0}';

  public List<VendorDetailWrapper.Folder> getVendorDocumentsByVendorId(
    Id vendorId
  ) {
    System.debug('### Vendor ID: ' + vendorId);

    // Verify the vendor exists by querying the Account object
    Account accountRecord = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];

    // Construct the API URL
    String url = String.format(
      GET_ENROLLMENT_STATUS_URL,
      new List<String>{
        EncodingUtil.urlEncode(
          'vendor_documents/' +
            accountRecord.Client_Account__r.S3_Bucket_Folder_Name__c +
            '/' +
            accountRecord.Vendor_ID__c,
          'UTF-8'
        )
      }
    );
    System.debug('### API URL: ' + url);

    // Call the external API
    String response = AWSAPIService.getAPICall(url);
    System.debug('### API Response: ' + response);

    // Parse the response
    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
      response
    );
    List<Object> data = (List<Object>) responseMap.get('data');
    System.debug('### Data: ' + data);
    List<VendorDetailWrapper.Folder> folders = new List<VendorDetailWrapper.Folder>();
    for (Object folderDataObj : data) {
      Map<String, Object> folderData = (Map<String, Object>) folderDataObj;
      VendorDetailWrapper.Folder folder = new VendorDetailWrapper.Folder();
      folder.folderName = (String) folderData.get('folderName');
      folder.files = new List<VendorDetailWrapper.File>();
      List<Object> files = (List<Object>) folderData.get('files');
      for (Object fileDataObj : files) {
        Map<String, Object> fileData = (Map<String, Object>) fileDataObj;
        VendorDetailWrapper.File file = new VendorDetailWrapper.File();
        file.fileName = (String) fileData.get('fileName');
        String key = (String) fileData.get('key');
        Integer fileSize = (Integer) fileData.get('fileSize'); // Assuming the file size is provided in bytes
        String fileType = (String) fileData.get('fileType'); // Assuming the file type is provided
        // Convert file size to KB
        Double fileSizeInKB = fileSize != null ? fileSize / 1024.0 : null;

        // Extract the first part of the key
        String[] keyParts = key.split('/');
        String extractedKey = keyParts[0];
        file.key = extractedKey;
        file.fileSizeInKB = fileSizeInKB;
        file.fileType = fileType;
        // Use KeyWrapper to handle key extraction and comparison
         file.lastModified = (String) fileData.get('lastModified');
         file.veriforceDocumentUploadDate = (String) fileData.get('originalUploadDateFormatted');
        // Format lastModified to "M/d/yyyy, h:mm a"
       if (file.lastModified != null) {
        try {
          DateTime dt = DateTime.valueOfGmt(file.lastModified.replace('T', ' ').replace('Z', ''));
          file.lastModifiedFormatted = dt.format('yyyy-MM-dd hh:mm a');
          } catch (Exception e) {
            file.lastModifiedFormatted = file.lastModified;
          }
        }

        VendorDetailWrapper.KeyWrapper keyWrapper = new VendorDetailWrapper.KeyWrapper(
          key
        );
        file.keyWrapper = keyWrapper;
        folder.files.add(file);
      }
      folders.add(folder);
    }
     try {
      if(accountRecord.Vendor_Request__r.Answer_1__c == 'Yes'){
      checkOnboardingDocumentsAndUpdateTimeline(
        folders,
        vendorId);
     }
    //   if (accountRecord.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c == 'Yes') {
    //      checkOnboardingDocumentsAndUpdateTimeline(
    //     folders,vendorId);
    //   }
    //   else {
    //       checkOnboardingTaxDocumentsAndUpdateTimeline(
    //     folders,
    //     vendorId);
    //   }

    } catch (Exception e) {
      //System.debug('### Error in checkOnboardingDocumentsAndUpdateTimeline: ' + e.getMessage());
      // Don't re-throw the exception to prevent breaking the main document retrieval flow
    }
    return folders;
  }

  
  public static String getRequiredOnboardingDocuments(Id vendorId) {
    try {
      List<Account> vendorAccounts = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (!vendorAccounts.isEmpty() && vendorAccounts[0].Client_Account__r?.Required_Onboarding_Documents__c != null) {
        return vendorAccounts[0].Client_Account__r.Required_Onboarding_Documents__c;
      }
      return '';
    } catch (Exception e) {
      System.debug('Exception in getRequiredOnboardingDocuments method: ' + e.getMessage());
      new CustomAuraHandledException().throwException(e);
      return '';
    }
  }


  // Product-related methods implementation
  public List<VenlinkProductWrapper> getProductNames() {
    try {
      // Get current user information
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (users.isEmpty()) {
        return new List<VenlinkProductWrapper>();
      }
      
      User currentUser = users[0];
      
      // Create a set of customer IDs to query by
      Set<Id> customerIds = new Set<Id>();
      // if (currentUser.ContactId != null) {
      //   customerIds.add(currentUser.ContactId);
      // }
      if (currentUser.AccountId != null) {
        customerIds.add(currentUser.AccountId);
      }
      
      // Use selector to get products related to the current user - show all products (active and inactive)
      List<Venlink_Product__c> products = VenlinkProductSelector.newInstance()
        .selectByCustomerIds(customerIds, VenlinkDatabase.getWithoutSharingInstance());
      
      List<VenlinkProductWrapper> wrapperList = new List<VenlinkProductWrapper>();
      for (Venlink_Product__c product : products) {
        wrapperList.add(new VenlinkProductWrapper(product));
      }
      return wrapperList;
    } catch (Exception e) {
      System.debug('Error in getProductNames: ' + e.getMessage());
      throw new CustomException('Failed to get product names: ' + e.getMessage());
    }
  }

  public String saveProduct(VenlinkProductWrapper productWrapper) {
    try {
      System.debug('saveProduct called with: ' + JSON.serialize(productWrapper));
       List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );

        Id AccountId = users[0].AccountId;
        System.debug('Current User AccountId: ' + AccountId);


      Venlink_Product__c product = new Venlink_Product__c();
      product.Name = productWrapper.name;
      
      // Handle text fields
      if (String.isNotBlank(productWrapper.description)) {
        product.Description__c = productWrapper.description;
      }
      if (String.isNotBlank(productWrapper.family)) {
        product.Family__c = productWrapper.family;
      }
      if (String.isNotBlank(productWrapper.riskTier)) {
        product.Risk_Tier__c = productWrapper.riskTier;
      }
      
      // Handle category lookup field
      if (productWrapper.categoryId != null) {
        System.debug('Setting Category__c to: ' + productWrapper.categoryId);
        product.Category__c = productWrapper.categoryId;
      }
      
      // Handle customer lookup field
      // if (productWrapper.customerId != null){
      //   System.debug('Setting Customer__c to: ' + productWrapper.customerId);
      //   product.Customer__c = productWrapper.customerId;
      // }
      product.Customer__c = AccountId;
      
      // Handle boolean field
      product.Is_Active__c = productWrapper.isActive != null ? productWrapper.isActive : true;
      
      System.debug('About to insert product: ' + JSON.serialize(product));
      insert product;
      
      return product.Id;
    } catch (Exception e) {
      System.debug('Error in saveProduct: ' + e.getMessage());
      System.debug('Stack trace: ' + e.getStackTraceString());
      throw new CustomException('Failed to save product: ' + e.getMessage());
    }
  }

  public String updateProductRecord(VenlinkProductWrapper productWrapper) {
    try {
      System.debug('updateProductRecord called with productId: ' + productWrapper.productId);
      System.debug('VenlinkProductWrapper data: ' + JSON.serialize(productWrapper));
      
      if (productWrapper.productId == null) {
        throw new CustomException('Product ID is required for update operation');
      }
      
      List<Venlink_Product__c> products = VenlinkProductSelector.newInstance()
        .selectByIds(new Set<Id>{ productWrapper.productId }, VenlinkDatabase.getWithoutSharingInstance());
      
      if (products.isEmpty()) {
        throw new CustomException('Product not found with ID: ' + productWrapper.productId);
      }
      
      Venlink_Product__c product = products[0];
      System.debug('Found product to update: ' + product.Id);
      
      product.Name = productWrapper.name;
      
      // Handle text fields
      if (String.isNotBlank(productWrapper.description)) {
        product.Description__c = productWrapper.description;
      }
      if (String.isNotBlank(productWrapper.family)) {
        product.Family__c = productWrapper.family;
      }
      if (String.isNotBlank(productWrapper.riskTier)) {
        product.Risk_Tier__c = productWrapper.riskTier;
      }
      
      // Handle category lookup field
      if (productWrapper.categoryId != null){
        product.Category__c = productWrapper.categoryId;
      } else {
        product.Category__c = null;
      }
      
      // Handle customer lookup field
      if (String.isNotBlank(productWrapper.customerId)) {
        product.Customer__c = productWrapper.customerId;
      } else {
        product.Customer__c = null;
      }
      
      // Handle boolean field
      if (productWrapper.isActive != null) {
        product.Is_Active__c = productWrapper.isActive;
      }
      
      update product;
      
      return product.Id;
    } catch (Exception e) {
      System.debug('Error in updateProductRecord: ' + e.getMessage());
      System.debug('Stack trace: ' + e.getStackTraceString());
      throw new CustomException('Failed to update product: ' + e.getMessage());
    }
  }

  public Map<String, Object> saveCategory(CategoryWrapper categoryWrapper) {
    try {
      System.debug('saveCategory called with categoryWrapper: ' + JSON.serialize(categoryWrapper));

      // Create new Category__c record using the wrapper
      Category__c newCategory = new Category__c();
      newCategory.Name = categoryWrapper.name;
      newCategory.Category_Code__c = categoryWrapper.categoryCode;

      // Insert the new category
      insert newCategory;

      System.debug('Category created with Id: ' + newCategory.Id);

      // Return the created category details using CategoryWrapper
      // CategoryWrapper resultWrapper = new CategoryWrapper(newCategory);
      // Map<String, Object> result = new Map<String, Object>();
      // result.put('id', resultWrapper.categoryId);
      // result.put('name', resultWrapper.name);
      // result.put('categoryCode', resultWrapper.categoryCode);

      // Return the created category details
      Map<String, Object> result = new Map<String, Object>();
      result.put('id', newCategory.Id);
      result.put('name', newCategory.Name);
      result.put('categoryCode', newCategory.Category_Code__c);

      return result;
    } catch (Exception e) {
      System.debug('Error in saveCategory: ' + e.getMessage());
      System.debug('Stack trace: ' + e.getStackTraceString());
      throw new CustomException('Failed to save category: ' + e.getMessage());
    }
  }

  public static final String GET_URL_TO_UPLOAD_FILE = '/services/vendorFile/urlToUploadFile?fileName={0}';

  public String getURLToUploadFile(String fileName) {
    // Construct the API URL
    String url = String.format(
      GET_URL_TO_UPLOAD_FILE,
      new List<String>{ EncodingUtil.urlEncode(fileName, 'UTF-8') }
    );

    // Call the external API to upload the file to S3
    return AWSAPIService.postAPICall(url, '{}');
  }

  public static final String YOUR_LAMBDA_API_GATEWAY_URL = '/services/vendorFile/downloadVendorFiles?key={0}';

  public Map<String, String> downloadFileFromS3(String key) {
    // Construct the API URL
    String url = String.format(
      YOUR_LAMBDA_API_GATEWAY_URL,
      new List<String>{ EncodingUtil.urlEncode(key, 'UTF-8') }
    );
    System.debug('API URL: ' + url);

    // Call the external API to download the file from S3
    String response = AWSAPIService.getAPICall(url);
    System.debug('### API Response: ' + response);

    // Parse the response to extract the pre-signed URL
    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
      response
    );
    String presignedUrl = (String) responseMap.get('url');
    System.debug('Pre-signed URL: ' + presignedUrl);

    // Return the pre-signed URL
    return new Map<String, String>{ 'url' => presignedUrl };
  }

  public static final String DELETE_FILES_URL = '/services/vendorFile/deleteVendorFiles?key={0}';

  public void deleteFileFromS3(String key) {
    // Construct the API URL
    String url = String.format(
      DELETE_FILES_URL,
      new List<String>{ EncodingUtil.urlEncode(key, 'UTF-8') }
    );
    System.debug('API URL: ' + url);

    // Call the external API to delete the file from S3
    String response = AWSAPIService.deleteAPICall(url);
    System.debug('### API Response: ' + response);
  }

  public void deleteLogoFromS3(String key) {
    // Delegate to deleteFileFromS3 - logo deletion uses the same mechanism
    deleteFileFromS3(key);
  }

  //This method generates a JSON request body for change template API call
  // This method generates a JSON request body for change template API call
  public static String generateJsonRequestBody(String accountId) {
    system.debug('Account ID------123--: ' + accountId);
    try {
        List<Insurance_Requirement__c> insuranceRequirements = InsuranceRequirementSelector.newInstance()
            .selectByVendorId(
                new Set<Id>{ accountId },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (insuranceRequirements.isEmpty()) {
          throw new CustomException('No Insurance Requirement records found for the given Account ID.');
        }
        system.debug('Insurance Requirement--------: ' + insuranceRequirements);
        Map<String, Object> requestBody = new Map<String, Object>(); 
        Certificial_Enrollment_Template_Config__c certiTemplate = Cust_VendorEnrollHelper.getTemplateNameForVendorEnroll(accountId);
        String templateName = certiTemplate.Template_Name__c;
        String requestId = insuranceRequirements[0].Certificate_of_Insurance__r.Policy_Request_Id__c;
        // shareId and projectId are not required remove later.
        // String shareId = insuranceRequirements[0].SharedId__c;
        Integer projectId = (Integer) insuranceRequirements[0].Project_Id__c;
        system.debug('Template Name---: ' + templateName);
        
        requestBody.put('requestId', requestId);
        requestBody.put('templateName', templateName);
        // requestBody.put('shareId', shareId);
        requestBody.put('projectId', projectId);

        String jsonRequestBody = JSON.serialize(requestBody);
        System.debug('Generated JSON Request Body----: ' + jsonRequestBody);

        return jsonRequestBody;
    } catch (Exception e) {
        System.debug('Error generating JSON request body: ' + e.getMessage());
        throw new CustomException('Failed to change template.');
    }
  }

  public static final String GET_URL_TO_PRIVIEW_DOCUMENT = '/services/vendorFile/urlToPreviewFile?objectKey={0}';

    public String getDocumentURLToPriview(String objectKey) {
      // Encode special characters to make the objectKey URL-safe
      String encodedKey = EncodingUtil.urlEncode(objectKey, 'UTF-8');
      
      // Insert the encoded key into the endpoint URL
      String url = String.format(
          GET_URL_TO_PRIVIEW_DOCUMENT,
          new List<Object>{ encodedKey }
      );

      // Make the POST call to the Lambda endpoint (objectKey is in query param)
      String response = AWSAPIService.postAPICall(url, '{}');

      // ✅ Parse JSON and return only the presigned URL
      if (String.isNotBlank(response)) {
          Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(response);
          if (parsed.containsKey('presignedUrl')) {
              return (String) parsed.get('presignedUrl');
          }
      }

      // Fallback in case URL is not returned
      return null; 
  }

  public static List<VendorDetailWrapper.FilePreviewWrapper> getDocumentURLToPreviewFiles(List<String> FileNames) {
    try {
    List<VendorDetailWrapper.FilePreviewWrapper> filePresignedUrlObjects = new List<VendorDetailWrapper.FilePreviewWrapper>();
  
        if (FileNames == null || FileNames.isEmpty()) {
            System.debug('No file names provided.');
            return filePresignedUrlObjects;
        }
        
            for (String fileName : FileNames) {
                String encodedFileName = EncodingUtil.urlEncode(fileName, 'UTF-8');
                String url = String.format(GET_URL_TO_PRIVIEW_DOCUMENT, new List<Object>{ encodedFileName });
                String response = AWSAPIService.postAPICall(url, '{}');
                Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(response);
                if (parsedResponse != null && parsedResponse.containsKey('presignedUrl')) {
                    String presignedUrl = (String) parsedResponse.get('presignedUrl');
                    if (presignedUrl != null) {
                        filePresignedUrlObjects.add(
                            new VendorDetailWrapper.FilePreviewWrapper(fileName, presignedUrl)
                        );
                    }
                }
            }
    
        return filePresignedUrlObjects;
      }catch (Exception e) {
            System.debug('Error in getDocumentURLToPreviewFiles: ' + e.getMessage());
            throw new CustomException('Failed to retrieve document URLs for preview.');
      }
    }

  public static final String URL_TO_RECREATE_FOLDER = '/services/vendorFile/createFolder?folderName={0}';

  public String recreateFolderStructure(String folderName) {

    // Construct the API URL
    String url = String.format(
      URL_TO_RECREATE_FOLDER,
      new List<String>{ EncodingUtil.urlEncode(folderName, 'UTF-8') }
    );

    // Call the external API to recreate the folder structure
    return AWSAPIService.postAPICall(url, '{}');
  }

  @future(callout=true)
  public static void changeTemplateAsync(String accountId, String jsonRequestBody) {
      try {
          CertficialAPIIntegrationService.changeTemplate(jsonRequestBody);
      } catch (Exception e) {
          System.debug('Error while calling changeTemplate API: ' + e.getMessage());
      }
  }

  public static final String replaceUploadedIssueFiles = '/services/vendorFile/replaceFiles?sourceKey={0}&destinationKey={1}';
  public void moveFile(List<String> sourceKey, String destinationKey) {
      try {
          // Encode each sourceKey individually and join them if needed
          String encodedSourceKey = EncodingUtil.urlEncode(String.join(sourceKey, ','), 'UTF-8');
          String encodedDestinationKey = EncodingUtil.urlEncode(destinationKey, 'UTF-8');

          // Construct the API URL
          String url = String.format(replaceUploadedIssueFiles, new List<String>{ encodedSourceKey, encodedDestinationKey });
          System.debug('### API URL: ' + url);

          // Prepare the request body
          Map<String, Object> requestBody = new Map<String, Object>{
              'sourceKey' => sourceKey,
              'destinationKey' => destinationKey
          };

          String requestBodyJson = JSON.serialize(requestBody);
          System.debug('### Request Body: ' + requestBodyJson);

          // Call the external API
          String response = AWSAPIService.postAPICall(url, requestBodyJson);
          System.debug('### API Response: ' + response);

          // Validate response before parsing
          if (String.isNotBlank(response)) {
              Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
              Boolean success = responseMap.containsKey('success') ? (Boolean) responseMap.get('success') : false;
              System.debug('### API Call Success: ' + success);
          } else {
              System.debug('### API returned an empty or null response');
          }
      } catch (Exception e) {
          System.debug('### Error in moveFile: ' + e.getMessage());
      }
  }
 
  public static List<String> getCurrentUserAssessmentRequirements() {
    List<String> assessmentValues = new List<String>();
    Id currentUserId = UserInfo.getUserId();
    System.debug('currentUserId:-------------- ' + currentUserId);
    List<User> users = UserSelector.newInstance().selectById(new Set<Id>{ currentUserId },VenlinkDatabase.getWithoutSharingInstance());
    System.debug('users:-------------- ' + users);
    // Check if user exists and has an associated account
    if (users.isEmpty() || users[0].AccountId == null) {
        return null;
    }
   
    // Fetch the account record using AccountSelector
    List<Account> accounts = AccountSelector.newInstance().selectByIds(
        new Set<Id>{ users[0].AccountId }, VenlinkDatabase.getWithoutSharingInstance()
    );
    System.debug('accounts:-------------- ' + accounts);
    if (!accounts.isEmpty() && String.isNotBlank(accounts[0].Assessment_Requirements__c)) {
        // Multi-picklist values are returned as semicolon-separated string; split into List
        assessmentValues = accounts[0].Assessment_Requirements__c.split(';');
    }
    System.debug('assessmentValues:-------------- ' + assessmentValues);
    return assessmentValues;
  }
  public static final String EXPORT_DATA_URL = '/services/export/exportall?clientId={0}&type={1}&userId={2}';


  public Map<String, Object> exportDataWithLambda(String clientId, String exportType, String userId) {
    try {
      // userId = null;
      // userId = '005VD00000RmtsJYAR';

      if (String.isBlank(clientId)) {
        throw new CustomException('Client ID is required for export');
      }
      
      if (String.isBlank(exportType)) {
        throw new CustomException('Export type is required. Please select CSV, JSON, or XLSX');
      }

      String normalizedExportType = exportType.toLowerCase().trim();
      if (normalizedExportType != 'csv' && normalizedExportType != 'json' && normalizedExportType != 'xlsx') {
        throw new CustomException('Invalid export type. Only CSV, JSON, and XLSX are supported');
      }
      
      String url = String.format(
        EXPORT_DATA_URL,
        new List<String>{
          EncodingUtil.urlEncode(clientId, 'UTF-8'),
          EncodingUtil.urlEncode(normalizedExportType, 'UTF-8'),
          EncodingUtil.urlEncode(userId, 'UTF-8')
        }
      );
      
      String response = AWSAPIService.getAPICall(url);
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
      responseMap.put('requestedExportType', normalizedExportType);

      if (responseMap.containsKey('downloadUrl')) {
        sendExportCompleteEmail((String) responseMap.get('downloadUrl'));
        return responseMap;
      } else if (responseMap.containsKey('filePath') || responseMap.containsKey('key')) {
        String filePath = (String) responseMap.get('filePath');
        if (String.isBlank(filePath)) {
          filePath = (String) responseMap.get('key');
        }
        
        if (String.isNotBlank(filePath)) {
          Map<String, String> downloadResult = downloadFileFromS3(filePath);
          if (downloadResult != null && downloadResult.containsKey('url')) {
            responseMap.put('downloadUrl', downloadResult.get('url'));
            sendExportCompleteEmail(downloadResult.get('url'));
          }
        }
      }
      return responseMap;
      
    } catch (Exception e) {
      throw new CustomException('Failed to export data: ' + e.getMessage());
    }
  }

  private void sendExportCompleteEmail(String downloadUrl) {
    try {
      if (String.isNotBlank(downloadUrl)) {
        Cust_EmailService.exportDataEmailSendToUser(downloadUrl);
      }
    } catch (Exception e) {
      System.debug('### Error sending export email: ' + e.getMessage());
    }
  }

  /**
   * Checks if all required onboarding documents are uploaded and triggers timeline tracker
   * @param vendorId The vendor account ID to check documents for
   * @return Boolean indicating if all required documents are present
   */
  /**
   * Checks if all required onboarding documents are uploaded and triggers timeline tracker
   * @param vendorId The vendor account ID to check documents for
   * @return Boolean indicating if all required documents are present
   */
  public Boolean checkOnboardingDocumentsAndUpdateTimeline(List<VendorDetailWrapper.Folder> folders, Id vendorId) {
    try {
      // System.debug('### Entering checkOnboardingDocumentsAndUpdateTimeline method');
      // System.debug('### Vendor ID: ' + vendorId);
      // System.debug('### Folders: ' + folders);

      // Validate input parameters
      if (vendorId == null) {
       // System.debug('### Vendor ID is null');
        return false;
      }

      // Check if folders is null or empty
      if (folders == null || folders.isEmpty()) {
       // System.debug('### Folders are null or empty');
        return false;
      }

      // Get vendor requests first to check if Answer_1__c is 'Yes'
      List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
        .selectByAccount(new Set<Id>{ vendorId }, VenlinkDatabase.getWithoutSharingInstance());
      
    //  System.debug('### Vendor Requests: ' + vendorRequests);

      // Only proceed if vendor request Answer_1__c is 'Yes'
      if (vendorRequests.isEmpty() || vendorRequests[0].Answer_1__c != 'Yes') {
        System.debug('### Vendor request Answer_1__c is not Yes, skipping timeline processing');
        return false;
      }

      // 1. Query the vendor's client account and get Required_Onboarding_Documents__c
      List<Account> vendorAccounts = AccountSelector.newInstance()
        .selectByIds(new Set<Id>{ vendorId }, VenlinkDatabase.getWithoutSharingInstance());
      
      //System.debug('### Vendor Accounts: ' + vendorAccounts);

      if (vendorAccounts.isEmpty() || vendorAccounts[0].Client_Account__r == null) {
       // System.debug('### No client account found for vendor: ' + vendorId);
        return false;
      }
      
      String requiredDocs = vendorAccounts[0].Client_Account__r.Required_Onboarding_Documents__c;
      //System.debug('### Required Documents: ' + requiredDocs);

      Set<String> requiredDocTypes = new Set<String>();
      if (String.isNotBlank(requiredDocs)) {
        for (String doc : requiredDocs.split(';')) {
          requiredDocTypes.add(doc.trim());
        }
      }
     // System.debug('### Required Document Types: ' + requiredDocTypes);
   

      // 2. Map document type to folder name and tracker code
      Map<String, String> docTypeToFolder = new Map<String, String>{
        'Tax' => 'Tax',
        'Pricing' => 'Pricing',
        'Insurance (COI)' => 'Insurance',
        'Sample Invoice' => 'Other',
        'Bank Information' => 'Bank Information',
        'Contract' => 'Agreements'
      };
      Map<String, String> docTypeToCode = new Map<String, String>{
        'Tax' => TimelineTrackerConstants.UPLOAD_TAX_DOCUMENT,
        'Pricing' => TimelineTrackerConstants.UPLOAD_PRICING_DOCUMENT,
        'Insurance (COI)' => TimelineTrackerConstants.UPLOAD_CERTIFICATE_OF_INSURANCE,
        'Sample Invoice' => TimelineTrackerConstants.UPLOAD_SAMPLE_INVOICE,
        'Bank Information' => TimelineTrackerConstants.UPLOAD_BANK_INFORMATION,
        'Contract' => TimelineTrackerConstants.UPLOAD_CONTRACT_DOCUMENT
      };

      // System.debug('### Document Type to Folder Map: ' + docTypeToFolder);
      // System.debug('### Document Type to Code Map: ' + docTypeToCode);

      // 3. Check if each required document type has a folder with at least one file
      Map<String, Boolean> docTypeUploaded = new Map<String, Boolean>();
      for (String docType : requiredDocTypes) {
        docTypeUploaded.put(docType, false);
      }

      // Check for required document folders
      for (VendorDetailWrapper.Folder folder : folders) {
       // System.debug('### Checking folder: ' + folder.folderName);
        if (folder == null || String.isBlank(folder.folderName) || folder.files == null) {
          //System.debug('### Folder is null or invalid');
          continue;
        }
      //  System.debug('### Folder files: ' + folder.files);
        for (String docType : requiredDocTypes) {
          if (docTypeToFolder.containsKey(docType) && 
              folder.folderName != null && 
              folder.folderName.equalsIgnoreCase(docTypeToFolder.get(docType)) && 
              !folder.files.isEmpty()) {
            docTypeUploaded.put(docType, true);
          //  System.debug('### Document type ' + docType + ' marked as uploaded');
            break; // Found match, no need to check other doc types for this folder
          }
        }
      }
      //System.debug('### Document Upload Status: ' + docTypeUploaded);

      // 4. Update each individual document tracker to Completed as soon as its doc is uploaded
      List<String> completedIndividualTrackerCodes = new List<String>();
      for (String docType : requiredDocTypes) {
        if (docTypeUploaded.get(docType) && docTypeToCode.containsKey(docType)) {
          String docCode = docTypeToCode.get(docType);
         // System.debug('### Processing document type: ' + docType + ' with code: ' + docCode);
          
          List<Timeline_Tracker__c> docTrackers = TimelineTrackerSelector.newInstance()
            .selectByAccountIdCodeAndRecordTypeId(
              TimelineTrackerProcessor.getRecordTypeId('Actual'),
              vendorId,
              new List<String>{docCode},
              VenlinkDatabase.getWithoutSharingInstance()
            );
          
          //System.debug('### Found ' + docTrackers.size() + ' timeline trackers for document type: ' + docType);
          
          List<Timeline_Tracker__c> trackersToUpdate = new List<Timeline_Tracker__c>();
          for (Timeline_Tracker__c tracker : docTrackers) {
          //  System.debug('### Tracker status before update: ' + tracker.Status__c + ' for code: ' + tracker.Code__c);
            if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
              tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
              tracker.Modified_Date__c = System.now();
              tracker.Modified_By__c = UserInfo.getUserId();
              trackersToUpdate.add(tracker);
             // System.debug('### Added tracker to update list: ' + tracker.Code__c);
            } else {
              System.debug('### Tracker already completed: ' + tracker.Code__c);
            }
            // Track completed individual tracker codes
            completedIndividualTrackerCodes.add(docCode);
          }
          
          if (!trackersToUpdate.isEmpty()) {
            try {
              update trackersToUpdate;
             // System.debug('### Successfully updated ' + trackersToUpdate.size() + ' trackers for document type: ' + docType);
            } catch (Exception updateEx) {
              System.debug('### Error updating trackers: ' + updateEx.getMessage());
            }
          } else {
            System.debug('### No trackers to update for document type: ' + docType);
          }
        } else {
          if (!docTypeUploaded.get(docType)) {
            System.debug('### Document type ' + docType + ' not uploaded yet');
          }
          if (!docTypeToCode.containsKey(docType)) {
            System.debug('### No timeline tracker code found for document type: ' + docType);
          }
        }
      }

      // 5. Check if all required document types are uploaded
      Boolean allRequiredUploaded = true;
      for (String docType : requiredDocTypes) {
        if (!docTypeUploaded.get(docType)) {
          allRequiredUploaded = false;
          break;
        }
      }
     // System.debug('### All Required Documents Uploaded: ' + allRequiredUploaded);

      // 6. Check if all individual timeline trackers for required documents are completed
      Boolean allIndividualTrackersCompleted = true;
      Set<String> requiredTrackerCodes = new Set<String>();
      for (String docType : requiredDocTypes) {
        if (docTypeToCode.containsKey(docType)) {
          requiredTrackerCodes.add(docTypeToCode.get(docType));
        }
      }

      if (!requiredTrackerCodes.isEmpty()) {
        List<Timeline_Tracker__c> allIndividualTrackers = TimelineTrackerSelector.newInstance()
          .selectByAccountIdCodeAndRecordTypeId(
            TimelineTrackerProcessor.getRecordTypeId('Actual'),
            vendorId,
            new List<String>(requiredTrackerCodes),
            VenlinkDatabase.getWithoutSharingInstance()
          );
        
        for (Timeline_Tracker__c tracker : allIndividualTrackers) {
          System.debug('### Checking individual tracker: ' + tracker.Code__c + ' with status: ' + tracker.Status__c);
          if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
            allIndividualTrackersCompleted = false;
            System.debug('### Individual tracker not completed: ' + tracker.Code__c + ' with status: ' + tracker.Status__c);
            break;
          }
        }
      }
      System.debug('### All Individual Trackers Completed: ' + allIndividualTrackersCompleted);

      // 7. If all required documents are uploaded AND all individual trackers are completed, 
      //    then update UPLOAD_ONBOARDING_DOCUMENTS tracker and process next steps
      if (allRequiredUploaded && allIndividualTrackersCompleted) {
        System.debug('### All required documents uploaded and individual trackers completed, processing main UPLOAD_ONBOARDING_DOCUMENTS tracker');
        
        List<Timeline_Tracker__c> uploadTrackers = TimelineTrackerSelector.newInstance()
          .selectByAccountIdCodeAndRecordTypeId(
            TimelineTrackerProcessor.getRecordTypeId('Actual'),
            vendorId,
            new List<String>{TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS},
            VenlinkDatabase.getWithoutSharingInstance()
          );
        
        Boolean shouldProcessTimeline = false;
        for (Timeline_Tracker__c tracker : uploadTrackers) {
          System.debug('### Checking main tracker: ' + tracker.Code__c + ' with status: ' + tracker.Status__c);
          if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
            shouldProcessTimeline = true;
            break;
          }
        }
        
        if (shouldProcessTimeline) {
          try {
            TimelineTrackerController.processTimelineTrackers(
              vendorRequests[0].Id, 
              new List<String>{TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS},
              new List<String>{
                TimelineTrackerConstants.VERIFY_COMPANY_PROFILE,
                TimelineTrackerConstants.VALIDATE_CONTACT_INFORMATION,
                TimelineTrackerConstants.CONFIRM_ONBOARDING_DOCUMENTS,
                TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT
              }
            );
            System.debug('### Successfully processed UPLOAD_ONBOARDING_DOCUMENTS timeline tracker');
          } catch (Exception e) {
            System.debug('### Error processing timeline tracker in checkOnboardingDocumentsAndUpdateTimeline: ' + e.getMessage());
          }
        } else {
          System.debug('### UPLOAD_ONBOARDING_DOCUMENTS tracker already completed');
        }
        
        // Create VenLink tasks since all documents are uploaded and processed
        try {
          TimelineTrackerController.createVenLinkTasks(new Set<Id>{vendorId});
          TimelineTrackerController.createAssessmentRecords(new Set<Id>{vendorId});
          System.debug('### Successfully created VenLink tasks and assessment records');
        } catch (Exception e) {
          System.debug('### Error creating VenLink tasks: ' + e.getMessage());
        }
        return true;
      } else {
        if (!allRequiredUploaded) {
          System.debug('### Not all required documents uploaded yet');
        }
        if (!allIndividualTrackersCompleted) {
          System.debug('### Not all individual timeline trackers completed yet');
        }
      }
      
      return allRequiredUploaded && allIndividualTrackersCompleted;
    } catch (Exception e) {
      System.debug('### Error in checkOnboardingDocumentsAndUpdateTimeline: ' + e.getMessage());
      throw new CustomException('Failed to check onboarding documents: ' + e.getMessage());
    }
  }

  /**
   * @description Validates and completes an assessment by checking all related issues and cases are closed
   * Checks if all required onboarding documents are uploaded and triggers timeline tracker
   * @param vendorId The vendor account ID to check documents for
   * @return Boolean indicating if all required documents are present
   */
  public Boolean checkOnboardingTaxDocumentsAndUpdateTimeline(List<VendorDetailWrapper.Folder> folders, Id vendorId) {
    try {
      // Validate input parameters
      if (vendorId == null) {
        // System.debug('### Vendor ID is null');
        return false;
      }

      Boolean hasTaxDocs = false;

      // Check if folders is null or empty
      if (folders == null || folders.isEmpty()) {
        // System.debug('### No folders found for vendor: ' + vendorId);
        return false;
      }

      // Check for required document folders
      for (VendorDetailWrapper.Folder folder : folders) {
        if (folder == null || String.isBlank(folder.folderName) || folder.files == null) {
          continue;
        }
        if (folder.folderName == 'Tax' && !folder.files.isEmpty()) {
          hasTaxDocs = true;
        }
      }

      // If all 3 required document types are uploaded, trigger timeline tracker
      if (hasTaxDocs) {
        List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
          .selectByAccount(new Set<Id>{ vendorId }, VenlinkDatabase.getWithoutSharingInstance());

        if (!vendorRequests.isEmpty()) {
          // Only call processTimelineTrackers if Answer_1__c is 'Yes' AND documents haven't been processed before
          if (vendorRequests[0] != null && vendorRequests[0].Answer_1__c == 'Yes') {
            
            // Check if UPLOAD_ONBOARDING_DOCUMENTS tracker is already completed to avoid re-processing
            List<Timeline_Tracker__c> uploadTrackers = TimelineTrackerSelector.newInstance()
              .selectByAccountIdCodeAndRecordTypeId(
                TimelineTrackerProcessor.getRecordTypeId('Actual'),
                vendorId, 
                new List<String>{TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS},
                VenlinkDatabase.getWithoutSharingInstance()
              );
            
            Boolean shouldProcessTimeline = false;
            for (Timeline_Tracker__c tracker : uploadTrackers) {
              if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                shouldProcessTimeline = true;
                break;
              }
            }
             TimelineTrackerController.processTimelineTrackers(
                  vendorId, new List<String>
                  {TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS},
                  new List<String>{
                    TimelineTrackerConstants.VERIFY_COMPANY_PROFILE,
                    TimelineTrackerConstants.VALIDATE_CONTACT_INFORMATION,
                    TimelineTrackerConstants.CONFIRM_ONBOARDING_DOCUMENTS,
                    TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT,
                    TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT
                   // TimelineTrackerConstants.REVIEW_AND_APPROVE_VENDOR_REGISTRATION_ONBOARDING_STAGE
                  }
                );
            
            if (shouldProcessTimeline) {
              try {
                TimelineTrackerController.processTimelineTrackers(
                  vendorRequests[0].Id, new List<String>
                  {TimelineTrackerConstants.UPLOAD_ONBOARDING_DOCUMENTS},
                  new List<String>{
                    TimelineTrackerConstants.VERIFY_COMPANY_PROFILE,
                    TimelineTrackerConstants.VALIDATE_CONTACT_INFORMATION,
                    TimelineTrackerConstants.CONFIRM_ONBOARDING_DOCUMENTS,
                    TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT,
                    TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT
                   // TimelineTrackerConstants.REVIEW_AND_APPROVE_VENDOR_REGISTRATION_ONBOARDING_STAGE
                  }
                );

              } catch (Exception e) {
              }
            } else {
            }
          }
          // Create VenLink tasks regardless of Answer_1__c value since documents are uploaded
          try {
            TimelineTrackerController.createVenLinkTasks(new Set<Id>{vendorId});
            TimelineTrackerController.createAssessmentRecords(new Set<Id>{vendorId});
            // System.debug('### VenLink tasks created for vendor: ' + vendorId);
          } catch (Exception e) {
          }
          return true;
        }
      }
      return hasTaxDocs;
    } catch (Exception e) {
      System.debug('### Error checking onboarding documents: ' + e.getMessage());
      throw new CustomException('Failed to check onboarding documents: ' + e.getMessage());
    }
  }
  /**
   * @description Validates and completes an assessment by checking all related issues are closed
   * @param assessmentId The ID of the assessment to complete
   * @return Map containing success status and message
   */
  public Map<String, Object> completeAssessment(Id assessmentId) {
    Map<String, Object> result = new Map<String, Object>();
    
    try {
      // Validate input
      if (assessmentId == null) {
        result.put('success', false);
        result.put('message', 'Assessment ID is required.');
        return result;
      }
      
      // Get database instance
      VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
      
      // Fetch the assessment record
      List<Assessments__c> assessments = AssessmentSelector.newInstance()
        .selectByIds(new Set<Id>{assessmentId}, db);
      
      if (assessments.isEmpty()) {
        result.put('success', false);
        result.put('message', 'Assessment record not found.');
        return result;
      }
      
      Assessments__c assessment = assessments[0];
      
      // Check if assessment is already completed
      if (assessment.Status__c == 'Completed') {
        result.put('success', false);
        result.put('message', 'Assessment is already completed.');
        return result;
      }
      
      // Get all issues related to this assessment
      List<Issue__c> relatedIssues = IssueSelector.newInstance()
        .selectIssueByAssessmentId(new Set<Id>{assessmentId}, db);
      
      // Check if all issues are closed
      List<Issue__c> openIssues = new List<Issue__c>();
      Set<Id> issueId = new Set<Id>();
      for (Issue__c issue : relatedIssues) {
        issueId.add(issue.Id);
        if (issue.Issue_Status__c != 'Closed' && issue.Issue_Status__c != 'Overridden') {
          openIssues.add(issue);
          
        }
      }
      
      // Get all cases related to this assessment
      List<Case> relatedCases = CaseSelector.newInstance()
        .selectByTimelineTrackerId(new Set<String>{assessment.Timeline_Tracker__c}, db);

      List<Case> openCases = new List<Case>();
      Set<Id> caseIds = new Set<Id>();
      for (Case caseRecord : relatedCases) {
        caseIds.add(caseRecord.Id);
        if (caseRecord.Status != 'Closed' && caseRecord.Status != 'Merged') {
          openCases.add(caseRecord);
        }
      }
      
      // Check if there are open issues - if yes, assessment cannot be completed
      if (!openIssues.isEmpty()) {
        String issueNames = '';
        for (Integer i = 0; i < openIssues.size() && i < 3; i++) {
          if (i > 0) issueNames += ', ';
          issueNames += openIssues[i].Name;
        }
        if (openIssues.size() > 3) {
          issueNames += ' and ' + (openIssues.size() - 3) + ' more';
        }
        
        result.put('success', false);
        result.put('message', 'Assessment cannot be completed. There are ' + openIssues.size() + ' open issue(s): ' + issueNames);
        result.put('hasOpenIssues', true);
        result.put('openIssueCount', openIssues.size());
        result.put('openIssuesText', issueNames);
        result.put('openIssues', openIssues);
        return result;
      }
      
      // Check if there are open cases - if yes, assessment cannot be completed
      if (!openCases.isEmpty()) {
        String caseNumbers = '';
        for (Integer i = 0; i < openCases.size() && i < 3; i++) {
          if (i > 0) caseNumbers += ', ';
          caseNumbers += openCases[i].CaseNumber;
        }
        if (openCases.size() > 3) {
          caseNumbers += ' and ' + (openCases.size() - 3) + ' more';
        }
        
        result.put('success', false);
        result.put('message', 'Assessment cannot be completed. There are ' + openCases.size() + ' open case(s): ' + caseNumbers);
        result.put('hasOpenCases', true);
        result.put('openCaseCount', openCases.size());
        result.put('openCasesText', caseNumbers);
        result.put('openCases', openCases);
        return result;
      }

      // Update related issue tasks to completed
      List<Task> issueRelatedTasks = TaskSelector.newInstance()
          .selectTasksRelatedToIssues(issueId, VenlinkDatabase.getWithoutSharingInstance());

      if (!issueRelatedTasks.isEmpty()) {
          for (Task task : issueRelatedTasks) {
              task.Status = 'Completed';
          }
          update issueRelatedTasks; // bulk update instead of inside loop
      }
      
      // Store success state for issues and cases
      result.put('hasOpenIssues', false);
      result.put('openIssueCount', 0);
      result.put('hasOpenCases', false);
      result.put('openCaseCount', 0);
      
      // All validations passed, update assessment status
      assessment.Status__c = 'Completed';
      assessment.Assessment_Completion_Date__c = Date.today();
      
      // Update assessment record
      update assessment;
      
      result.put('success', true);
      result.put('message', 'Assessment has been successfully marked as completed.');
      result.put('assessmentName', assessment.Name);
      
    } catch (Exception e) {
      // // Log error using existing logging mechanism
      // System.debug('### Error in completeAssessment: ' + e.getMessage());
      // System.debug('### Assessment ID: ' + assessmentId);
      
      result.put('success', false);
      result.put('message', 'An error occurred while completing the assessment: ' + e.getMessage());
    }
    
    return result;
  }
  
  /**
   * @description Gets assessment details and related issues for validation
   * @param assessmentId The ID of the assessment
   * @return Map containing assessment details and related issues
   */
  public Map<String, Object> getAssessmentDetails(Id assessmentId) {
    Map<String, Object> result = new Map<String, Object>();
    
    try {
      if (assessmentId == null) {
        result.put('success', false);
        result.put('message', 'Assessment ID is required.');
        return result;
      }
      
      // Get database instance
      VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
      
      // Fetch the assessment record
      List<Assessments__c> assessments = AssessmentSelector.newInstance()
        .selectByIds(new Set<Id>{assessmentId}, db);
      
      if (assessments.isEmpty()) {
        result.put('success', false);
        result.put('message', 'Assessment record not found.');
        return result;
      }
      
      Assessments__c assessment = assessments[0];
      
      // Get all issues related to this assessment
      List<Issue__c> relatedIssues = IssueSelector.newInstance()
        .selectIssueByAssessmentId(new Set<Id>{assessmentId}, db);
      
      // Count open and closed issues
      Integer openCount = 0;
      Integer closedCount = 0;
      List<Map<String, Object>> issueList = new List<Map<String, Object>>();
      
      for (Issue__c issue : relatedIssues) {
        Map<String, Object> issueData = new Map<String, Object>();
        issueData.put('Id', issue.Id);
        issueData.put('Name', issue.Name);
        issueData.put('Status', issue.Issue_Status__c);
        issueData.put('Type', issue.Issue_Type__c);
        issueData.put('Category', issue.Issue_category__c);
        issueData.put('Comments', issue.Comments__c);
        issueData.put('CreatedDate', issue.CreatedDate);
        issueData.put('Deadline', issue.Deadline__c);
        issueData.put('DateResolved', issue.Date_Resolved__c);
        issueList.add(issueData);
        
        if (issue.Issue_Status__c == 'Closed' || issue.Issue_Status__c == 'Overridden') {
          closedCount++;
        } else {
          openCount++;
        }
      }
      
      // Store open issues information for warning message
      if (openCount > 0) {
        String issueNames = '';
        List<Issue__c> openIssues = new List<Issue__c>();
        for (Issue__c issue : relatedIssues) {
          if (issue.Issue_Status__c != 'Closed' && issue.Issue_Status__c != 'Overridden') {
            openIssues.add(issue);
          }
        }
        
        for (Integer i = 0; i < openIssues.size() && i < 3; i++) {
          if (i > 0) issueNames += ', ';
          issueNames += openIssues[i].Name;
        }
        if (openIssues.size() > 3) {
          issueNames += ' and ' + (openIssues.size() - 3) + ' more';
        }
        
        result.put('hasOpenIssues', true);
        result.put('openIssueCount', openCount);
        result.put('openIssuesText', issueNames);
      } else {
        result.put('hasOpenIssues', false);
        result.put('openIssueCount', 0);
        result.put('openIssuesText', '');
      }

      List<Case> relatedCase = CaseSelector.newInstance()
        .selectByTimelineTrackerId(new Set<String>{assessment.Timeline_Tracker__c}, db);

      List<Case> openCase = new List<Case>();
      Set<Id> caseId = new Set<Id>();
      for (case caseRecord : relatedCase) {
        caseId.add(caseRecord.Id);
        if (caseRecord.Status != 'Closed' && caseRecord.Status != 'Merged') {
          openCase.add(caseRecord);
          
        }
      }

      // store open cases information for warning message
      if (!openCase.isEmpty()) {
        String caseNumber = '';
        for (Integer i = 0; i < openCase.size() && i < 3; i++) {
          if (i > 0) caseNumber += ', ';
          caseNumber += openCase[i].CaseNumber;
        }
        if (openCase.size() > 3) {
          caseNumber += ' and ' + (openCase.size() - 3) + ' more';
        }
        
        result.put('hasOpenCases', true);
        result.put('openCaseCount', openCase.size());
        result.put('openCasesText', CaseNumber);
        result.put('openCase', openCase);
      } else {
        result.put('hasOpenCases', false);
        result.put('openCaseCount', 0);
      }
      
      result.put('success', true);
      result.put('assessment', new Map<String, Object>{
        'Id' => assessment.Id,
        'Name' => assessment.Name,
        'Status' => assessment.Status__c,
        'CompletionDate' => assessment.Assessment_Completion_Date__c,
        'AccountName' => assessment.Account__r?.Name,
        'RecordTypeName' => assessment.RecordType?.Name
      });
      result.put('issues', issueList);
      result.put('totalIssues', relatedIssues.size());
      result.put('openIssues', openCount);
      result.put('closedIssues', closedCount);
      result.put('canComplete', openCount == 0 && assessment.Status__c != 'Completed');
      
    } catch (Exception e) {
      // System.debug('### Error in getAssessmentDetails: ' + e.getMessage());
      // System.debug('### Assessment ID: ' + assessmentId);
      
      result.put('success', false);
      result.put('message', 'An error occurred while fetching assessment details: ' + e.getMessage());
    }
    
    return result;
  }
    // Helper method to send issue notification to approval queue users
  private void sendIssueNotification(Issue__c issueRec, Vendor_Request__c vendorRequest) {
    try {
      // Implementation for sending notification to Vendor Request Approval Queue users
      // This should be implemented based on your notification requirements
      System.debug('Sending issue notification for Issue: ' + issueRec.Id + ' and Vendor Request: ' + vendorRequest.Id);
      // Add your notification logic here
    } catch (Exception e) {
      System.debug('Error sending issue notification: ' + e.getMessage());
    }
  }
  
  // Helper method to get task subject based on issue category
  private String getTaskSubjectBasedOnIssueCategory(Issue__c issueRec) {
    if(issueRec == null || String.isBlank(issueRec.Issue_Category__c)) {
      return 'Contract Negotiation - Review Required';
    }
    
    // Map issue categories to task subjects
    Map<String, String> categoryToSubjectMap = new Map<String, String>{
      'Health and Safety' => 'Contract Negotiation - Health and Safety Review',
      'Due Diligence' => 'Contract Negotiation - Due Diligence Review',
      'Missing Contact Information' => 'Contract Negotiation - Contact Information Review',
      'Missing Onboarding Documents' => 'Contract Negotiation - Document Review',
      'Insurance' => 'Contract Negotiation - Insurance Review'
    };
    
    String subject = categoryToSubjectMap.get(issueRec.Issue_Category__c);
    return String.isNotBlank(subject) ? subject : 'Contract Negotiation - ' + issueRec.Issue_Category__c + ' Review';
  }

  /**
   * @description Posts messages to the Chatter group when document fields are updated (bulkified)
   * @param newAccounts List of new Account records
   * @param oldAccountsMap Map of old Account records by Id
   */
  public static void postDocumentUpdatesToChatterGroup(List<Account> newAccounts, Map<Id, Account> oldAccountsMap) {
    try {
      // Get Chatter group name from key-value store
      String groupName = Cust_KeyValueHelper.getTextValue('Chatter_Support_Group_Developer_Name');
      if (String.isBlank(groupName)) {
        return;
      }

      // Get Chatter Group by Name
      List<CollaborationGroup> groups = [
        SELECT Id
        FROM CollaborationGroup
        WHERE Name = :groupName
        LIMIT 1
      ];
      
      if (groups.isEmpty()) {
        return;
      }
      
      Id groupId = groups[0].Id;
      List<FeedItem> feedItemsToInsert = new List<FeedItem>();

      // Process each account
      for (Account acc : newAccounts) {
        Account oldAccount = oldAccountsMap?.get(acc.Id);
        List<String> newlyUploadedDocs = new List<String>();
        
        // Check each document field to see if it changed from false to true with explicit boolean checks
        if (acc.Tax_Document_Submitted__c == true && (oldAccount == null || oldAccount.Tax_Document_Submitted__c == false)) {
          newlyUploadedDocs.add('Tax Document');
        }
        
        if (acc.Pricing_Document_Submitted__c == true && (oldAccount == null || oldAccount.Pricing_Document_Submitted__c == false)) {
          newlyUploadedDocs.add('Pricing Document');
        }
        
        if (acc.Certificate_of_Insurance_Submitted__c == true && (oldAccount == null || oldAccount.Certificate_of_Insurance_Submitted__c == false)) {
          newlyUploadedDocs.add('Certificate of Insurance');
        }
        
        if (acc.Other_Documents_Submitted__c == true && (oldAccount == null || oldAccount.Other_Documents_Submitted__c == false)) {
          newlyUploadedDocs.add('Other Documents');
        }
        
        if (acc.Upload_Onboarding_Documents__c == true && (oldAccount == null || oldAccount.Upload_Onboarding_Documents__c == false)) {
          newlyUploadedDocs.add('Upload Onboarding Documents');
        }

        if (acc.Sample_Invoice_Submitted__c == true && (oldAccount == null || oldAccount.Sample_Invoice_Submitted__c == false)) {
          newlyUploadedDocs.add('Sample Invoice');
        }

        if (acc.Bank_Information_Submitted__c == true && (oldAccount == null || oldAccount.Bank_Information_Submitted__c == false)) {
          newlyUploadedDocs.add('Bank Information Document');
        }

        if (acc.Contract_Submitted__c == true && (oldAccount == null || oldAccount.Contract_Submitted__c == false)) {
          newlyUploadedDocs.add('Contract Document');
        }

        // Create feed item if there are newly uploaded documents
        if (!newlyUploadedDocs.isEmpty()) {
          String message = 'The following documents have been uploaded for vendor ' 
            + acc.Name + '\n• ' 
            + String.join(newlyUploadedDocs, '\n• ');

          FeedItem post = new FeedItem();
          post.ParentId = groupId;
          post.Body = message;
          post.Type = 'TextPost';
          feedItemsToInsert.add(post);

            List<Customer_Portal_Bell_Notification__mdt> bellNotifications = Cust_BellNotificationSelector.newInstance()
              .selectByDeveloperName(
                new Set<String>{ 'Vendor_Upload_Files' },
                VenlinkDatabase.getWithoutSharingInstance()
              );

            
            String bellNotDescription = bellNotifications[0]
              .Notification_Description__c;
            bellNotDescription = bellNotDescription.replace('{Name}', acc.Name);

            Cust_BellNotificationService.sendNotification(
              new Cust_BellNotificationService.NotificationRequest(
                acc.Id,
                bellNotifications[0].Notification_Title__c,
                bellNotDescription,
                new Set<String>{UserInfo.getUserId()} // For testing, send to current user only
              )
            );
        }
      }
      
      // Bulk insert all feed items
      if (!feedItemsToInsert.isEmpty()) {
        insert feedItemsToInsert;
      }
      
    } catch (Exception ex) {
      System.debug('Error posting to Chatter group: ' + ex.getMessage());
    }
  }

  /**
   * @description Creates Health & Safety and Cyber Security assessments on Parent Account based on Vendor Type requirements
   * @param childAccountId The child account ID
   * @param parentAccountId The parent account ID where assessments will be created
   */
  public void createParentAssessmentsBasedOnVendorType(String childAccountId, String parentAccountId) {
      try {
          if (String.isBlank(childAccountId) || String.isBlank(parentAccountId)) {
              throw new CustomApexException('Child Account ID and Parent Account ID cannot be null or empty');
          }
          
          VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
          
          // Get the child account with vendor type information
          List<Account> childAccounts = AccountSelector.newInstance()
              .selectByIds(new Set<Id>{ childAccountId }, db);
          
          if (childAccounts.isEmpty()) {
              throw new CustomApexException('Child account not found with ID: ' + childAccountId);
          }
          
          Account childAccount = childAccounts[0];
          
          // Check if vendor type exists and get requirements
          if (childAccount.Vendor_Type__r == null) {
              System.debug('No Vendor Type found for account: ' + childAccountId);
              return;
          }
          
          List<Assessments__c> assessmentsToCreate = new List<Assessments__c>();
          
          // Check if Health & Safety assessment is required and doesn't already exist
          if (childAccount.Vendor_Type__r.Health_Safety_Verification_Required__c == 'Yes') {
              System.debug('Health & Safety verification required for parent: ' + parentAccountId);
              if (!assessmentExistsOnParent(parentAccountId, 'Health_Safety')) {
                  Assessments__c healthSafetyAssessment = createHealthSafetyAssessmentForParent(parentAccountId);
                  assessmentsToCreate.add(healthSafetyAssessment);
                  System.debug('Created Health & Safety assessment for parent: ' + parentAccountId);
              } else {
                  System.debug('Health & Safety assessment already exists for parent: ' + parentAccountId);
              }
          }
          
          // Check if Cyber Security assessment is required and doesn't already exist
          if (childAccount.Vendor_Type__r.Cyber_Security_Verification_Required__c == 'Yes') {
              System.debug('Cyber Security verification required for parent: ' + parentAccountId);
              if (!assessmentExistsOnParent(parentAccountId, 'Cyber_Security')) {
                  Assessments__c cyberSecurityAssessment = createCyberSecurityAssessmentForParent(parentAccountId);
                  assessmentsToCreate.add(cyberSecurityAssessment);
                  System.debug('Created Cyber Security assessment for parent: ' + parentAccountId);
              } else {
                  System.debug('Cyber Security assessment already exists for parent: ' + parentAccountId);
              }
          }
          
          // Insert assessments if any are required
          if (!assessmentsToCreate.isEmpty()) {
              upsert assessmentsToCreate;
              System.debug('Created ' + assessmentsToCreate.size() + ' assessments for Parent Account: ' + parentAccountId);
          }
          
      } catch (Exception e) {
          System.debug(LoggingLevel.ERROR, 'Error creating parent assessments: ' + e.getMessage());
          throw new CustomApexException('Error creating parent assessments: ' + e.getMessage());
      }
  }

  /**
   * @description Checks if an assessment of a specific type already exists on the parent account
   * @param parentAccountId The parent account ID
   * @param recordTypeName The record type name to check for
   * @return Boolean indicating if assessment already exists
   */
  private Boolean assessmentExistsOnParent(String parentAccountId, String recordTypeName) {
      try {
          // Get all existing assessments for the parent account
          List<Assessments__c> existingAssessments = AssessmentSelector.newInstance()
              .selectAssessmentByClientId(
                  new Set<Id>{ parentAccountId },
                  VenlinkDatabase.getWithoutSharingInstance()
              );
          
          // Get the record type we're looking for
          List<RecordType> recordTypes = RecordTypeSelector.newInstance()
              .selectByNameAndSObject(
                  recordTypeName,
                  'Assessments__c',
                  VenlinkDatabase.getWithoutSharingInstance()
              );
          
          Id targetRecordTypeId = null;
          if (!recordTypes.isEmpty()) {
              targetRecordTypeId = recordTypes[0].Id;
          }
          
          // Check if assessment already exists with this record type
          for (Assessments__c assessment : existingAssessments) {
              // Check by record type first
              if (targetRecordTypeId != null && assessment.RecordTypeId == targetRecordTypeId) {
                  //System.debug('Assessment already exists with RecordType: ' + recordTypeName + ' for parent: ' + parentAccountId);
                  return true;
              }
              
              // Also check by assessment name as backup
              if (String.isNotBlank(assessment.Name)) {
                  if ((recordTypeName == 'Health_Safety' && assessment.Name.containsIgnoreCase('Health')) ||
                      (recordTypeName == 'Cyber_Security' && assessment.Name.containsIgnoreCase('Cyber'))) {
                      System.debug('Assessment already exists with similar name for parent: ' + parentAccountId);
                      return true;
                  }
              }
          }
          
          return false;
          
      } catch (Exception e) {
          System.debug('Error checking existing assessments: ' + e.getMessage());
          // Return true to be safe and prevent potential duplicates
          return true;
      }
  }

  /**
   * @description Creates a Health & Safety assessment for parent account using parentId
   * @param parentId The parent account ID
   * @return Assessments__c The health & safety assessment record
   */
  private Assessments__c createHealthSafetyAssessmentForParent(String parentId) {
      Assessments__c assessment = new Assessments__c();
      
      // Set record type
      List<RecordType> healthSafetyRecordTypes = RecordTypeSelector.newInstance()
          .selectByNameAndSObject(
              'Health_Safety',
              'Assessments__c',
              VenlinkDatabase.getWithoutSharingInstance()
          );
      
      if (!healthSafetyRecordTypes.isEmpty()) {
          assessment.RecordTypeId = healthSafetyRecordTypes[0].Id;
      }
      
      assessment.Account__c = parentId; // Link to parent account using parentId
      assessment.Status__c = 'Pending';
      assessment.Assessment_Completion_Date__c = Date.today();
      
      // Set default values for health & safety related fields (same as upsertAssessments)
      assessment.Vendor_enter_job_sites__c = 'No';
      assessment.Work_with_hazardous_material__c = 'No';
      assessment.Remove_asbestos__c = 'No';
      assessment.Vendor_transport_hazardous_material__c = 'No';
      assessment.Drilling_downhole_underground_work__c = 'No';
      assessment.Deliver_Products_or_Goods__c = 'No';
      assessment.Utilize_Contract_Employees_Temp_Agencie__c = 'No';
      assessment.Own_Rent_Borrow_or_Lease_Equipment__c = 'No';
      assessment.Vendor_provide_professional_service__c = 'No';
      assessment.Vendor_have_vehicles_used_for_work__c = 'No';
      assessment.Vendor_use_any_aircraft_for_work__c = 'No';
      assessment.Additional_Insured_Status__c = 'No';
      assessment.Waiver_of_Subrogation__c = 'No';
      
      return assessment;
  }

  /**
   * @description Creates a Cyber Security assessment for parent account using parentId
   * @param parentId The parent account ID
   * @return Assessments__c The cyber security assessment record
   */
  private Assessments__c createCyberSecurityAssessmentForParent(String parentId) {
      Assessments__c assessment = new Assessments__c();
      
      // Set record type
      List<RecordType> cyberSecurityRecordTypes = RecordTypeSelector.newInstance()
          .selectByNameAndSObject(
              'Cyber_Security',
              'Assessments__c',
              VenlinkDatabase.getWithoutSharingInstance()
          );
      
      if (!cyberSecurityRecordTypes.isEmpty()) {
          assessment.RecordTypeId = cyberSecurityRecordTypes[0].Id;
      }
      
      assessment.Account__c = parentId; // Link to parent account using parentId
      assessment.Status__c = 'Pending';
      assessment.Assessment_Completion_Date__c = Date.today();
      
      // Set default values for cyber security related fields (same as upsertAssessments)
      assessment.Provide_software_or_access_systems_data__c = 'No';
      assessment.Vendor_use_unmanned_aerial_vehicles__c = 'No';
      
      return assessment;
  }

  /**
   * @description Gets assessments for an account including assessments from parent account
   * @param accountId The child account ID
   * @return List<Assessments__c> Combined list of child and parent assessments
   */
  public List<Assessments__c> getAssessmentsIncludingParent(String accountId) {
      try {
          if (String.isBlank(accountId)) {
              return new List<Assessments__c>();
          }
          
          VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
          Set<Id> accountIdsToQuery = new Set<Id>{accountId};
          
          // Get the child account to check if it has a parent
          List<Account> childAccounts = AccountSelector.newInstance()
              .selectByIds(new Set<Id>{ accountId }, db);
          
          // If account has a parent, also query parent's assessments
          if (!childAccounts.isEmpty() && String.isNotBlank(childAccounts[0].ParentId)) {
              accountIdsToQuery.add(childAccounts[0].ParentId);
          }
          
          // Get assessments for both child and parent accounts
          List<Assessments__c> assessments = AssessmentSelector.newInstance()
              .selectAssessmentByClientId(accountIdsToQuery, db);
          
          return assessments;
          
      } catch (Exception e) {
          System.debug(LoggingLevel.ERROR, 'Error getting assessments including parent: ' + e.getMessage());
          return new List<Assessments__c>();
      }
  }

  /**
   * @description Gets assessments for multiple accounts including their parent assessments
   * @param accountIds Set of child account IDs
   * @return List<Assessments__c> Combined list of child and parent assessments
   */
  public List<Assessments__c> getAssessmentsIncludingParentBulk(Set<Id> accountIds) {
      try {
          if (accountIds == null || accountIds.isEmpty()) {
              return new List<Assessments__c>();
          }
          
          VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
          Set<Id> accountIdsToQuery = new Set<Id>(accountIds);
          
          // Get the child accounts to check if they have parents
          List<Account> childAccounts = AccountSelector.newInstance()
              .selectByIds(accountIds, db);
          
          // Add parent IDs to the query set
          for (Account childAccount : childAccounts) {
              if (String.isNotBlank(childAccount.ParentId)) {
                  accountIdsToQuery.add(childAccount.ParentId);
              }
          }
          
          // Get assessments for both child and parent accounts
          List<Assessments__c> assessments = AssessmentSelector.newInstance()
              .selectAssessmentByClientId(accountIdsToQuery, db);
          
          return assessments;
          
      } catch (Exception e) {
          System.debug(LoggingLevel.ERROR, 'Error getting bulk assessments including parent: ' + e.getMessage());
          return new List<Assessments__c>();
      }
  }

  /**
   * @description Removes duplicate assessments for a parent account
   * @param parentAccountId The parent account ID
   */
  public void removeDuplicateAssessments(String parentAccountId) {
      try {
          if (String.isBlank(parentAccountId)) {
              return;
          }
          
          VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
          
          // Get all assessments for the parent account
          List<Assessments__c> allAssessments = AssessmentSelector.newInstance()
              .selectAssessmentByClientId(
                  new Set<Id>{ parentAccountId },
                  db
              );
          
          // Group assessments by record type
          Map<Id, List<Assessments__c>> assessmentsByRecordType = new Map<Id, List<Assessments__c>>();
          
          for (Assessments__c assessment : allAssessments) {
              if (assessment.RecordTypeId != null) {
                  if (!assessmentsByRecordType.containsKey(assessment.RecordTypeId)) {
                      assessmentsByRecordType.put(assessment.RecordTypeId, new List<Assessments__c>());
                  }
                  assessmentsByRecordType.get(assessment.RecordTypeId).add(assessment);
              }
          }
          
          // Find duplicates and keep only the most recent one
          List<Assessments__c> assessmentsToDelete = new List<Assessments__c>();
          
          for (Id recordTypeId : assessmentsByRecordType.keySet()) {
              List<Assessments__c> assessmentsOfType = assessmentsByRecordType.get(recordTypeId);
              
              if (assessmentsOfType.size() > 1) {
                  System.debug('Found ' + assessmentsOfType.size() + ' duplicate assessments of same type for parent: ' + parentAccountId);
                  
                  // Sort by creation date (most recent first)
                  assessmentsOfType.sort(new AssessmentCreatedDateComparator());
                  
                  // Keep the first (most recent), delete the rest
                  for (Integer i = 1; i < assessmentsOfType.size(); i++) {
                      assessmentsToDelete.add(assessmentsOfType[i]);
                  }
              }
          }
          
          // Delete duplicates
          if (!assessmentsToDelete.isEmpty()) {
              delete assessmentsToDelete;
              System.debug('Removed ' + assessmentsToDelete.size() + ' duplicate assessments for parent: ' + parentAccountId);
          }
          
      } catch (Exception e) {
          System.debug(LoggingLevel.ERROR, 'Error removing duplicate assessments: ' + e.getMessage());
      }
  }

  /**
   * @description Comparator class for sorting assessments by creation date
   */
  private class AssessmentCreatedDateComparator implements System.Comparator<Assessments__c> {
      public Integer compare(Assessments__c a1, Assessments__c a2) {
          if (a1.CreatedDate == a2.CreatedDate) return 0;
          if (a1.CreatedDate > a2.CreatedDate) return -1;
          return 1;
      }
  }
}