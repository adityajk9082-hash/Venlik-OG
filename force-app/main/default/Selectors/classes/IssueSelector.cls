public with sharing class IssueSelector implements API {
  
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('IssueSelector').newInstance();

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
      'Issue_Status__c',
      'Issue_Type__c',
      'Comments__c',
      'Vendor_Account__c',
      'Vendor_Account__r.Name',
      'Vendor_Account__r.RecordType.Name',
      'Vendor_Account__r.RecordType.DeveloperName',
      'CreatedDate',
      'Insurance__c',
       'Description__c',
      'Agreement__c',
      'Agreement__r.ContractNumber',
      'Insurance__r.Name',
      'Assessment__r.Name',
      'Assessment__c',
      'Issue_category__c',
      'Corrective_Actions__c',
      'CreatedDate',
      'Deadline__c',
      'Date_Resolved__c',
      'Resolved_By__c',
      'Vendor_Account__r.Vendor_Request__r.First_Name__c',
      'Vendor_Account__r.Vendor_Request__r.Last_Name__c',
      'Vendor_Account__r.Vendor_Request__r.Email__c',
      'Vendor_Account__r.Vendor_Request__r.CreatedBy.Name',
      'Vendor_Account__r.Vendor_Request__r.CreatedBy.Email',
      'Name',
      'Subject__c',
      'Timeline_Tracker__c',
      'Timeline_Tracker__r.Stage__c',
      'Case__c',
      'Case__r.Id',
      'Case__r.CaseNumber',
      'Case__r.Subject',
      'Case__r.Status',
      'Case__r.Type',
      'Case__r.Subtype__c',
      'Case__r.CreatedDate',
      'Case__r.ClosedDate',
      'Case__r.Description',
      'Case__r.OwnerId',
      'Case__r.Owner.Name',
      'Case__r.AccountId',
      'Case__r.Origin',
      'OwnerId',
      'Owner.Name',
      '(SELECT Id, Subject FROM Tasks ORDER BY CreatedDate DESC)'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Issue__c';
  }

  public List<Issue__c> selectByVendorsClientAccount(
      Set<Id> ids,
      String filterClause,
      List<Object> filterValues,
      VenlinkDatabase.API db
  ) {
      if (ids == null || ids.isEmpty()) {
          return new List<Issue__c>();
      }

      System.debug('------ filterClause: ' + filterClause);

      String query = String.format(
          'SELECT {0} FROM {1} WHERE Vendor_Account__r.Client_Account__c IN :p0',
          new List<String>{ getFieldListString(), getSObjectName() }
      );

      if (filterClause != null && filterClause != '') {
        query += ' ' + filterClause;
      }

      query += ' ORDER BY Issue_Status__c ASC, CreatedDate ASC';

      System.debug('------ Final Query: ' + query);

      List<Object> filterObjects = new List<Object>{
          new Set<Id>(ids) 
      };
      filterObjects.addAll(filterValues); 

      return db.selectMultiple(query, filterObjects);
  }

  public List<Issue__c> selectIssueByAccountId(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Vendor_Account__c IN :p0 AND Issue_Status__c != \'Closed\' ORDER BY Issue_Status__c ASC, CreatedDate ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }


  public List<Issue__c> selectIssueByAgreementId(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Agreement__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Issue__c> selectIssueByInsuranceId(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Insurance__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

    public List<AggregateResult> selectAllIssues( 
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT Issue_Category__c category, Issue_Type__c type, COUNT(Id) total ' +
      'FROM {0} ' +
      'WHERE Vendor_Account__r.Client_Account__c IN :p0 ' +
      'GROUP BY Issue_Category__c, Issue_Type__c ' +
      'ORDER BY Issue_Category__c ASC, Issue_Type__c ASC',
      new List<String>{ getSObjectName() }
    );
    return (List<AggregateResult>) db.selectMultiple(query, new List<Object>{ ids });
  }


  public List<Issue__c> selectIssueByInsuranceIdOnInsuranceList(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Insurance__r.Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Issue__c> selectIssueByAssessmentId(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Assessment__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

   public List<Issue__c> selectById(
    Set<Id> issueId,
    VenlinkDatabase.API db
  ) {
    if (issueId == null || issueId.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, issueId);
  }

  public List<Issue__c> selectByTimelineTrackerIds(
    Set<Id> timelineTrackerIds,
    VenlinkDatabase.API db
  ) {
    if (timelineTrackerIds == null || timelineTrackerIds.isEmpty()) {
      return new List<Issue__c>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE Timeline_Tracker__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, timelineTrackerIds);
  }

  public List<AggregateResult> selectAllIssues(Set<Id> clientIds, Set<Id> parentVendorIds, VenlinkDatabase.API db) {
    String baseCondition;
    List<Object> params = new List<Object>{ clientIds };
    if (parentVendorIds != null && !parentVendorIds.isEmpty()) {
      params.add(parentVendorIds);
      baseCondition = '(Vendor_Account__r.Client_Account__c IN :p0 OR Vendor_Account__c IN :p1)';
    } else {
      baseCondition = 'Vendor_Account__r.Client_Account__c IN :p0';
    }
    String query = 'SELECT Issue_Category__c category, Issue_Type__c type, COUNT(Id) total '
      + 'FROM Issue__c '
      + 'WHERE ' + baseCondition + ' '
      + 'GROUP BY Issue_Category__c, Issue_Type__c '
      + 'ORDER BY Issue_Category__c ASC, Issue_Type__c ASC';
    return (List<AggregateResult>) db.selectMultiple(query, params);
  }

  public List<Issue__c> selectByVendorsClientAccountAndParent(
    Set<Id> clientIds,
    Set<Id> parentVendorIds,
    String filterClause,
    List<Object> filterValues,
    VenlinkDatabase.API db
  ) {
    if (clientIds == null || clientIds.isEmpty()) {
      return new List<Issue__c>();
    }
    String baseCondition;
    List<Object> allParams = new List<Object>{ new Set<Id>(clientIds) };
    allParams.addAll(filterValues);
    if (parentVendorIds != null && !parentVendorIds.isEmpty()) {
      Integer parentIdx = allParams.size();
      allParams.add(parentVendorIds);
      baseCondition = '(Vendor_Account__r.Client_Account__c IN :p0 OR Vendor_Account__c IN :p' + parentIdx + ')';
    } else {
      baseCondition = 'Vendor_Account__r.Client_Account__c IN :p0';
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE ' + baseCondition,
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    if (filterClause != null && filterClause != '') {
      query += ' ' + filterClause;
    }
    query += ' ORDER BY Issue_Status__c ASC, CreatedDate ASC';
    return db.selectMultiple(query, allParams);
  }

  public interface API {
    List<Issue__c> selectByVendorsClientAccount(
      Set<Id> ids,
      String filterClause,
      List<Object> filterValues,
      VenlinkDatabase.API db
    );
    List<AggregateResult> selectAllIssues(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
    List<AggregateResult> selectAllIssues(
      Set<Id> clientIds,
      Set<Id> parentVendorIds,
      VenlinkDatabase.API db
    );
    List<Issue__c> selectByVendorsClientAccountAndParent(
      Set<Id> clientIds,
      Set<Id> parentVendorIds,
      String filterClause,
      List<Object> filterValues,
      VenlinkDatabase.API db
    );
    List<Issue__c> selectIssueByAgreementId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
    List<Issue__c> selectIssueByAssessmentId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
    List<Issue__c> selectIssueByInsuranceId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );

    List<Issue__c> selectIssueByInsuranceIdOnInsuranceList(
      Set<Id> ids,
      VenlinkDatabase.API db
    );

    List<Issue__c> selectIssueByAccountId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
    
    List<Issue__c> selectById(
      Set<Id> issueId,
      VenlinkDatabase.API db
    );
    List<Issue__c> selectByTimelineTrackerIds(
      Set<Id> timelineTrackerIds,
      VenlinkDatabase.API db
    );
  }
}