/*
 *	Copyright 2022 GraphiteRx, inc. All rights reserved.
 */
public with sharing class UserSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('UserSelector').newInstance();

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
      'FirstName',
      'LastName',
      'Title',
      'Manager.Name',
      'Manager.Contact.Request_Approver_Permission__c',
      'ManagerId',
      'UserRole.Name',
      'Username',
      'Department',
      'Profile.UserLicense.Name',
      'Email',
      'Email_to_Salesforce__c',
      'Phone',
      'MobilePhone',
      'AboutMe',
      'CompanyName',
      'UserType',
      'Address',
      'ContactId',
      'AccountId',
      'Street',
      'City',
      'State',
      'PostalCode',
      'Contact.Facebook__c',
      'Contact.Instagram__c',
      'Contact.LinkedIn__c',
      'Contact.Requester_Permission__c',
      'Contact.Request_Approver_Permission__c',
      'Contact.Legal_Permission__c',
      'Profile.Name',
      'Contact.Insurance_Permission__c',
      'Contact.Security_Permission__c',
      'Contact.Accounting_Permission__c',
      'Contact.Accounts_Payable_Permission__c',
      'Contact.MailingCountry',
      'Contact.MailingAddress',
      'Is_Approver_Itself__c',
      'IsActive',
      'Contact.Admin_Permission__c',
      'Account.Name',
      'Account.Domain__c',
      'Contact.AccountId'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'User';
  }

  public List<User> selectById(Set<Id> userIds, VenlinkDatabase.API db) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, userIds);
  }

  public List<User> selectByManagerId(Set<Id> managerIds, VenlinkDatabase.API db) {
    if (managerIds == null || managerIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' + 
      'FROM {1} ' + 
      'WHERE ManagerId IN :p0 AND IsActive = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, managerIds);
  }

  public List<User> selectByContactId(
    Set<Id> contactIds,
    VenlinkDatabase.API db
  ) {
    if (contactIds == null || contactIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE ContactId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, contactIds);
  }

  public List<User> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE AccountId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<User> selectByAccountIdWithFilterClause(
    Set<Id> accIds,
    String filterClause,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND IsActive = true ' +
        filterClause,
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }
  public List<User> selectAllId(Set<Id> userIds, VenlinkDatabase.API db) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0 ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, userIds);
  }

  public List<user> selectActiveUsersById(
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<User>();
    }
    
    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Id IN :p0 AND IsActive = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, userIds);
  }


   /**
   * Select active users by permission set name and their Contact.AccountId.
   * Used for issue notifications scoped to specific client accounts.
   */
  public List<User> selectActiveUsersByPermissionSetAndContactAccountIds(
    String permissionSetName,
    Set<Id> contactAccountIds,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(permissionSetName) || contactAccountIds == null || contactAccountIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Id IN (' +
          'SELECT AssigneeId ' +
          'FROM PermissionSetAssignment ' +
          'WHERE PermissionSet.Name = :p0' +
        ') ' +
        'AND IsActive = true ' +
        'AND Email != null ' +
        'AND Contact.AccountId IN :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ permissionSetName, contactAccountIds });
  }

    public List<User> selectHealthAndSafetyByAccountId(
    Set<Id> accountIds,
    VenlinkDatabase.API db
  ) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE IsActive = TRUE ' +
        'AND Id IN (SELECT AssigneeId FROM PermissionSetAssignment ' +
        'WHERE PermissionSet.Name = :p1) ' +
        'AND AccountId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { accountIds, 'Health_and_Safety' });
  }

  public List<User> selectByAccountIdAndProfileName(
    Set<Id> accIds,
    String profileName,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Profile.Name = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { accIds, profileName });
  }

  public List<User> selectActiveUsersByPermissionSetName(
    String permissionSetName,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(permissionSetName)) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Id IN (' +
          'SELECT AssigneeId ' +
          'FROM PermissionSetAssignment ' +
          'WHERE PermissionSet.Name = :p0' +
        ') ' +
        'AND IsActive = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<String>{ permissionSetName });
  }

  public List<User> selectActiveSystemAdministratorsByEmail(
    String email,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(email)) {
      return new List<User>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Email = :p0 ' +
        'AND IsActive = true ' +
        'AND (UserType = :p1 OR Profile.Name LIKE :p2) ' +
        'LIMIT 50',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { email, 'Standard', '%System Administrator%' });
  }

  public List<User> selectActiveSystemAdministrators(VenlinkDatabase.API db) {
    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE IsActive = true ' +
        'AND (UserType = :p0 OR Profile.Name LIKE :p1) ' +
        'LIMIT 50',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new Object[] { 'Standard', '%System Administrator%' });
  }

  public interface API {
    List<User> selectById(Set<Id> userIds, VenlinkDatabase.API db);
     List<User> selectHealthAndSafetyByAccountId(
      Set<Id> accountIds,
      VenlinkDatabase.API db
    );
    List<User> selectActiveUsersById(Set<Id> userIds, VenlinkDatabase.API db);
    List<User> selectByContactId(Set<Id> contactIds, VenlinkDatabase.API db);
    List<User> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db);

    List<User> selectByAccountIdWithFilterClause(
      Set<Id> accIds,
      String filterClause,
      VenlinkDatabase.API db
    );
    List<User> selectByManagerId(Set<Id> managerIds, VenlinkDatabase.API db);
    List<User> selectAllId(Set<Id> userIds, VenlinkDatabase.API db);
    List<User> selectByAccountIdAndProfileName(
      Set<Id> accIds,
      String profileName,
      VenlinkDatabase.API db
    );
    List<User> selectActiveUsersByPermissionSetName(
      String permissionSetName,
      VenlinkDatabase.API db
    );
    List<User> selectActiveSystemAdministratorsByEmail(
      String email,
      VenlinkDatabase.API db
    );
    List<User> selectActiveSystemAdministrators(VenlinkDatabase.API db);
     List<User> selectActiveUsersByPermissionSetAndContactAccountIds(
      String permissionSetName,
      Set<Id> contactAccountIds,
      VenlinkDatabase.API db
    );
  }
}