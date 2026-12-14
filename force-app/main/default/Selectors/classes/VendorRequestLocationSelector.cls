public with sharing class VendorRequestLocationSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VendorRequestLocationSelector')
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
      'Id',
      'Name',
      'Vendor_Request__c',
      'Vendor_Location__c',
      'Vendor_Location__r.Name'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Vendor_Request_Location__c';
  }

  public List<Vendor_Request_Location__c> selectByVendorRequestId(
    Set<Id> vendorRequestIds,
    VenlinkDatabase.API db
  ) {
    if (vendorRequestIds == null || vendorRequestIds.isEmpty()) {
      return new List<Vendor_Request_Location__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Vendor_Request__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, vendorRequestIds);
  }

  public interface API {
    List<Vendor_Request_Location__c> selectByVendorRequestId(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
  }
}
