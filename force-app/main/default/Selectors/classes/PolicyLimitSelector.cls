/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class PolicyLimitSelector implements API{
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('PolicyLimitSelector')
          .newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'Insurance_Requirement__c',
      'Name',
      'value__c',
      'available_limit_value__c',
      'isDeductible__c',
      'isDeductibleAmount__c',
      'Limit_Issue__c',
      'requestedLimitValue__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Policy_Limit__c';
  }

  public List<Policy_Limit__c> selectByInsuranceId(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Policy_Limit__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Insurance_Requirement__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public interface API {
    List<Policy_Limit__c> selectByInsuranceId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
  }
}
