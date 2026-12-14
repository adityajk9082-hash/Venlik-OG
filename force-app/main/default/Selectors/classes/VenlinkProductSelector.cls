public with sharing class VenlinkProductSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VenlinkProductSelector').newInstance();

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
      'Description__c',
      'Category__c',
      'Category__r.Name',
      'Family__c',
      'Customer__c',
      'Customer__r.Name',
      'Risk_Tier__c',
      'Is_Active__c',
      'Product__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Venlink_Product__c';
  }

  public List<Venlink_Product__c> selectedByVenlinkId(
    Set<Id> vendorProductIds,
    VenlinkDatabase.API db
  ) {
    // if (vendorProductId == null || vendorProductId.isEmpty()) {
    //   return new List<Vendor_Product__c>();
    // }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, vendorProductIds);
  }

  public List<Venlink_Product__c> getAllProducts(VenlinkDatabase.API db) {
    String query = String.format(
      'SELECT {0} FROM {1}  ORDER BY Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new Map<String, Object>());
  }

  public List<Venlink_Product__c> getAssociatedServices(Set<Id> accountIds, VenlinkDatabase.API db) {
    if (accountIds.isEmpty()) {
      return new List<Venlink_Product__c>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Customer__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Object>{ accountIds });
  }

  public List<Venlink_Product__c> selectByCustomerIds(Set<Id> customerIds, VenlinkDatabase.API db) {
    if (customerIds.isEmpty()) {
      return new List<Venlink_Product__c>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Customer__c IN :p0 ORDER BY Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Object>{ customerIds });
  }

  public List<Venlink_Product__c> selectByIds(Set<Id> productIds, VenlinkDatabase.API db) {
    if (productIds.isEmpty()) {
      return new List<Venlink_Product__c>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Object>{ productIds });
  }

  public interface API {
    List<Venlink_Product__c> selectedByVenlinkId(
      Set<Id> vendorProductIds,
      VenlinkDatabase.API db
    );
    List<Venlink_Product__c> getAllProducts(VenlinkDatabase.API db);
    List<Venlink_Product__c> getAssociatedServices(Set<Id> accountIds, VenlinkDatabase.API db);
    List<Venlink_Product__c> selectByCustomerIds(Set<Id> customerIds, VenlinkDatabase.API db);
    List<Venlink_Product__c> selectByIds(Set<Id> productIds, VenlinkDatabase.API db);
  }
}