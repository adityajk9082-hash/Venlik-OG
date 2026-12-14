/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class InsuranceSelector implements API{
  @TestVisible
  private static API Instance{
    get{
      if (Instance == null)
        Instance = (API)Type.forName('InsuranceSelector').newInstance();
      return Instance;
    }

    set;
  }

  public static API newInstance(){
    return Instance;
  }

  public String getFieldListString(){
  Set<String> fields = new Set<String>{'Id','Name','Account__r.Name','Account__r.CreatedDate','Account__r.Account_Status__c','Account__r.BillingAddress','Account__r.Answer_4__c','ComplianceReview__c',
    'Producer_Address__City__s','Producer_Address__CountryCode__s','Producer_Address__PostalCode__s','Producer_Address__StateCode__s','Producer_Address__Street__s','Template_Name__c','Policy_Request_Id__c',
    'Overridden__c','Override_Reason__c','Insurance_Expiration_Status__c','Compliance_Status__c','CreatedDate','IsCoiUploaded__c', 'Veriforce_Insurance_Status__c','Account__c'
  };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName(){
    return 'Insurance__c';
  }

  public List<Insurance__c> selectById(Set<Id> ids, VenlinkDatabase.API db){
    if (ids == null || ids.isEmpty()){
      return new List<Insurance__c>();
    }

    String query = String.format('SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0 AND Policy_Request_Id__c != null', new List<String>{ getFieldListString(), getSObjectName() });

    return db.selectMultiple(query, ids);
  }

public List<Insurance__c> selectByAccountIdWithoutRequestId(Set<Id> accIds, VenlinkDatabase.API db) {
    if (accIds == null || accIds.isEmpty()) {
        return new List<Insurance__c>();
    }

    String query = String.format(
        'SELECT {0} FROM {1} WHERE Account__c IN :p0',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
}

  public List<Insurance__c> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db){
    if (accIds == null || accIds.isEmpty()){
      return new List<Insurance__c>();
    }

    String query = String.format('SELECT {0} ' + 'FROM {1} ' + 'WHERE Account__c IN :p0 AND Policy_Request_Id__c != null', new List<String>{ getFieldListString(), getSObjectName() });

    return db.selectMultiple(query, accIds);
  }

  public interface API{
    List<Insurance__c> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<Insurance__c> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db);
    List<Insurance__c> selectByAccountIdWithoutRequestId(Set<Id> accIds, VenlinkDatabase.API db);
  }

}