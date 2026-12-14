/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-27-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VendorLocationSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VendorLocationSelector').newInstance();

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
      'Location__r.Name',
      'Location__r.Id',
      'Account__c',
      'Vendor_Request__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Vendor_Location__c';
  }

  public List<Vendor_Location__c> selectById(
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<Vendor_Location__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, userIds);
  }

  public List<Vendor_Location__c> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Vendor_Location__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Vendor_Location__c> selectByRequestId(
    Set<Id> requestIds,
    VenlinkDatabase.API db
  ) {
    if (requestIds == null || requestIds.isEmpty()) {
      return new List<Vendor_Location__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Vendor_Request__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, requestIds);
  }

  public interface API {
    List<Vendor_Location__c> selectById(
      Set<Id> userIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Location__c> selectByAccountId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Location__c> selectByRequestId(
      Set<Id> requestIds,
      VenlinkDatabase.API db
    );
  }
}