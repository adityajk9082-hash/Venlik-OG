/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-06-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VendorRequestSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VendorRequestSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'Account_Name__c',
      'Name',
      'Request_Status__c',
      'Vendor_Type__c',
      'Vendor_Type_Text__c',
      'Business_Case__c',
      'First_Name__c',
      'Last_Name__c',
      'Email__c',
      'Phone__c',
      'Title__c',
      'Client_Account__c',
      'Client_Account__r.Vendor_Request_Approval_Queue_Name__c',
      'Client_Account__r.Account_Team_Approval_Queue_Name__c',
      'Question_1__c',
      'Question_2__c',
      'Question_3__c',
      'Question_4__c',
      'Answer_1__c',
      'Answer_2__c',
      'Answer_3__c',
      'Answer_4__c',
      'Full_Name__c',
      'Service_Location__c',
      'CreatedBy.Email',
      'Product__c',
      'Email__c',
      'Service_Being_Provided__c',
      'Vendor_Affiliated_or_Related__c',
      'Affiliate_or_Related_Employees__c',
      'Client_Account__r.Legal_Team_Approval_Queue_Name__c',
      'CreatedDate',
      'CreatedById',
      'CreatedBy.Name',
      'Rejection_Reason__c',
      'Account__c',
      'LastModifiedById',
      'LastModifiedBy.Name',
      'client_Account__r.Domain__c',
      'Domain__c',
      'Vendor_Type_Lkp__c',
      'Vendor_Type_Lkp__r.Name',
      'Vendor_Type_Lkp__r.Bank_Verification_Required__c',
      'Vendor_Type_Lkp__r.Health_Safety_Verification_Required__c',
      'Vendor_Type_Lkp__r.IRS_Verification_Required__c',
      'Vendor_Type_Lkp__r.Comprehensive_Due_Diligence_Required__c',
      'Vendor_Type_Lkp__r.Cyber_Security_Verification_Required__c',
      '	Has_W9_Pricing_Deposit_Slip__c',
      'Vendor_Type_Lkp__r.Manager_Approval_Required_for_AVL__c',
      'Vendor_Type_Lkp__r.Skip_Vendor_Request_Approval__c',
      'Vendor_Type_Lkp__r.Is_Active__c',
      'Client_Account__r.Name',
      'Client_Account__r.Veriforce_Formentera_ID__c'

    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Vendor_Request__c';
  }

  public List<Vendor_Request__c> selectByVendorTypeId(
    Set<Id> vendorRequestIds,
    VenlinkDatabase.API db
  ) {
    if (vendorRequestIds == null || vendorRequestIds.isEmpty()) {
      return new List<Vendor_Request__c>();
    }

    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Vendor_Type_Lkp__c IN :p0 ' +
        'AND Vendor_Type_Lkp__c != null ' +
        'ORDER BY CreatedDate DESC',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, vendorRequestIds);
}

  public List<Vendor_Request__c> selectById(
    Set<Id> vendorRequestIds,
    VenlinkDatabase.API db
  ) {
    if (vendorRequestIds == null || vendorRequestIds.isEmpty()) {
      return new List<Vendor_Request__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, vendorRequestIds);
  }

  public List<Vendor_Request__c> selectByCustomer(
    Set<Id> customerIds,
    VenlinkDatabase.API db
  ) {
    if (customerIds == null || customerIds.isEmpty()) {
      return new List<Vendor_Request__c>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Client_Account__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, customerIds);
  }

  public List<Vendor_Request__c> selectByCustomerWithPendingStatus(
    Set<Id> customerIds,
    VenlinkDatabase.API db
  ) {
    if (customerIds == null || customerIds.isEmpty()) {
      return new List<Vendor_Request__c>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Client_Account__c IN :p0 AND Request_Status__c IN (\'Submitted\')' +
        'ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, customerIds);
  }

  public List<Vendor_Request__c> selectByAccount(
    Set<Id> accountIds,
    VenlinkDatabase.API db
  ) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<Vendor_Request__c>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Account__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accountIds);
  }

  public interface API {
    List<Vendor_Request__c> selectByVendorTypeId(
      Set<Id> vendorRequestIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Request__c> selectById(
      Set<Id> vendorRequestIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Request__c> selectByCustomer(
      Set<Id> customerIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Request__c> selectByCustomerWithPendingStatus(
      Set<Id> customerIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Request__c> selectByAccount(
      Set<Id> accountIds,
      VenlinkDatabase.API db
    );
  }
}