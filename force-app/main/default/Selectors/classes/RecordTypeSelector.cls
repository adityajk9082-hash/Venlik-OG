public with sharing class RecordTypeSelector implements API {
   @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('RecordTypeSelector').newInstance();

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
      'Name',
      'DeveloperName'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'RecordType';
  }

  public List<RecordType> selectByIds(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids.isEmpty()) {
      return new List<RecordType>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ ids });
  }

  public List<RecordType> selectByNameAndSObject(String name , String sObjectName, VenlinkDatabase.API db) {
    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Name = :p0 AND SObjectType = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<String>{name, sObjectName});
  }

  public interface API {
    List<RecordType> selectByIds(Set<Id> ids, VenlinkDatabase.API db);
    List<RecordType> selectByNameAndSObject(String name , String sObjectName, VenlinkDatabase.API db);
  }
}