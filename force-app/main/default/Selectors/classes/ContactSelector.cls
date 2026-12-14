/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class ContactSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('ContactSelector').newInstance();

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
      'Email',
      'AccountId',
      'Phone',
      'Contact_Type__c',
      'Account.Client_Account__r.Name',
      'Title',
      'FirstName',
      'Guest_View_Only_Records_Permission__c',
      'Session_ID__c',
      'LastName',
      'Active__c',
      'Account.Account_Status__c',
      'User_Created__c',
      'Account.Vendor_Request__c',
      'Accounting_Permission__c',
      'Insurance_Permission__c',
      'Request_Approver_Permission__c',
      'Accounts_Payable_Permission__c',
      'Requester_Permission__c',
      'Legal_Permission__c',
      'Security_Permission__c',
      'Operations_Permission__c',
      'Admin_Permission__c',
      'OTP_Generated_Time__c',
      'OTP__c' ,
      'Claim_Your_Account_Token__c',
      'Claim_Your_Account_Token_Timestamp__c',
      'Account.Status__c',
      'isPersonAccount',
      'Account.Is_Person_Account__c',
      'Account.Vendor_Request__r.CreatedBy.Email',
      'User_Active__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Contact';
  }

  public List<Contact> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids == null || ids.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Contact> selectByEmailWithTheGuest(String email, Boolean isTrue, VenlinkDatabase.API db) {

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id = :p0 AND Guest_View_Only_Records_Permission__c = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, email);
  }

  public List<Contact> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Active__c = true AND AccountId IN :p0' +
        ' order by Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

    public  List<Contact> selectByAccountIdWithActiveUser(
        Set<Id> accIds,
        VenlinkDatabase.API db
    ) {
        if (accIds == null || accIds.isEmpty()) {
            return new List<Contact>();
        }
        String query = String.format(
            'SELECT {0}, ' +
            '       (SELECT Id, Name, IsActive' +
            '        FROM Users) ' +
            'FROM {1} ' +
            'WHERE AccountId IN :p0 ' +
            'AND User_Active__c = true ' +
            'ORDER BY Name ASC',
            new List<String>{ getFieldListString(), getSObjectName()
            }
        );
        return db.selectMultiple(query, accIds);
    }

  public List<Contact> selectByAccountIdWithActiveInsuranceBroker(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Contact_Type__c = \'Insurance Broker\' AND Active__c=true ' +
        ' order by Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Contact> selectContactByEmailAndOTP(
    String contactEmail,
    String otp,
    
    VenlinkDatabase.API db
  ) {
    if (contactEmail == null) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Email = :p0 AND OTP__c = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, contactEmail);
  }



  public List<Contact> selectByAccountIdWithInActiveInsuranceBroker(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Contact_Type__c = \'Insurance Broker\' AND Active__c=false ' +
        ' order by Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Contact> selectByEmailAndPersonAccount(Set<String> emails, VenlinkDatabase.API db) {
    if (emails == null || emails.isEmpty()) {
      return new List<Contact>();
    }

    // Query only specific fields we need for Person Account functionality
    String query = 'SELECT Id, FirstName, LastName, Active__c, Email, Phone, Title, ' +
                   'AccountId, IsPersonAccount, Account.Name ' +
                   'FROM Contact ' +
                     'WHERE Email IN :p0 AND IsPersonAccount = true AND Active__c = true';

    return db.selectMultiple(query, new List<Object>{ emails });
  }

  public List<Contact> selectByAccountIdWithTypeWithIB(
    Set<Id> accIds,
    List<String> type,
    Boolean active,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Contact_Type__c IN (\'Insurance Broker\', \'Primary\') AND Active__c=true order by Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Contact> selectByAccountIdWithType(
    Set<Id> accIds,
    String type,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Contact_Type__c = \'' +
        type +
        '\' ' +
        ' order by Name ASC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

    public List<Contact> selectActiveByAccountIdWithType(
    Set<Id> accIds,
    String type,
    Boolean active,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Contact_Type__c = \'' +
        type +
        '\' AND Active__c = ' + active +
        ' order by Name ASC' ,
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Contact> selectByEmailGlobal(String contactEmail, String contactId, VenlinkDatabase.API db) {
    if (String.isBlank(contactEmail)) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email = :p0 AND Id != :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { contactEmail.toLowerCase(), contactId });
  }

  public List<Contact> selectByEmailOnParentAccount(String contactEmail, String ParentId, VenlinkDatabase.API db) {
    if (String.isBlank(contactEmail) || String.isBlank(ParentId)) {
      return new List<Contact>();
    }

    // Get parent account ID if current account has a parent
    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email = :p0 AND AccountId = :p1 ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { contactEmail.toLowerCase(), ParentId });
  }
  
  public List<Contact> selectByEmailId(String contactEmail, VenlinkDatabase.API db) {
    if (contactEmail == null || contactEmail == '') {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, contactEmail);
  }
  
  public List<Contact> selectByEmailIdActive(String contactEmail, VenlinkDatabase.API db) {
    if (contactEmail == null || contactEmail == '') {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email = :p0 AND Active__c = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, contactEmail);
  }

  public List<Contact> selectByEmailAddresses(Set<String> emailAddresses, VenlinkDatabase.API db) {
    if (emailAddresses == null || emailAddresses.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, emailAddresses);
  }

    public List<Contact> selectByEmailAndTypeAndAccountId(Set<String> emailAddresses, String type, Set<Id> accIds, VenlinkDatabase.API db) {
    if (emailAddresses == null || emailAddresses.isEmpty()) {
      return new List<Contact>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Email IN :p0 AND Contact_Type__c = :p1 AND AccountId IN :p2',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { emailAddresses, type, accIds });
  }



  public interface API {
    List<Contact> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<Contact> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db);
    List<Contact> selectByAccountIdWithActiveInsuranceBroker(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailAndPersonAccount(
      Set<String> emails,
      VenlinkDatabase.API db
    );
    List<Contact> selectByAccountIdWithType(
      Set<Id> accIds,
      String type,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailWithTheGuest(String email, Boolean isTrue ,VenlinkDatabase.API db);

    List<Contact> selectActiveByAccountIdWithType(
      Set<Id> accIds,
      String type,
      Boolean active,
      VenlinkDatabase.API db
    );
    List<Contact> selectByAccountIdWithTypeWithIB(
      Set<Id> accIds,
      List<String> type,
      Boolean active,
      VenlinkDatabase.API db
    );
    List<Contact> selectByAccountIdWithInActiveInsuranceBroker(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailId(
      String contactEmail,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailIdActive(
      String contactEmail,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailAddresses(
      Set<String> emailAddresses,
      VenlinkDatabase.API db
    );
    List<Contact> selectContactByEmailAndOTP(
      String contactEmail,
      String otp,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailGlobal(
      String contactEmail,
      String contactId,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailOnParentAccount(
      String contactEmail,
      String ParentId,
      VenlinkDatabase.API db
    );
    List<Contact> selectByEmailAndTypeAndAccountId(
      Set<String> emailAddresses,
      String type,
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Contact> selectByAccountIdWithActiveUser(
        Set<Id> accIds,
        VenlinkDatabase.API db
    );
  }
}