public with sharing class VenlinkNoteSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VenlinkNoteSelector').newInstance();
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
      'Title__c',
      'Body__c',
      'Account__c',
      'CreatedDate',
      'CreatedBy.Name'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ', ');
  }

  public String getSObjectName() {
    return 'Venlink_Note__c';
  }

  public List<Venlink_Note__c> selectByAccountId(Set<Id> accountIds, VenlinkDatabase.API db) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<Venlink_Note__c>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Account__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, accountIds);
  }

  public interface API {
    List<Venlink_Note__c> selectByAccountId(Set<Id> accountIds, VenlinkDatabase.API db);
  }
}
