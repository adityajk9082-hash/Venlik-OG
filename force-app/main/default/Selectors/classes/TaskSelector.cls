/**
 * @description       : Selector class for Action Items (Tasks).
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-16-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class TaskSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('TaskSelector').newInstance();
 
      return Instance;
    }
    set;
  }
 
  public static API newInstance() {
    return Instance;
  }
 
  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'WhatId',
      'What.Name',
      'CreatedBy.FirstName',
      'CreatedBy.LastName',
      'What.Email',
      'CompletedDateTime',
      'CreatedDate',
      'Status',
      'AccountId',
      'Account.Account_Status__c',
      'Account.Registration_Status__c',
      'Account.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c',
      'Account.Vendor_Type__r.Health_Safety_Verification_Required__c',
      'Account.Vendor_Type__r.Cyber_Security_Verification_Required__c',
      'Account.ParentId',
      'Account.RecordType.DeveloperName',
      'Account.Answer_1__c',
      'CreatedBy.Name',
      'CreatedBy.Email',
      'ActivityDate',
      'Owner.Name',
      'Account.Vendor_ID__c',
      'Onboarding_Stage__c',
      'Requester_Email__c',
      'Requester_Name__c',
      'Id',
      'Completed_On__c',
      'Completed_By__c',
      'Completed_By__r.Name',
      'Completed_By__r.FirstName',
      'Completed_By__r.LastName',
      'Subject',
      'TaskSubtype',
      'Description',
      'ActivityDate',
      'Account.Name',
      'OwnerId',
      'Owner.Name',
      'Who.Name',
      'Timeline_Tracker__c',
      'Priority',
      'Is_Support_Auto_Task__c',
      'Issue__c',
       'Issue__r.Issue_Category__c',
      'Issue__r.Issue_Type__c',
      'Issue__r.Subject__c',
      'Issue__r.Timeline_Tracker__r.Responsible_Party__c',
      'Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c',
      'Timeline_Tracker__r.Responsible_Party__c',
      'Type'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }
 
  public String getSObjectName() {
    return 'Task';
  }
 
  public List<Task> selectOpenTaskByWhatId(
    Set<Id> whatIds,
    VenlinkDatabase.API db
  ) {
    if (whatIds == null || whatIds.isEmpty()) {
      return new List<Task>();
    }
 
    String query = String.format(
      'SELECT {0} ' + 'FROM {1}  Where WhatId IN:p0 AND isClosed = false ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, whatIds);
  }
 
  public List<Task> selectById(
    Set<Id> taskIds,
    VenlinkDatabase.API db
  ) {
    if (taskIds == null || taskIds.isEmpty()) {
      return new List<Task>();
    }
 
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, taskIds);
  }
 
  public List<Task> selectOpenTaskByWhatIdAndType(
    Set<Id> whatIds,
    Set<String> taskTypes,
    VenlinkDatabase.API db
  ) {
    if (whatIds == null || whatIds.isEmpty()) {
      return new List<Task>();
    }
 
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1}  Where WhatId IN:p0 AND Type IN:p1 AND isClosed = false ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, new List<Object>{ whatIds, taskTypes });
  }
 
  public List<Task> getAllTasks(String vendorId, VenlinkDatabase.API db) {
    Id currentUserId = UserInfo.getUserId();
 
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1} WHERE  AccountId =: p0 AND TaskSubtype != \'Email\' AND Type = \'Onboarding\' ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, vendorId);
  }
 
  public List<Task> selectOpenTask(
    Set<Id> queueAndUserIdsToInclud,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1}  Where isClosed = false AND OwnerId IN:p0  order by CreatedDate desc',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, queueAndUserIdsToInclud);
  }
   public List<Task> selectCompletedTask(
    Set<Id> taskIds,
    String clientId,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1}  Where Id NOT IN:p0 AND Account.Client_Account__c =:p1 AND Onboarding_Stage__c != null AND Status = \'Completed\' order by CreatedDate desc',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, new List<Object>{ taskIds, clientId });
  }
 
  public List<Task> selectAllTask(
    Set<Id> queueAndUserIdsToInclud,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1}  Where isClosed = true AND OwnerId IN:p0 AND Subject LIKE \'%Email:%\' order by CreatedDate desc',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, queueAndUserIdsToInclud);
  }

  public List<Task> selectAllTaskForVendorDetailActionItems(
    Set<Id> queueAndUserIdsToInclud,
    Set<Id> recordId,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1}  Where OwnerId IN:p0 AND Status = \'Not Started\' AND AccountId IN:p1 order by ActivityDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ queueAndUserIdsToInclud, recordId });
  }
  public List<Task> selectByTimelineTrackerIds(
    Set<Id> timelineTrackerIds,
    VenlinkDatabase.API db
  ) {
    if (timelineTrackerIds == null || timelineTrackerIds.isEmpty()) {
      return new List<Task>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Timeline_Tracker__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, timelineTrackerIds);
  }

  public List<Task> selectTasksByWhatId(
    String whatId,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(whatId)) {
      return new List<Task>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE WhatId = :p0 AND Status = \'Not Started\' ORDER BY ActivityDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, whatId);
  }

    public List<Task> selectOpenedTasksByOwnerId(
    Set<Id> ownerIds,
    VenlinkDatabase.API db
  ) {
    if (ownerIds == null || ownerIds.isEmpty()) {
      return new List<Task>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE OwnerId = :p0 AND Status = \'Not Started\' ORDER BY ActivityDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ownerIds);
  }

  public List<Task> selectByWhatIdAndSubject(
    Id whatId,
    String subject,
    VenlinkDatabase.API db
  ) {
    if (whatId == null || String.isBlank(subject)) {
      return new List<Task>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE WhatId = :p0 AND Subject = :p1 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Object>{ whatId, subject });
  }

  public List<Task> selectTasksRelatedToIssues(
    Set<Id> issueIds,
    VenlinkDatabase.API db
  ) {
    if (issueIds == null || issueIds.isEmpty()) {
      return new List<Task>();
    }

    List<Task> allRelatedTasks = new List<Task>();
   
    try {
      // Query tasks where Issue__c field matches Issue IDs (direct relationship)
      String issueFieldQuery = String.format(
        'SELECT {0} FROM {1} WHERE Issue__c IN :p0 ORDER BY CreatedDate DESC',
        new List<String>{ getFieldListString(), getSObjectName() }
      );
     
      List<Task> issueFieldTasks = db.selectMultiple(issueFieldQuery, issueIds);
      System.debug('Found ' + issueFieldTasks.size() + ' tasks using Issue__c field');
      allRelatedTasks.addAll(issueFieldTasks);

      // Optional: Also query tasks where WhatId matches Issue IDs (for backward compatibility)
      String whatIdQuery = String.format(
        'SELECT {0} FROM {1} WHERE WhatId IN :p0 ORDER BY CreatedDate DESC',
        new List<String>{ getFieldListString(), getSObjectName() }
      );
     
      List<Task> whatIdTasks = db.selectMultiple(whatIdQuery, issueIds);
      System.debug('Found ' + whatIdTasks.size() + ' tasks using WhatId field');
     
      // Avoid duplicates - only add tasks not already found by Issue__c field
      Set<Id> existingTaskIds = new Set<Id>();
      for (Task t : allRelatedTasks) {
        existingTaskIds.add(t.Id);
      }
     
      for (Task t : whatIdTasks) {
        if (!existingTaskIds.contains(t.Id)) {
          allRelatedTasks.add(t);
        }
      }
    } catch (Exception e) {
      System.debug('Task query failed: ' + e.getMessage());
    }
    System.debug('Total tasks found related to issues: ' + allRelatedTasks.size());
    return allRelatedTasks;
  } 
   public interface API {
    List<Task> selectOpenTaskByWhatId(Set<Id> whatIds, VenlinkDatabase.API db);
    List<Task> selectOpenTaskByWhatIdAndType(
      Set<Id> whatIds,
      Set<String> taskTypes,
      VenlinkDatabase.API db
    );
    List<Task> selectById(
      Set<Id> taskIds,
      VenlinkDatabase.API db
    );
    List<Task> selectOpenTask(
      Set<Id> queueAndUserIdsToInclud,
      VenlinkDatabase.API db
    );
    List<Task> selectAllTask(
      Set<Id> queueAndUserIdsToInclud,
      VenlinkDatabase.API db
    );
    List<Task> getAllTasks(String vendorId, VenlinkDatabase.API db);
    List<Task> selectCompletedTask(
      Set<Id> taskIds,
      String clientId,
      VenlinkDatabase.API db
    );
    List<Task> selectTasksByWhatId(
      String whatId,
      VenlinkDatabase.API db
    );
    List<Task> selectAllTaskForVendorDetailActionItems(
      Set<Id> queueAndUserIdsToInclud,
      Set<Id> recordId,
      VenlinkDatabase.API db
    );

    List<Task> selectByTimelineTrackerIds(
      Set<Id> timelineTrackerIds,
      VenlinkDatabase.API db
    );
    List<Task> selectByWhatIdAndSubject(
      Id whatId,
      String subject,
      VenlinkDatabase.API db
    );
    List<Task> selectTasksRelatedToIssues(
      Set<Id> issueIds,
      VenlinkDatabase.API db
    );
    List<Task> selectOpenedTasksByOwnerId(
      Set<Id> whatIds,
      VenlinkDatabase.API db
    );
  }
}