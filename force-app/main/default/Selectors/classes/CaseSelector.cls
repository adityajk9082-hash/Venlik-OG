/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class CaseSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('CaseSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'Id',
      'CaseNumber',
      'Type',
      'Status',
      'CaseNumber',
      'Account.Name',
      'Contact.Name',
      'Contact.Email',
      'CreatedDate',
      'Priority',
      'Subject',
      'Description',
      'ClosedDate',
      'Corrective_Actions__c',
      'Comments',
      'ContactId',
       'Origin',
      'Reason',
      'LastModifiedDate',
      'SlaStartDate',
      'Language',
      'SuppliedName',
      'SuppliedEmail',
      'SuppliedPhone',
      'SuppliedCompany',
      'AccountId',
      'Account.Id',
      'Contact.Id',
      'Contact.Phone',
      'OwnerId',
      'CreatedById',
      'CreatedBy.Name',
      'LastModifiedById',
       'Timeline_Tracker__r.Name',
      'LastModifiedBy.Name',
      'ParentId',
      'BusinessHoursId',
      'AssetId',
      'ProductId',
      'EntitlementId',
      'ServiceContractId',
      'SourceId',
      'AccountId',
      'Timeline_Tracker__c',
      'Subtype__c',
      'ParentId',
      'OwnerId',
      'Owner.Name',
        'State_Registration__c',
      'Inquiries_Validation_and_Check_of_Ref__c',
      'BBB_Inquiry__c',
      'Reminder_Date__c',
      'Licensing__c',
      'OFAC_Sanctions__c',
      'Whois_Search__c',
      'Transportation__c',
      'Boolean_Searches__c',
      'Action_Item__c',
      'Reminder_Stage__c',
      'Client_Account_Name__c',
      'Contact_Name__c',
      'Account_Name__c'
    
      
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Case';
  }

  public List<Case> selectByVendorCasesWithSearchString(
    Set<Id> ids,
    String searchStr,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Case.AccountId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

   public List<Case> selectById(
    Set<Id> caseIds,
    VenlinkDatabase.API db
  ) {
    if (caseIds == null || caseIds.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, caseIds);
  }

  public List<Case> selectByTimelineTrackerId(
    Set<String> timelineTrackerIds,
    VenlinkDatabase.API db
  ) {
    if (timelineTrackerIds == null || timelineTrackerIds.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Timeline_Tracker__c IN :p0 Order by CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, timelineTrackerIds);
  }


  public List<Case> selectOnboardingInProgressParentCasesByAccountId(Set<Id> accountIds, VenlinkDatabase.API db) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE AccountId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accountIds);
  }

  public List<Case> selectByAccountIdsAndSubtype(
    Set<Id> accountIds,
    String subtype,
    VenlinkDatabase.API db
  ) {
    if (accountIds == null || accountIds.isEmpty() || String.isBlank(subtype)) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE AccountId IN :p0 AND Subtype__c = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ accountIds, subtype });
  }

    public List<Case> selectByAccountId(
    Id accountId,
    VenlinkDatabase.API db
  ) {
    if (accountId == null) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE AccountId = :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accountId);
  }

  public List<Case> selectBySearchTerm(
    String searchTerm,
    Id excludeCaseId,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(searchTerm)) {
      return new List<Case>();
    }

    String searchPattern = '%' + searchTerm + '%';
    String query = String.format(
      'SELECT {0} FROM {1} WHERE (Subject LIKE :p0 OR CaseNumber LIKE :p0) AND Id != :p1 AND Status != :p2 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ searchPattern, excludeCaseId, 'Closed' });
  }

  public List<Case> selectByIdWithAllFields(
    Set<Id> caseIds,
    VenlinkDatabase.API db
  ) {
    if (caseIds == null || caseIds.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE Id IN :p0 FOR UPDATE',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, caseIds);
  }

  public List<Case> selectByIdForMergeCheck(
    Set<Id> caseIds,
    VenlinkDatabase.API db
  ) {
    if (caseIds == null || caseIds.isEmpty()) {
      return new List<Case>();
    }

    String query = String.format(
      'SELECT Id, CaseNumber, Status, ParentId FROM {0} WHERE Id IN :p0',
      new List<String>{ getSObjectName() }
    );

    return db.selectMultiple(query, caseIds);
  }


  public interface API {
    List<Case> selectByVendorCasesWithSearchString(
      Set<Id> ids,
      String searchStr,
      VenlinkDatabase.API db
    );
    List<Case> selectById(
      Set<Id> caseIds,
      VenlinkDatabase.API db
    );

    List<Case> selectByTimelineTrackerId(
      Set<String> timelineTrackerIds,
      VenlinkDatabase.API db
    );

    List<Case> selectOnboardingInProgressParentCasesByAccountId(Set<Id> accountIds, VenlinkDatabase.API db);
    List<Case> selectByAccountIdsAndSubtype(Set<Id> accountIds, String subtype, VenlinkDatabase.API db);
    List<Case> selectByAccountId(Id accountId, VenlinkDatabase.API db);
    List<Case> selectBySearchTerm(String searchTerm, Id excludeCaseId, VenlinkDatabase.API db);
    List<Case> selectByIdWithAllFields(Set<Id> caseIds, VenlinkDatabase.API db);
    List<Case> selectByIdForMergeCheck(Set<Id> caseIds, VenlinkDatabase.API db);
  }
}