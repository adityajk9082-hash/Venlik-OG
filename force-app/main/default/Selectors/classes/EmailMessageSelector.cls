public with sharing class EmailMessageSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('EmailMessageSelector').newInstance();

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
      'FromAddress',
      'ToAddress',
      'Subject',
      'TextBody',
      'HtmlBody',
      'CreatedDate',
      'RelatedToId',
      'ParentId',
      'Timeline_Tracker__c',
      'Issue__c',
      'Incoming'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'EmailMessage';
  }

  public List<EmailMessage> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids == null || ids.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<EmailMessage> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE RelatedToId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<EmailMessage> selectByCaseId(Set<Id> caseIds, VenlinkDatabase.API db) {
    if (caseIds == null || caseIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE ParentId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, caseIds);
  }

  public List<EmailMessage> selectByCaseIds(
    Set<Id> caseIds,
    VenlinkDatabase.API db
  ) {
    if (caseIds == null || caseIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE ParentId IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, caseIds);
  }

  public List<EmailMessage> selectByTimelineTrackerIds(
    Set<Id> timelineTrackerIds,
    VenlinkDatabase.API db
  ) {
    if (timelineTrackerIds == null || timelineTrackerIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Timeline_Tracker__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, timelineTrackerIds);
  }

  public List<EmailMessage> selectByRelatedIdAndSubject(
    Id relatedRecordId,
    String emailSubject,
    VenlinkDatabase.API db
  ) {
    if (relatedRecordId == null || String.isBlank(emailSubject)) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE RelatedToId = :p0 AND Subject = :p1 ORDER BY CreatedDate DESC LIMIT 1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ relatedRecordId, emailSubject });
  }

  public List<EmailMessage> selectIncomingEmailsByRelatedIds(
    Set<Id> relatedIds,
    VenlinkDatabase.API db
  ) {
    if (relatedIds == null || relatedIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE RelatedToId IN :p0 AND Incoming = true ORDER BY CreatedDate ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, relatedIds);
  }

  public List<EmailMessage> selectByIssueIds(
    Set<Id> issueIds,
    VenlinkDatabase.API db
  ) {
    if (issueIds == null || issueIds.isEmpty()) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Issue__c IN :p0 OR RelatedToId IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, issueIds);
  }

  public List<EmailMessage> selectRecentEmailActivitiesByRelatedId(
    Id relatedId,
    VenlinkDatabase.API db
  ) {
    if (relatedId == null) {
      return new List<EmailMessage>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE RelatedToId = :p0 AND Status = :p1 AND MessageDate >= :p2 ORDER BY CreatedDate DESC LIMIT 5',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ relatedId, '3', System.now().addMinutes(-2) });
  }

  public interface API {
    List<EmailMessage> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<EmailMessage> selectByAccountId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectByCaseId(Set<Id> caseIds, VenlinkDatabase.API db);
    List<EmailMessage> selectByCaseIds(
      Set<Id> caseIds,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectByTimelineTrackerIds(
      Set<Id> timelineTrackerIds,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectByRelatedIdAndSubject(
      Id relatedRecordId,
      String emailSubject,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectIncomingEmailsByRelatedIds(
      Set<Id> relatedIds,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectByIssueIds(
      Set<Id> issueIds,
      VenlinkDatabase.API db
    );
    List<EmailMessage> selectRecentEmailActivitiesByRelatedId(
      Id relatedId,
      VenlinkDatabase.API db
    );
  }
}