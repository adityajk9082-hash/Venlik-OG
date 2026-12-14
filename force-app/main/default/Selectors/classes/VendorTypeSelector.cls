/**
 * @description       : Selector class for Vendor_Type__c object
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 08-25-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VendorTypeSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('VendorTypeSelector').newInstance();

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
      'Is_Active__c',
      'Manager_Approval_Required_for_AVL__c',
      'Customer_Provides_Onboarding_Docs__c',
      'Comprehensive_Due_Diligence_Required__c',
      'Insurance_Verification_Required__c',
      'Vendor_Data_Entry_in_Accounting_System__c',
      'Accounting_Review_Before_Onboard__c',
      'Bank_Verification__c',
      'Business_Registration__c',
      'Credit_Worthiness__c',
      'Cyber_Security__c',
      'Environmental_Health_and_Safety__c',
      'Financial_Statement_Review__c',
      'IRS_Verification__c',
      'Ownership_and_Management_Structure__c',
      'Permitting_Regulatory__c',
      'Professional_Licenses__c',
      'Contract_to_be_executed_for_vendor_type__c',
      'Regulatory__c',
      'Sanctions_and_Watchlists__c',
      'Does_Vendor_Require_Agreement__c',
      'Transportation__c',
      'Client_Account__c',
      'Cyber_Security_Verification_Required__c',
      'Bank_Verification_Required__c',
      'Health_Safety_Verification_Required__c',
      'IRS_Verification_Required__c',
      'Skip_Vendor_Request_Approval__c',
      'Vendor_Agreement_Types__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Vendor_Type__c';
  }

  public List<Vendor_Type__c> selectById(
    Set<Id> vendorTypeIds,
    VenlinkDatabase.API db
  ) {
    if (vendorTypeIds == null || vendorTypeIds.isEmpty()) {
      return new List<Vendor_Type__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, vendorTypeIds);
  }

  public List<Vendor_Type__c> selectByClientAccountId(
    Set<Id> clientAccountIds,
    VenlinkDatabase.API db
  ) {
    if (clientAccountIds == null || clientAccountIds.isEmpty()) {
      return new List<Vendor_Type__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Client_Account__c IN :p0 order by name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, clientAccountIds);
  }

  public List<Vendor_Type__c> selectByAccountId(
    Set<Id> accountIds,
    VenlinkDatabase.API db
  ) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<Vendor_Type__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 
      'FROM {1} ' + 
      'WHERE Id IN (SELECT Vendor_Type__c FROM Account WHERE Id IN :p0 AND Vendor_Type__c != NULL)',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ accountIds });
  }

  public interface API {
    List<Vendor_Type__c> selectById(
      Set<Id> vendorTypeIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Type__c> selectByClientAccountId(
      Set<Id> clientAccountIds,
      VenlinkDatabase.API db
    );
    List<Vendor_Type__c> selectByAccountId(
      Set<Id> accountIds,
      VenlinkDatabase.API db
    );
  }
}
