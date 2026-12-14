/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_VendorRequestServiceImpl implements Cust_VendorRequestService.API {
  public List<VendorRequestListWrapper> getVendorRequestList(
    String customerId
  ) {
    List<Vendor_Request__c> vendorRequestList = VendorRequestSelector.newInstance()
      .selectByCustomer(
        new Set<Id>{ customerId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<VendorRequestListWrapper> wrapperList = new List<VendorRequestListWrapper>();
    Map<String, String> statusLabels = fetchStatusLabels();
    for (Vendor_Request__c vendorRequest : vendorRequestList) {
      wrapperList.add(
        new VendorRequestListWrapper(vendorRequest, statusLabels)
      );
    }
    return wrapperList;
  }

  public List<VendorRequestWrapper> getVendorRequestDetails(
    String vendorRequestId
  ) {
    List<Vendor_Request__c> vendorRequestList = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    Map<Id, List<Vendor_Request_Service__c>> vendorProductByAcctId = getVendorProductsByRequestId(
      vendorRequestList
    );

    Map<Id, List<Vendor_Request_Location__c>> vendorLocationByAcctId = getVendorLocationsByRequestId(
      vendorRequestList
    );

    Map<Id, List<ContentDocumentLink>> vendorDocumentsByAcctId = getVendorDocumentsByRequestId(
      vendorRequestList
    );
    List<VendorRequestWrapper> wrapperList = new List<VendorRequestWrapper>();
    Map<String, String> statusLabels = fetchStatusLabels();
    for (Vendor_Request__c vendorRequest : vendorRequestList) {
      wrapperList.add(
        new VendorRequestWrapper(
          vendorRequest,
          vendorProductByAcctId.get(vendorRequest.Id),
          vendorLocationByAcctId.get(vendorRequest.Id),
          vendorDocumentsByAcctId.get(vendorRequest.Id),
          statusLabels
        )
      );
    }
    return wrapperList;
  }

  public List<VendorListWrapper> getVendorRequestListForVendors(
    String customerId
  ) {
    List<Vendor_Request__c> vendorRequestList = VendorRequestSelector.newInstance()
      .selectByCustomerWithPendingStatus(
        new Set<Id>{ customerId },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    Map<Id, List<Vendor_Request_Service__c>> vendorProductByAcctId = getVendorProductsByRequestId(
      vendorRequestList
    );

    Map<Id, List<Vendor_Request_Location__c>> vendorLocationByAcctId = getVendorLocationsByRequestId(
      vendorRequestList
    );
    List<VendorListWrapper> wrapperList = new List<VendorListWrapper>();
    Map<String, String> statusLabels = fetchStatusLabels();
    for (Vendor_Request__c vendorRequest : vendorRequestList) {
      wrapperList.add(
        new VendorListWrapper(
          vendorRequest,
          statusLabels,
          vendorProductByAcctId.get(vendorRequest.Id),
          vendorLocationByAcctId.get(vendorRequest.Id)
        )
      );
    }
    return wrapperList;
  }

  private Map<Id, List<Vendor_Request_Service__c>> getVendorProductsByRequestId(
    List<Vendor_Request__c> vendors
  ) {
    Map<Id, List<Vendor_Request_Service__c>> venodrAcctsByVebdorId = new Map<Id, List<Vendor_Request_Service__c>>();

    Set<Id> vendorIds = new Set<Id>();
    for (Vendor_Request__c vendor : vendors) {
      vendorIds.add(vendor.Id);
    }

    List<Vendor_Request_Service__c> vendorAccounts = VendorRequestServiceSelector.newInstance()
      .selectByVendorRequestId(
        vendorIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Vendor_Request_Service__c vendor : vendorAccounts) {
      if (
        venodrAcctsByVebdorId.get(vendor.Vendor_Request__c) != null &&
        vendor.Vendor_Request__c != null
      ) {
        venodrAcctsByVebdorId.get(vendor.Vendor_Request__c).add(vendor);
      } else {
        venodrAcctsByVebdorId.put(
          vendor.Vendor_Request__c,
          new List<Vendor_Request_Service__c>{ vendor }
        );
      }
    }
    return venodrAcctsByVebdorId;
  }

  private Map<Id, List<Vendor_Request_Location__c>> getVendorLocationsByRequestId(
    List<Vendor_Request__c> vendors
  ) {
    Map<Id, List<Vendor_Request_Location__c>> venodrAcctsByVebdorId = new Map<Id, List<Vendor_Request_Location__c>>();

    Set<Id> vendorIds = new Set<Id>();
    for (Vendor_Request__c vendor : vendors) {
      vendorIds.add(vendor.Id);
    }

    List<Vendor_Request_Location__c> vendorAccounts = VendorRequestLocationSelector.newInstance()
      .selectByVendorRequestId(
        vendorIds,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    for (Vendor_Request_Location__c vendor : vendorAccounts) {
      if (
        venodrAcctsByVebdorId.get(vendor.Vendor_Request__c) != null &&
        vendor.Vendor_Request__c != null
      ) {
        venodrAcctsByVebdorId.get(vendor.Vendor_Request__c).add(vendor);
      } else {
        venodrAcctsByVebdorId.put(
          vendor.Vendor_Request__c,
          new List<Vendor_Request_Location__c>{ vendor }
        );
      }
    }
    return venodrAcctsByVebdorId;
  }

  private Map<Id, List<ContentDocumentLink>> getVendorDocumentsByRequestId(
    List<Vendor_Request__c> vendors
  ) {
    Map<Id, List<ContentDocumentLink>> venodrAcctsByVebdorId = new Map<Id, List<ContentDocumentLink>>();

    Set<Id> vendorIds = new Set<Id>();
    for (Vendor_Request__c vendor : vendors) {
      vendorIds.add(vendor.Id);
    }

    List<ContentDocumentLink> vendorDocuments = ContentDocumentLinkSelector.newInstance()
      .selectByParentId(vendorIds, VenlinkDatabase.getWithoutSharingInstance());
    for (ContentDocumentLink vendor : vendorDocuments) {
      if (
        venodrAcctsByVebdorId.get(vendor.LinkedEntityId) != null &&
        vendor.LinkedEntityId != null
      ) {
        venodrAcctsByVebdorId.get(vendor.LinkedEntityId).add(vendor);
      } else {
        venodrAcctsByVebdorId.put(
          vendor.LinkedEntityId,
          new List<ContentDocumentLink>{ vendor }
        );
      }
    }
    return venodrAcctsByVebdorId;
  }

  public List<VendorRequestWrapper> getVendorRequestForVendor(String vendorId) {
    Account vendorAccount = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];
    if (vendorAccount.Vendor_Request__c != null) {
      return getVendorRequestDetails(vendorAccount.Vendor_Request__c);
    }
    return null;
  }

  private static Map<String, String> fetchStatusLabels() {
    Map<String, String> statusLabels = new Map<String, String>();
    for (
      Schema.PicklistEntry entry : Vendor_Request__c.Request_Status__c.getDescribe()
        .getPicklistValues()
    ) {
      statusLabels.put(entry.getValue(), entry.getLabel());
    }
    return statusLabels;
  }

  public List<VendorRequestWrapper> saveVendorRequest(VendorRequestWrapper vendorRequest) {
    List<Vendor_Type__c> vendorTypeRecordList = VendorTypeSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequest.vendorType },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    Vendor_Request__c vendorRequestRecord = new Vendor_Request__c();
    vendorRequestRecord.Account_Name__c = vendorRequest.accountName;
    vendorRequestRecord.First_Name__c = vendorRequest.firstName;
    vendorRequestRecord.Last_Name__c = vendorRequest.lastName;
    vendorRequestRecord.Email__c = vendorRequest.email;
    vendorRequestRecord.Phone__c = vendorRequest.phone;
    vendorRequestRecord.Business_Case__c = vendorRequest.businessCase;
    vendorRequestRecord.Vendor_Type_Lkp__c = vendorRequest.vendorType;//related Vendor_Type__c record
    vendorRequestRecord.Answer_3__c = vendorRequest.hasAgreementOnFile;
    vendorRequestRecord.Has_W9_Pricing_Deposit_Slip__c = vendorRequest.hasW9PricingDepositSlip;
    // vendorRequestRecord.Answer_4__c = vendorRequest.answer4;
    if (!vendorTypeRecordList.isEmpty()) {
        Vendor_Type__c vendorTypeRecord = vendorTypeRecordList[0];
        vendorRequestRecord.Answer_1__c = vendorTypeRecord.Customer_Provides_Onboarding_Docs__c;
        vendorRequestRecord.Answer_2__c = vendorTypeRecord.Comprehensive_Due_Diligence_Required__c;
        vendorRequestRecord.Answer_4__c = vendorTypeRecord.Insurance_Verification_Required__c;
        // vendorRequestRecord.Vendor_Type_Text__c = vendorTypeRecord.Insurance_Verification_Required__c;
    }
    vendorRequestRecord.Service_Being_Provided__c = vendorRequest.serviceBeingProvided;
    vendorRequestRecord.Affiliate_Or_Related_Employees__c = vendorRequest.affiliateOrRelatedEmployees;
    vendorRequestRecord.Vendor_Affiliated_Or_Related__c = vendorRequest.vendorAffiliatedOrRelated;
    
    Boolean skipApproval = false; 

  if (!vendorTypeRecordList.isEmpty()) {

    Vendor_Type__c vendorTypeRecord = vendorTypeRecordList[0];
    skipApproval = vendorTypeRecord.Skip_Vendor_Request_Approval__c;
  } else {
    skipApproval = false;
  }
  if (skipApproval) {
  } else {
    vendorRequestRecord.Request_Status__c = 'Submitted'; //TODO: Get values from Service
    vendorRequestRecord.New_UI_Record__c = true;
  }

    if (!String.isBlank(vendorRequest.email) && vendorRequest.email.contains('@')) {
      String[] emailParts = vendorRequest.email.split('@');
      if (emailParts.size() == 2) {
          vendorRequestRecord.Domain__c = emailParts[1]; // <-- custom field for domain
      }
    }
    // temporary fix for the issue where the record is not getting saved
    User userRec = UserSelector.newInstance()
      .selectById(
        new Set<Id>{ UserInfo.getUserId() },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];
    vendorRequestRecord.Client_Account__c = userRec.AccountId;
    insert vendorRequestRecord;

  // Clone Timeline_Tracker__c records using TimelineTrackerService
    TimelineTrackerController.cloneTemplateRecords(vendorRequestRecord.Client_Account__c, vendorRequestRecord.Id);
    TimelineTrackerController.processTimelineTrackers(vendorRequestRecord.Id, new List<String>{TimelineTrackerConstants.SUBMIT_VENDOR_REQUEST}, new List<String>{TimelineTrackerConstants.APPROVE_VENDOR_REQUEST});

    // Create related Vendor_Request_Service__c records
    List<Vendor_Request_Service__c> vendorProducts = new List<Vendor_Request_Service__c>();
    for (Map<String, Object> product : vendorRequest.selectedVenlinkProducts) {
      Vendor_Request_Service__c vendorProduct = new Vendor_Request_Service__c();
      vendorProduct.Vendor_Request__c = vendorRequestRecord.Id;
      vendorProduct.Venlink_Product__c = (Id) product.get('id');
      vendorProducts.add(vendorProduct);
    }
    insert vendorProducts;

    // Create related Vendor_Request_Location__c records
    List<Vendor_Request_Location__c> vendorLocations = new List<Vendor_Request_Location__c>();
    for (Map<String, Object> location : vendorRequest.selectedLocations) {
      Vendor_Request_Location__c vendorLocation = new Vendor_Request_Location__c();
      vendorLocation.Vendor_Request__c = vendorRequestRecord.Id;
      vendorLocation.Vendor_Location__c = (Id) location.get('id');
      vendorLocations.add(vendorLocation);
    }
    insert vendorLocations;

    Set<Id> fileIds = new Set<Id>();
    for (VendorRequestWrapper.File file : vendorRequest.files) {
      fileIds.add(file.contentVersionId);
    }

    List<ContentVersion> contentVersions = [
      SELECT Id, Document_Type__c, ContentDocumentId
      FROM ContentVersion
      WHERE Id IN :fileIds
    ];
    Map<Id, String> fileTypeMap = new Map<Id, String>();
    for (VendorRequestWrapper.File file : vendorRequest.files) {
      fileTypeMap.put(file.contentVersionId, file.documentType);
    }

    for (ContentVersion cv : contentVersions) {
      if (fileTypeMap.containsKey(cv.Id)) {
        cv.Document_Type__c = fileTypeMap.get(cv.Id);
      }
    }
    update contentVersions;

    // Iterate over vendorRequest.files and create ContentDocumentLink records
    // List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    // Set<Id> documentIds = new Set<Id>();
    // for (VendorRequestWrapper.File file : vendorRequest.files) {
    //   ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
    //   contentDocumentLink.ContentDocumentId = (Id) file.documentId;
    //   documentIds.add((Id) file.documentId);
    //   contentDocumentLink.LinkedEntityId = vendorRequestRecord.Id;
    //   contentDocumentLink.ShareType = 'V';
    //   contentDocumentLink.Visibility = 'AllUsers';
    //   contentDocumentLinks.add(contentDocumentLink);
    // }
    // insert contentDocumentLinks;

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    Set<Id> documentIds = new Set<Id>();
    for (ContentVersion cv : contentVersions) {
      ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
      contentDocumentLink.ContentDocumentId = (Id) cv.ContentDocumentId;
      documentIds.add((Id) cv.ContentDocumentId);
      contentDocumentLink.LinkedEntityId = vendorRequestRecord.Id;
      contentDocumentLink.ShareType = 'V';
      contentDocumentLink.Visibility = 'AllUsers';
      contentDocumentLinks.add(contentDocumentLink);
    }
    insert contentDocumentLinks;
    Cust_NotificationService.newVendorRequestNotification(vendorRequestRecord.Id);
    List<Vendor_Request__c> vendorRequestList = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestRecord.Id },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    List<VendorRequestWrapper> responseWrapper = new List<VendorRequestWrapper>();
    for (Vendor_Request__c vendorRequestRecordList : vendorRequestList) {
      responseWrapper.add(
        new VendorRequestWrapper(
          vendorRequestRecordList,
          null,
          null,
          null,
          fetchStatusLabels()
        )
      );
    }

    if (skipApproval) {
        try {
            Id jobId = System.enqueueJob(new VendorRequestAutoApproveQueueable(vendorRequestRecord.Id));
        } catch (Exception ex) {
        }
    } else {
    }
    return responseWrapper;
  }


  public class VendorRequestAutoApproveQueueable implements Queueable, Database.AllowsCallouts {
    private Id vendorRequestId;
    public VendorRequestAutoApproveQueueable(Id vendorRequestId) {
        this.vendorRequestId = vendorRequestId;
    }
    public void execute(QueueableContext qc) {
        try {
            Cust_RequestHistoryCtrl.approveVendorRequest(vendorRequestId);
        } catch (Exception ex) {
        }
    }
}


  public Map<String, Object> deleteContentDocument(String contentDocumentId) {
    Map<String, Object> returnMap = new Map<String, Object>();
    try {
      ContentDocument contentDocu = new ContentDocument(Id = contentDocumentId);
      delete contentDocu;
      returnMap.put('ContentDocu', contentDocu);
    } catch (Exception e) {
      System.debug(e);
    }
    return returnMap;
  }

  

  public static final String GET_VENDOR_REQUEST_DOCUMENT_URL = '/services/vendorFile/getVendorFiles?vendorId={0}';



  public List<VendorDetailWrapper.Folder> getVendorRequestDocumentByVendorRequestId(String vendorRequestId) {

    // Verify the vendor exists by querying the Account object
    Vendor_Request__c vendorRequest = VendorRequestSelector.newInstance()
      .selectById(
        new Set<Id>{ vendorRequestId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];

    // Construct the API URL
    String url = String.format(

        GET_VENDOR_REQUEST_DOCUMENT_URL,
        new List<String>{ EncodingUtil.urlEncode ( 'vendor_request/'+ vendorRequest.Name ,  'UTF-8')}
    );
    System.debug('### API URL: ' + url);

    // Call the external API
    String response = AWSAPIService.getAPICall(url);
    System.debug('### API Response: ' + response);

    // Parse the response
    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
    List<Object> data = (List<Object>) responseMap.get('data');
    System.debug('### Data: ' + data);
    List<VendorDetailWrapper.Folder> folders = new List<VendorDetailWrapper.Folder>();
    for (Object folderDataObj : data) {
        Map<String, Object> folderData = (Map<String, Object>) folderDataObj;
        VendorDetailWrapper.Folder folder = new VendorDetailWrapper.Folder();
        folder.folderName = (String) folderData.get('folderName');
        List<Object> files = (List<Object>) folderData.get('files');
      for (Object fileDataObj : files) {
        Map<String, Object> fileData = (Map<String, Object>) fileDataObj;
        VendorDetailWrapper.File file = new VendorDetailWrapper.File();

        String fullFileName = (String) fileData.get('fileName');
        
        List<String> pathParts = fullFileName.split('/');
        if (pathParts.size() > 0) {
            file.fileName =  pathParts[pathParts.size() - 1];
        } else {
            file.fileName = fullFileName; 
        }

        file.key = (String) fileData.get('key');
         file.lastModified = (String) fileData.get('lastModified');
        // Format lastModified to "M/d/yyyy, h:mm a"
       if (file.lastModified != null) {
      try {
        DateTime dt = DateTime.valueOfGmt(file.lastModified.replace('T', ' ').replace('Z', ''));
        file.lastModifiedFormatted = dt.format('yyyy-MM-dd hh:mm a');
        } catch (Exception e) {
        file.lastModifiedFormatted = file.lastModified;
        }
      }

        file.keyWrapper = new VendorDetailWrapper.KeyWrapper((String) fileData.get('key'));

        folder.files.add(file);
      }
      folders.add(folder);
    }
    return folders;
  }

public List<VendorDetailWrapper.Folder> getVendorRequestDocumentsByUserSession(String userTempFolder) {
    String url = String.format(
        GET_VENDOR_REQUEST_DOCUMENT_URL,
        new List<String>{ EncodingUtil.urlEncode(userTempFolder, 'UTF-8') }
    );

    String response = AWSAPIService.getAPICall(url);

    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
    List<Object> data = (List<Object>) responseMap.get('data');

    List<VendorDetailWrapper.Folder> folders = new List<VendorDetailWrapper.Folder>();

    for (Object folderDataObj : data) {
        Map<String, Object> folderData = (Map<String, Object>) folderDataObj;
        List<Object> files = (List<Object>) folderData.get('files');

        if (files.isEmpty()) {
            continue;
        }

        VendorDetailWrapper.Folder folder = new VendorDetailWrapper.Folder();
        folder.folderName = (String) folderData.get('folderName'); // Top-level folder name
        folder.files = new List<VendorDetailWrapper.File>();

        for (Object fileDataObj : files) {
            Map<String, Object> fileData = (Map<String, Object>) fileDataObj;
            VendorDetailWrapper.File file = new VendorDetailWrapper.File();

            String fullFileName = (String) fileData.get('fileName');
            file.fileName = fullFileName.contains('/') ? fullFileName.substringAfterLast('/') : fullFileName;

            file.key = (String) fileData.get('key');
             file.lastModified = (String) fileData.get('lastModified');
        // Format lastModified to "M/d/yyyy, h:mm a"
            if (file.lastModified != null) {
        try {
          DateTime dt = DateTime.valueOfGmt(file.lastModified.replace('T', ' ').replace('Z', ''));
          file.lastModifiedFormatted = dt.format('yyyy-MM-dd hh:mm a');
          } catch (Exception e) {
          file.lastModifiedFormatted = file.lastModified;
          }
        }
            file.keyWrapper = new VendorDetailWrapper.KeyWrapper(file.key);

            // ✅ Extract folderName from the key itself
            List<String> keyParts = file.key.split('/');
            if (keyParts.size() > 3) {
                file.folderName = keyParts[3];
            }

            folder.files.add(file);
        }

        folders.add(folder);
    }

    return folders;
}




   public List<VendorDetailWrapper.Folder> getVendorRequestAgreementDocumentsByUserSession(String userTempFolder) {
  
    // Construct the API URL
    String url = String.format(

        GET_VENDOR_REQUEST_DOCUMENT_URL,
        new List<String>{ EncodingUtil.urlEncode ( userTempFolder ,  'UTF-8')}
    );

    // Call the external API
    String response = AWSAPIService.getAPICall(url);

    // Parse the response
    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
    List<Object> data = (List<Object>) responseMap.get('data');
    List<VendorDetailWrapper.Folder> folders = new List<VendorDetailWrapper.Folder>();
    for (Object folderDataObj : data) {
        Map<String, Object> folderData = (Map<String, Object>) folderDataObj;
        String folderName = (String) folderData.get('folderName');
        VendorDetailWrapper.Folder folder = new VendorDetailWrapper.Folder();
        folder.folderName = folderName;
        List<Object> files = (List<Object>) folderData.get('files');
      for (Object fileDataObj : files) {
        Map<String, Object> fileData = (Map<String, Object>) fileDataObj;
        VendorDetailWrapper.File file = new VendorDetailWrapper.File();

        String fullFileName = (String) fileData.get('fileName');
        
        List<String> pathParts = fullFileName.split('/');
        if (pathParts.size() > 0) {
            file.fileName =  pathParts[pathParts.size() - 1];
        } else {
            file.fileName = fullFileName; 
        }

        file.key = (String) fileData.get('key');
         file.lastModified = (String) fileData.get('lastModified');
        // Format lastModified to "M/d/yyyy, h:mm a"
                if (file.lastModified != null) {
            try {
                DateTime dt = DateTime.valueOfGmt(file.lastModified.replace('T', ' ').replace('Z', ''));
                file.lastModifiedFormatted = dt.format('yyyy-MM-dd hh:mm a');
            } catch (Exception e) {
                file.lastModifiedFormatted = file.lastModified;
            }
        }

        file.keyWrapper = new VendorDetailWrapper.KeyWrapper((String) fileData.get('key'));

        folder.files.add(file);
      }
      folders.add(folder);
    }
    return folders;
  }

  // public static List<VendorRequestWrapper.VendorWrapper> checkDuplicateVendorName(VendorRequestWrapper vendorRequest) {
  //   List<VendorRequestWrapper.VendorWrapper> matchingVendors = new List<VendorRequestWrapper.VendorWrapper>();

  //   if (vendorRequest == null || String.isBlank(vendorRequest.accountName)) {
  //       throw new CustomAuraHandledException('Account name cannot be blank.');
  //   }

  //   // Normalize input
  //   String inputName = vendorRequest.accountName.trim();
  //   String inputNameLower = inputName.toLowerCase();

  //   // Get current user and their account
  //   List<User> userList = UserSelector.newInstance()
  //       .selectById(new Set<Id>{ UserInfo.getUserId() }, VenlinkDatabase.getWithoutSharingInstance());

  //   if (userList.isEmpty()) return matchingVendors;

  //   User userRecord = userList[0];
  //   Id clientAccountId = userRecord.AccountId;

  //       List<Account> accounts = AccountSelector.newInstance()
  //       .selectAccountsWithPrimaryContacts(
  //           new Set<Id>{ clientAccountId },
  //           VenlinkDatabase.getWithoutSharingInstance()
  //       );

  //   // Deduplicated map by vendorName (case-insensitive)
  //   Map<String, VendorRequestWrapper.VendorWrapper> uniqueVendorsMap = new Map<String, VendorRequestWrapper.VendorWrapper>();

  //   // Process Accounts
  //   for (Account acc : accounts) {
  //       if (String.isNotBlank(acc.Name)) {
  //           String nameKey = acc.Name.trim().toLowerCase();
  //           if (!uniqueVendorsMap.containsKey(nameKey)) {
  //               VendorRequestWrapper.VendorWrapper vw = new VendorRequestWrapper.VendorWrapper();
  //               vw.vendorName = acc.Name;
  //               vw.vendorId = acc.Id;
  //               if (acc.Contacts != null && !acc.Contacts.isEmpty()) {
  //                   Contact primaryContact = acc.Contacts[0];
  //                   vw.vendorEmail = primaryContact.Email;
  //                   vw.vendorContactId = primaryContact.Id; // ✅ Set contact ID
  //               }

  //               uniqueVendorsMap.put(nameKey, vw);
  //           }
  //       }
  //   }

  //   // Get vendor requests and accounts for the client
  //   List<Vendor_Request__c> vendorRequestList = VendorRequestSelector.newInstance()
  //       .selectByCustomer(new Set<Id>{ clientAccountId }, VenlinkDatabase.getWithoutSharingInstance());

  //        for (Vendor_Request__c vr : vendorRequestList) {
  //       if (String.isNotBlank(vr.Account_Name__c)) {
  //           String nameKey = vr.Account_Name__c.trim().toLowerCase();
  //           if (!uniqueVendorsMap.containsKey(nameKey)) {
  //               VendorRequestWrapper.VendorWrapper vw = new VendorRequestWrapper.VendorWrapper();
  //               vw.vendorName = vr.Account_Name__c;
  //               vw.vendorId = vr.Id;
  //               vw.vendorEmail = vr.Email__c; // Assuming Email__c is the email field
  //               uniqueVendorsMap.put(nameKey, vw);
  //           }
  //       }
  //   }

  //   // Now filter out vendors that match based on name or email
  //   String soundexInput = Utility.getSoundex(inputName);

  //   for (VendorRequestWrapper.VendorWrapper vw : uniqueVendorsMap.values()) {
  //       String existingName = vw.vendorName != null ? vw.vendorName.trim() : '';
  //       String existingNameLower = existingName.toLowerCase();

  //       // Levenshtein similarity score
  //       Decimal similarityScore = Utility.getSimilarityScore(inputNameLower, existingNameLower);
  //       Boolean isHighSimilarity = similarityScore >= 60;

  //       // Soundex match
  //       String soundexExisting = Utility.getSoundex(existingName);
  //       Boolean isPhoneticMatch = soundexInput == soundexExisting;

  //       // Partial match flexible (token-based matching)
  //       Boolean isPartialMatch = Utility.isPartialMatchFlexible(inputName, existingName);

  //       // Email domain match
  //       Boolean isEmailMatch = false;
  //       if (!String.isBlank(vendorRequest.email) && !String.isBlank(vw.vendorEmail)) {
  //           String inputEmail = vendorRequest.email.trim().toLowerCase();
  //           String existingEmail = vw.vendorEmail.trim().toLowerCase();

  //           if (inputEmail == existingEmail) {
  //               isEmailMatch = true;
  //           }
  //           else {
  //               String[] inputParts = inputEmail.split('@');
  //               String[] existingParts = existingEmail.split('@');

  //               if (inputParts.size() == 2 && existingParts.size() == 2) {
  //                   String inputDomain = inputParts[1];
  //                   String existingDomain = existingParts[1];
  //                   if (inputDomain == existingDomain) {
  //                       isEmailMatch = true;
  //                   }
  //               }
  //           }
  //       }

  //       // Add to final list if similarity, phonetic, partial, or email domain matches
  //       if (isHighSimilarity || isPhoneticMatch || isPartialMatch || isEmailMatch) {
  //           matchingVendors.add(vw);
  //       }
  //   }

  //   return matchingVendors;
  // }


    public static List<VendorRequestWrapper.VendorWrapper> checkDuplicateVendorName(VendorRequestWrapper vendorRequest) {
        List<VendorRequestWrapper.VendorWrapper> matchingVendors = new List<VendorRequestWrapper.VendorWrapper>();

        if (vendorRequest == null || String.isBlank(vendorRequest.accountName)) {
            throw new CustomAuraHandledException('Account name cannot be blank.');
        }

        // Normalize input
        String inputName = vendorRequest.accountName.trim();
        String inputNameLower = inputName.toLowerCase();

        // Get current user and their account
        List<User> userList = UserSelector.newInstance()
            .selectById(new Set<Id>{ UserInfo.getUserId() }, VenlinkDatabase.getWithoutSharingInstance());

        if (userList.isEmpty()) return matchingVendors;

        User userRecord = userList[0];
        Id clientAccountId = userRecord.AccountId;

        List<Account> accounts;
        try {
            accounts = AccountSelector.newInstance()
                .selectAccountsWithPrimaryContacts(
                    new Set<Id>{ clientAccountId },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
        } catch (Exception e) {
            System.debug('Error fetching accounts: ' + e.getMessage());
            throw new CustomAuraHandledException('Unable to check for duplicates due to system constraints. Please try again or contact support.');
        }

        // Early exit if too many records to prevent governor limits
        if (accounts.size() > 5000) {
            throw new CustomAuraHandledException('Too many vendor records to process duplicate check efficiently. Please contact administrator.');
        }

        // Deduplicated map by vendorName (case-insensitive)
        Map<String, VendorRequestWrapper.VendorWrapper> uniqueVendorsMap = new Map<String, VendorRequestWrapper.VendorWrapper>();

        // Process Accounts with limit check
        Integer accountCount = 0;
        for (Account acc : accounts) {
            accountCount++;
            // Safety limit to prevent CPU timeout
            if (accountCount > 3000) {
                System.debug('Account processing limit reached at: ' + accountCount);
                break;
            }
            
            if (String.isNotBlank(acc.Name)) {
                String nameKey = acc.Name.trim().toLowerCase();
                if (!uniqueVendorsMap.containsKey(nameKey)) {
                    VendorRequestWrapper.VendorWrapper vw = new VendorRequestWrapper.VendorWrapper();
                    vw.vendorName = acc.Name;
                    vw.vendorId = acc.Id;
                    if (acc.Contacts != null && !acc.Contacts.isEmpty()) {
                        Contact primaryContact = acc.Contacts[0];
                        vw.vendorEmail = primaryContact.Email;
                        vw.vendorContactId = primaryContact.Id;
                    }
                    uniqueVendorsMap.put(nameKey, vw);
                }
            }
        }

        // Get vendor requests and accounts for the client
        List<Vendor_Request__c> vendorRequestList;
        try {
            vendorRequestList = VendorRequestSelector.newInstance()
                .selectByCustomer(new Set<Id>{ clientAccountId }, VenlinkDatabase.getWithoutSharingInstance());
        } catch (Exception e) {
            System.debug('Error fetching vendor requests: ' + e.getMessage());
            // Continue with just account data if vendor requests fail
            vendorRequestList = new List<Vendor_Request__c>();
        }

        // Process vendor requests with limit check
        Integer vendorRequestCount = 0;
        for (Vendor_Request__c vr : vendorRequestList) {
            vendorRequestCount++;
            // Safety limit to prevent CPU timeout
            if (vendorRequestCount > 2000) {
                System.debug('Vendor request processing limit reached at: ' + vendorRequestCount);
                break;
            }
            
            if (String.isNotBlank(vr.Account_Name__c)) {
                String nameKey = vr.Account_Name__c.trim().toLowerCase();
                if (!uniqueVendorsMap.containsKey(nameKey)) {
                    VendorRequestWrapper.VendorWrapper vw = new VendorRequestWrapper.VendorWrapper();
                    vw.vendorName = vr.Account_Name__c;
                    vw.vendorId = vr.Id;
                    vw.vendorEmail = vr.Email__c;
                    uniqueVendorsMap.put(nameKey, vw);
                }
            }
        }

        // Now filter out vendors that match based on name or email
        String soundexInput;
        try {
            soundexInput = Utility.getSoundex(inputName);
        } catch (Exception e) {
            System.debug('Error calculating soundex: ' + e.getMessage());
            soundexInput = '';
        }

        // Process matching with CPU limit protection
        Integer matchingCount = 0;
        for (VendorRequestWrapper.VendorWrapper vw : uniqueVendorsMap.values()) {
            matchingCount++;
            // Prevent CPU timeout by limiting processing
            if (matchingCount > 1000) {
                System.debug('Matching processing limit reached. Returning partial results.');
                break;
            }

            try {
                String existingName = vw.vendorName != null ? vw.vendorName.trim() : '';
                String existingNameLower = existingName.toLowerCase();

                // Levenshtein similarity score
                Decimal similarityScore = Utility.getSimilarityScore(inputNameLower, existingNameLower);

                // Threshold adjusted — 70 is usually a safe balance
                Boolean isHighSimilarity = similarityScore >= 70;

                // Soundex match
                String soundexExisting = Utility.getSoundex(existingName);
                Boolean isPhoneticMatch = soundexInput == soundexExisting;

                // Partial match flexible (token-based matching)
                Boolean isPartialMatch = Utility.isPartialMatchFlexible(inputName, existingName);

                // Email domain match
                Boolean isEmailMatch = false;
                if (!String.isBlank(vendorRequest.email) && !String.isBlank(vw.vendorEmail)) {
                    String inputEmail = vendorRequest.email.trim().toLowerCase();
                    String existingEmail = vw.vendorEmail.trim().toLowerCase();

                    if (inputEmail == existingEmail) {
                        isEmailMatch = true;
                    } else {
                        String[] inputParts = inputEmail.split('@');
                        String[] existingParts = existingEmail.split('@');

                        if (inputParts.size() == 2 && existingParts.size() == 2) {
                            String inputDomain = inputParts[1];
                            String existingDomain = existingParts[1];
                            if (inputDomain == existingDomain) {
                                isEmailMatch = true;
                            }
                        }
                    }
                }

                // Add to final list if similarity, phonetic, partial, or email domain matches
                if (isHighSimilarity || isPhoneticMatch || isPartialMatch || isEmailMatch) {
                    System.debug('🔎 Duplicate match found: ' + existingName +
                                 ' | Score=' + similarityScore +
                                 ' | Phonetic=' + isPhoneticMatch +
                                 ' | Partial=' + isPartialMatch +
                                 ' | Email=' + isEmailMatch);
                    matchingVendors.add(vw);
                }
            } catch (Exception e) {
                // Log error but continue processing other records
                System.debug('Error processing vendor match for: ' + vw.vendorName + ' - ' + e.getMessage());
                continue;
            }
        }
        return matchingVendors;
    }

}