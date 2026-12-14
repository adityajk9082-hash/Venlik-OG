public with sharing class InsuranceDocumentSelector implements API  {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('InsuranceDocumentSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'File_URL__c',
      'Insurance__r.Account__c',
      'Document_Type__c',
      'Document_Name__c',
      'Is_Compliance__c',
      'Document_Id__c',
      'Insurance__r.Account__r.PolicyRequestId__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Certificate_of_Insurance_Documents__c';
  }

  public List<Certificate_of_Insurance_Documents__c> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids == null || ids.isEmpty()) {
      return new List<Certificate_of_Insurance_Documents__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Certificate_of_Insurance_Documents__c> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Certificate_of_Insurance_Documents__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Insurance__r.Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public interface API {
    List<Certificate_of_Insurance_Documents__c> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<Certificate_of_Insurance_Documents__c> selectByAccountId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
  }
}
