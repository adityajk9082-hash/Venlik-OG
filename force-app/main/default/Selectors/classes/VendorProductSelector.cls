/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VendorProductSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VendorProductSelector').newInstance();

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
      'Account__c',
      'Venlink_Product__r.Name',
      'Venlink_Product__r.Risk_Tier__c',
      'Product_Category__c',
      'Vendor_Request__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Vendor_Product__c';
  }

  public List<Vendor_Product__c> selectById(
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<Vendor_Product__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, userIds);
  }

  public List<Vendor_Product__c> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Vendor_Product__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Vendor_Product__c> selectByRequestId(
    Set<Id> requestIds,
    VenlinkDatabase.API db
  ) {
    if (requestIds == null || requestIds.isEmpty()) {
      return new List<Vendor_Product__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Vendor_Request__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, requestIds);
  }

  public interface API {
    List<Vendor_Product__c> selectById(Set<Id> userIds, VenlinkDatabase.API db);
    List<Vendor_Product__c> selectByAccountId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Product__c> selectByRequestId(
      Set<Id> requestIds,
      VenlinkDatabase.API db
    );
  }
}
