/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-09-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class AccountSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('AccountSelector').newInstance();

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
      'Account_Status__c',
      'Client_Vendor_Code_Number__c',
      'Name',
      'ParentId',
      'Required_Onboarding_Documents__c',
      'Is_Venlink_Support_Approver__c',
      'Overall_Account_Compliance__c',
      'Vendor_Risk_Tier__c',
      'Assessment_Requirements__c',
      'Auto_Insurance_Verification_Override__c',
      'Registration_Status__c',
      'Certificial_Request_Id__c',
      'Status__c',
      'ShippingAddress',
      'Vendor_ID__c',
      'Legal_Entity_Name__c',
      'Phone',
      'CreatedBy.Id',
      'BillingCountry',
      'BillingCity',
      'BillingStreet',
      'Compliance_Status__c',
      'IRS_Verification_Form__c',
      'BillingState',
      'Answer_1__c',
      'BillingPostalCode',
      'ShippingCountry',
      'W9_File__c',
      'ShippingCity',
      'Vendor_Request_Approval_Queue_Name__c',
      'ACH_Authorization_Form__c',
      'Vendor_Request__c',
      'Early_Pay_Term__c ',
      'Early_Pay_Discount__c',
      'Factored_Account_Form__c',
      // 'IRS Verification',
      'IRS_Verification__c',
      'OI_Supplier_Name__c',
      'ShippingStreet',
      'ShippingState',
      'ShippingPostalCode',
      'Website',
      'Parent.Name',
      'Parent.Vendor_ID__c',
      'Parent.Client_Account__r.S3_Bucket_Folder_Name__c',
      'Vendor_Request__r.Answer_1__c',
      'Answer_2__c',
      'Answer_4__c',
      'Non_Compliant_Reason__c',
      // 'Non_Compliant_Reason',
      'Client_Account__c',
      'Client_Account__r.Name',
      'Client_Account__r.Website_Logo_URL__c',
      'Client_Account__r.Requestor_Id__c',
      'Client_Account__r.Account_Team_Approval_Queue_Name__c',
      'Client_Account__r.Vendor_Request_Approval_Queue_Name__c',
      'Client_Account__r.Accounts_Payable_Approval_Queue__c',
      'Client_Account__r.Insurance_Team_Approval_Queue_Name__c',
      'Client_Account__r.Legal_Team_Approval_Queue_Name__c',
      'Client_Account__r.Security_Team_Approval_Queue_Name__c',
      'Client_Account__r.S3_Bucket_Folder_Name__c',
      'Client_Account__r.Is_Venlink_Support_Approver__c',
      'Business_Units__c',
      'Last_Registered_By__r.Name',
      'Payment_Type__c',
      'Payment_Term__c',
      'Vendor_Type__r.Comprehensive_Due_Diligence_Required__c',
      'Vendor_Type__r.Health_Safety_Verification_Required__c',
      'Vendor_Type__r.Cyber_Security_Verification_Required__c',
      'Vendor_Type__r.Bank_Verification_Required__c',
      'Vendor_Type__r.IRS_Verification_Required__c',
      'Bank_Name__c',
      'Account_Type__c',
      'Vendor_Request__r.CreatedBy.Name',
      'Vendor_Request__r.CreatedBy.Email',
      'Vendor_Request__r.First_Name__c',
      'Vendor_Request__r.Last_Name__c',
      'Account_Team_Approval_Queue_Name__c',
      'Vendor_Request_Approval_Queue_Name__c',
      'Accounts_Payable_Approval_Queue__c',
      'Insurance_Team_Approval_Queue_Name__c',
      'Legal_Team_Approval_Queue_Name__c',
      'Security_Team_Approval_Queue_Name__c',
      'Account_Number__c',
      'RecordType.Name',
      'LastModifiedDate',
      'Tax_ID_Type__c',
      'Tax_ID_Number__c',
      'CreatedDate',
      'Tax_Classification__c',
      'X1099_Override__c',
      'LLC_Classification__c',
      'Other_Tax_Classification__c',
      'Routing_Number__c',
      'Instagram__c',
      'Facebook__c',
      'LinkedIn__c',
      'Rejection_Reason__c',
      'Vendor_Request__r.Email__c',
      'Vendor_Request__r.CreatedBy.Email',
      'Type',
      'Veriforce_Company_ID__c',
      'Veriforce_Contractor_ID__c',
      'Incident_Statistics_Status__c',
      'NumberOfEmployees',
      'Overall_Rank__c',
      'Overall_Ranking_Status__c',
      'Onboarding_Notes__c',
      'Applicable_Vendor_Types__c',
      'Formentera_Company_Tags__c',
      'Applicable_Agreement_Types__c',
      'X1099_Override_Checkbox__c',
      'Subcontractors__c',
      'Client_Account__r.Name',
      'Veriforce_Connection_Status__c',
      'Subsidiaries__c',
      'Last_Registered_By__c',
      'Vendor_Type_Text__c',
      'Last_Registered_By__r.Name',
      'PolicyRequestId__c',
      'Veriforce_Contractor_ID__c',
      'Veriforce_Formentera_ID__c',
      'RecordType.DeveloperName',
      'Client_Account__r.Required_Onboarding_Documents__c',
      'Template_Name__c',
      'Remit_Email_Address__c',
      'LastModifiedById',
      'Vendor_Account_Registration_Completed__c',
      'LastModifiedBy.Name',
      'Request_Approver__c',
      'vendor_request__r.Domain__c',
      'Domain__c',
      'IBAN__c',
      'Create_Username_and_Password_Completed__c',
      'Company_Profile_Completed__c',
      'Upload_Onboarding_Documents_Completed__c',
      'Provide_Contact_Information_Completed__c',
      'SWIFT_BIC_Code__c',
      'Vendor_Type__r.Name',
      'Vendor_Type__r.Does_Vendor_Require_Agreement__c',
      'Client_Account__r.Veriforce_Formentera_ID__c',
      'Vendor_Type__r.Customer_Provides_Onboarding_Docs__c',
      'Customer_Payment_Type__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Account';
  }

  public List<Account> selectVendorsByClientId(
    Set<String> vendoIds,
    VenlinkDatabase.API db
  ) {
    if (vendoIds.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Client_Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendoIds });
  }

  /**
   * Select child accounts whose ParentId is in the provided set.
   * Used for getting all child accounts under a given vendor account.
   */
  public List<Account> selectChildAccountsByParentIds(Set<Id> parentAccountIds, VenlinkDatabase.API db) {
    if (parentAccountIds.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' +
      'FROM {1} ' +
      'WHERE ParentId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ parentAccountIds });
  }

  public List<Account> selectVendorsByFilter(
    Set<String> clientIds,
    Set<String> userIds,
    String filterClause,
    List<Object> filterValues,
    VenlinkDatabase.API db
  ) {
    if (clientIds.isEmpty()) {
      return new List<Account>();
    }
    String query = String.format(
      'SELECT {0}, (SELECT Id,Name FROM Favourite_Accounts__r WHERE User__c IN :p1) FROM {1} WHERE Client_Account__c IN :p0 AND RecordType.DeveloperName = \'Vendor\' AND Account_Status__c != \'Unapproved\'',
      // 'SELECT {0}, (SELECT Id, Name FROM Favourite_Accounts WHERE User__c IN :p1) FROM {1} WHERE Client_Account__c IN :p0 AND RecordType.DeveloperName = \'Vendor\' AND Account_Status__c != \'Unapproved\'',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    if (filterClause != null) {
      query += ' ' + filterClause;
    }
    System.debug('------query' + query);
    List<Object> filterObjects = new List<Object>{
      new List<String>(clientIds),
      new List<String>(userIds)
    };
    filterObjects.addAll(filterValues);
    return db.selectMultiple(query, filterObjects);
  }

  public List<Account> selectByIds(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ ids });
  }

  public List<Account> selectByClientAccountId(Set<Id> clientAccountIds, VenlinkDatabase.API db) {
    if (clientAccountIds.isEmpty()) {
        return new List<Account>();
    }
 
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Client_Account__c IN :p0',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
 
    return db.selectMultiple(query, clientAccountIds);
  }

  public List<Account> selectByVendorRequestId(Set<Id> vendorRequestIds, VenlinkDatabase.API db) {
    if (vendorRequestIds.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Vendor_Request__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendorRequestIds });
  }

    public List<Account> getVendorParentId(String AccountName, VenlinkDatabase.API db) {
    if (String.isBlank(AccountName)) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE RecordType.DeveloperName = \'Vendor_Parent\' AND Domain__c = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ AccountName });

  }

  public List<Account> selectAccountsWithPrimaryContacts(Set<Id> clientAccountIds, VenlinkDatabase.API db) {
    if (clientAccountIds.isEmpty()) {
        return new List<Account>();
    }

    String query = String.format(
        'SELECT {0}, ' +
        '(SELECT Id, Email FROM Contacts WHERE Contact_Type__c = \'Primary\' LIMIT 1) ' +
        'FROM {1} ' +
        'WHERE Client_Account__c IN :p0 ' +
        'LIMIT 10000',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ clientAccountIds });
  }

   public List<Account> selectByIdsWithRegistrationStatus(Set<Id> ids, Set<String> registrationStatuses, VenlinkDatabase.API db) {
    if (ids.isEmpty() || registrationStatuses.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0 AND Registration_Status__c IN :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ ids, registrationStatuses });
  }

  public List<Account> selectClientAccountsWithVeriforceFormenteraId(VenlinkDatabase.API db) {
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Veriforce_Formentera_ID__c != NULL ' +
        'AND RecordType.DeveloperName = \'Client_Account\'',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>());
  }

  public List<Account> selectVendorAccountsWithVeriforceContractorIdByClientIds(Set<Id> clientIds, VenlinkDatabase.API db) {
    if (clientIds.isEmpty()) {
        return new List<Account>();
    }

    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Veriforce_Contractor_ID__c != NULL ' +
        'AND Client_Account__c IN :p0',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ clientIds });
  }


  /**
   * Select child accounts with Vendor Request CreatedBy information by parent account ID.
   * Only returns accounts that have a Vendor_Request__c.
   */
  public List<Account> selectChildAccountsWithVendorRequestByParentId(Id parentAccountId, VenlinkDatabase.API db) {
    if (parentAccountId == null) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} ' +
      'FROM {1} ' +
      'WHERE ParentId = :p0 AND Vendor_Request__c != null',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ parentAccountId });
  }

  /**
   * Get vendor accounts based on account ID and its record type
   * If account is Client_Account: returns all vendors linked to that client
   * If account is Vendor or Vendor_Parent: returns just that specific account
   */
  public List<Account> selectVendorAccountsByAccountId(Id accountId, VenlinkDatabase.API db) {
    if (accountId == null) {
        return new List<Account>();
    }

    // First, get the account to check its record type
    List<Account> accounts = this.selectByIds(new Set<Id>{accountId}, db);
    
    if (accounts.isEmpty()) {
        return new List<Account>();
    }

    String recordTypeName = accounts[0].RecordType.DeveloperName;

    // If it's a Client_Account, get all vendor accounts linked to this client
    if (recordTypeName == 'Client_Account') {
        return this.selectVendorAccountsWithVeriforceContractorIdByClientIds(
            new Set<Id>{accountId}, 
            db
        );
    } 
    // If it's a Vendor or Vendor_Parent, return just this specific account if it has Veriforce_Contractor_ID__c
    else if (recordTypeName == 'Vendor' || recordTypeName == 'Vendor_Parent') {
        if (String.isNotBlank(accounts[0].Veriforce_Contractor_ID__c)) {
            return accounts;
        }
        return new List<Account>();
    }
    
    return new List<Account>();
  }

  public List<Account> selectByIdWithParentS3Info(Set<Id> vendorIds, VenlinkDatabase.API db) {
    if (vendorIds.isEmpty()) {
      return new List<Account>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendorIds });
  }

  public interface API {
    List<Account> selectAccountsWithPrimaryContacts(Set<Id> clientAccountIds, VenlinkDatabase.API db);
    List<Account> selectByIds(Set<Id> ids, VenlinkDatabase.API db);
    List<Account> selectByVendorRequestId(Set<Id> vendorRequestIds, VenlinkDatabase.API db);
    List<Account> selectVendorsByClientId(
      Set<String> vendoIds,
      VenlinkDatabase.API db
    );
    List<Account> selectVendorsByFilter(
      Set<String> clientIds,
      Set<String> userIds,
      String filterClause,
      List<Object> filterValues,
      // Set<String> userIds,
      VenlinkDatabase.API db
    );
    List<Account> selectByClientAccountId(Set<Id> clientAccountIds, VenlinkDatabase.API db);
    List<Account> getVendorParentId(String AccountName, VenlinkDatabase.API db);
    List<Account> selectChildAccountsWithVendorRequestByParentId(Id parentAccountId, VenlinkDatabase.API db);
    List<Account> selectClientAccountsWithVeriforceFormenteraId(VenlinkDatabase.API db);
    List<Account> selectVendorAccountsWithVeriforceContractorIdByClientIds(Set<Id> clientIds, VenlinkDatabase.API db);
    List<Account> selectVendorAccountsByAccountId(Id accountId, VenlinkDatabase.API db);
    List<Account> selectByIdsWithRegistrationStatus(Set<Id> ids, Set<String> registrationStatuses, VenlinkDatabase.API db);
    List<Account> selectChildAccountsByParentIds(Set<Id> parentAccountIds, VenlinkDatabase.API db);
    List<Account> selectByIdWithParentS3Info(Set<Id> vendorIds, VenlinkDatabase.API db);
  }
}