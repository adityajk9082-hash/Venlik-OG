public with sharing class AccountContactRelationSelector implements API {
   @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('AccountContactRelationSelector').newInstance();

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
      'AccountId',
      'ContactId',
      'IsActive',
      'Account.Name',
      'Account.Client_Account__r.Name',
      'Contact.Name',
      'Account.Website',
      'Account.Client_Account__c', 
      'Account.Vendor_ID__c',
      'Account.Client_Account__r.Website',
      'Account.Registration_Status__c',
      'Account.Status__c',
      'Account.Vendor_Request__c',
      'Account.Vendor_Request__r.Request_Status__c',
      'Account.Vendor_Request__r.Id',
      'Account.Vendor_ID__c',
      'Account.Account_Status__c',
      'Account.Parent.Name',
      'Account.Parent.Website',
      'Account.W9__c',  
      'Account.W_8__c', 
      'Account.W9_Signature_Date__c',
      'Account.W9_File__c' , 
      'Account.Tax_ID_Type__c',
      'Account.Tax_ID_Number__c',
      'Account.Tax_Classification__c',
      'Account.LLC_Classification__c',
      'Account.Other_Tax_Classification__c',
      'Account.IRS_Verification_Form__c',
      'Account.BillingStreet',
      'Account.BillingCity',
      'Account.BillingState',
      'Account.BillingPostalCode',
      'Account.BillingCountry',
      'Account.ShippingStreet',
      'Account.ShippingCity',
      'Account.ShippingState',
      'Account.ShippingPostalCode',
      'Account.ShippingCountry',
      'Account.Bank_Name__c',
      'Account.Payment_Type__c',
      'Account.Early_Pay_Term__c',
      'Account.Payment_Term__c',
      'Account.Early_Pay_Discount__c',
      'Account.Routing_Number__c',
      'Account.Early_Pay_Discount__c',
      'Account.Factored_Account_Form__c',
      'Account.OI_Supplier_Name__c',
      'Account.ach_Authorization_Form__c',
      'Account.Account_Type__c',
      'Account.Account_Number__c',
      'Account.BillingStreet',
      'Account.BillingCity',
      'Account.BillingState',
      'Account.BillingPostalCode',
      'Account.BillingCountry',
      'Account.ShippingStreet',
      'Account.ShippingCity',
      'Account.ShippingState',
      'Account.ShippingPostalCode',
      'Account.ShippingCountry',
      'Account.CreatedDate',
      'Account.LastModifiedDate',
      'Account.Legal_Entity_Name__c',
      'Account.Vendor_Type__c',
      'Account.Vendor_Type__r.Name',
      'Contact.Claim_Your_Account_Token__c',
      'Contact.FirstName',
      'Contact.LastName',
      'Contact.Email',
      'Contact.Phone',
      'Contact.Title',
      'Contact.Contact_Type__c',
      'Contact.Active__c',
      'Contact.AccountId',
      'Contact.Account.Account_Status__c',
      'Contact_Type__c'



    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'AccountContactRelation';
  }



    public List<AccountContactRelation> getAccountContactFromVendorId(
    set<Id> vendorId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ vendorId });
    return accountContactRelations;
  }

  public List<AccountContactRelation> getActivePrimaryContactByAccountId(
    set<Id> vendorId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0 AND Contact_Type__c = \'Primary\' AND IsActive = true',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ vendorId });
    return accountContactRelations;
  }

    public List<AccountContactRelation> getAccountContactFromVendorIdAndContactType(
    set<Id> vendorId,
    set<String> contactType,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0 AND Contact_Type__c = :p1',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ vendorId, contactType });
    return accountContactRelations;
  }
    
  public List<AccountContactRelation> selectByAccountAndContactId(
    set<Id> vendorId,
    set<Id> contactId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0 AND ContactId = :p1' + ' LIMIT 1',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ vendorId, contactId });
    return accountContactRelations;
  }
  public List<AccountContactRelation> selectPrimaryActiveContactByAccountId(
      Id accountId,
      VenlinkDatabase.API db
    ) {
      if (accountId == null) {
        return new List<AccountContactRelation>();
      }

      String query = String.format(
          'SELECT {0} ' +
          'FROM {1} ' +
          'WHERE AccountId = :p0 AND Contact_Type__c = :p1 AND IsActive = true LIMIT 1',
          new List<String>{ getFieldListString(), getSObjectName() }
      );
      List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ accountId, 'Primary' });
      return accountContactRelations;
    }

  public List<AccountContactRelation> selectByToken(
    String token,
    String contactType,
    String vendorId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Contact.Claim_Your_Account_Token__c = :p0 ' +
        'AND Contact_Type__c = :p1 ' +
        'AND Account.Vendor_ID__c = :p2 ' + 
        'LIMIT 1',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{  token, contactType, vendorId });
    return accountContactRelations;
  }
  public List<AccountContactRelation> getAllContactsForAccountById(
    Id accountId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0 ' +
        'ORDER BY Contact_Type__c, Contact.FirstName',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountContactRelation> accountContactRelations = db.selectMultiple(query, new List<Object>{ accountId });
    return accountContactRelations;
  }

  public List<AccountContactRelation> selectByAccountIdAndContactType(
    Set<Id> vendorId,
    Set<String> contactType,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
      'FROM {1} ' +
      'WHERE AccountId IN :p0 AND Contact_Type__c IN :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendorId, contactType });
  }

  public interface API {
     List<AccountContactRelation> selectPrimaryActiveContactByAccountId(
      Id accountId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> getAccountContactFromVendorId(
      set<Id> vendorId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> getAccountContactFromVendorIdAndContactType(
      set<Id> vendorId,
      set<String> contactType,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> getActivePrimaryContactByAccountId(
      set<Id> vendorId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> selectByAccountAndContactId(
      set<Id> vendorId,
      set<Id> contactId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> selectByToken(
      String token,
      String contactType,
      String vendorId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> getAllContactsForAccountById(
      Id accountId,
      VenlinkDatabase.API db
    );
    List<AccountContactRelation> selectByAccountIdAndContactType(
      set<Id> vendorId,
      set<String> contactType,
      VenlinkDatabase.API db
    );
  }
}