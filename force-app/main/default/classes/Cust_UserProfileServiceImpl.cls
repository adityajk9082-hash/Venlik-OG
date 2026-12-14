public without sharing class Cust_UserProfileServiceImpl implements Cust_UserProfileService.API {
  public Cust_UserProfileServiceImpl() {
  }

  public UserWrapper getUserProfileDetails(String userId) {
    UserWrapper userWrapper = null;
    List<User> userDetails = UserSelector.newInstance()
      .selectById(
        new Set<Id>{ userId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (userDetails != null && !userDetails.isEmpty()) {
      User user = userDetails[0];
      userWrapper = new UserWrapper(user);
    }
    return userWrapper;
  }
  public User updateUserProfileInformation(UserWrapper userInformation) {
    if (userInformation == null || userInformation.userId == null) {
      throw new IllegalArgumentException(
        'UserWrapper or User ID cannot be null'
      );
    }

    // Prepare and update User record
    User userdata = new User(Id = userInformation.userId);

    if (userInformation.title != null)
      userdata.Title = userInformation.title;
    if (userInformation.email != null)
      userdata.Email = userInformation.email;
    if (userInformation.firstName != null)
      userdata.FirstName = userInformation.firstName;
    if (userInformation.lastName != null)
      userdata.LastName = userInformation.lastName;
    if (userInformation.emailToSalesforce != null)
      userdata.Email_to_Salesforce__c = userInformation.emailToSalesforce;
    if (userInformation.phone != null)
      userdata.Phone = userInformation.phone;
    if (userInformation.mobilePhone != null)
      userdata.MobilePhone = userInformation.mobilePhone;
    if (userInformation.aboutMe != null)
      userdata.AboutMe = userInformation.aboutMe;
    if (userInformation.street != null)
      userdata.Street = userInformation.street;
    if (userInformation.city != null)
      userdata.City = userInformation.city;
    if (userInformation.state != null)
      userdata.State = userInformation.state;
    if (userInformation.postalCode != null)
      userdata.PostalCode = userInformation.postalCode;
    if (userInformation.department != null)
      userdata.Department = userInformation.department;
    // Update ManagerId - this will be set explicitly when manager is selected or cleared
    if (userInformation.managerId != null) {
       List<User> userDetails = [SELECT Id , ManagerId FROM User WHERE Id = :userInformation.managerId LIMIT 1];
      if ( userDetails[0].ManagerId == userInformation.userId) {
        Venlink_Request_Approver__c vra = new Venlink_Request_Approver__c();
        vra.Requester__c = userInformation.userId;
        vra.Approver__c = userInformation.managerId;
        insert vra;
          userdata.ManagerId = null;
      }
      else {
      userdata.ManagerId = userInformation.managerId;
      }
    }
    else if (userInformation.managerName == null) // If both managerId and managerName are null, clear the manager
      userdata.ManagerId = null; 

    if (userInformation.isApproverItself != null)
      userdata.Is_Approver_Itself__c = userInformation.isApproverItself;
    if (userInformation.isActive != null)
      userdata.IsActive = userInformation.isActive;

    update userdata;

    // Return early if the user is deactivated
    if (userInformation.isActive == false) {
      return userdata;
    }

    // Enqueue a Queueable Job to update Contact asynchronously
    System.enqueueJob(new UpdateContactJob(userInformation));

    return userdata;
  }

  public class UpdateContactJob implements Queueable {
    private UserWrapper userInformation;

    public UpdateContactJob(UserWrapper userInformation) {
      this.userInformation = userInformation;
    }

    public void execute(QueueableContext context) {
      // Retrieve related User details
      List<User> userDetails = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ userInformation.userId },
          VenlinkDatabase.getWithoutSharingInstance()
        );

      if (userDetails.isEmpty() || userDetails[0].ContactId == null) {
        return; // No related contact, exit early
      }

      // Prepare and update Contact record
      Contact contact = new Contact(Id = userDetails[0].ContactId);

      if (userInformation.requesterPermission != null)
        contact.Requester_Permission__c = userInformation.requesterPermission;
      if (userInformation.requesterapprovePermission != null)
        contact.Request_Approver_Permission__c = userInformation.requesterapprovePermission;
      if (userInformation.legalPermission != null)
        contact.Legal_Permission__c = userInformation.legalPermission;
      if (userInformation.adminPermission != null)
        contact.Admin_Permission__c = userInformation.adminPermission;
      if (userInformation.insurancePermission != null)
        contact.Insurance_Permission__c = userInformation.insurancePermission;
      if (userInformation.securityPermission != null)
        contact.Security_Permission__c = userInformation.securityPermission;
      if (userInformation.accountPermission != null)
        contact.Accounting_Permission__c = userInformation.accountPermission;
      if (userInformation.payablePermission != null)
        contact.Accounts_Payable_Permission__c = userInformation.payablePermission;

      update contact;
    }
  }

  public List<UserWrapper> saveNewUser(UserWrapper userInformation) {
         // Prepare and insert Contact record

    List<User> userDetails = UserSelector.newInstance()
    .selectById(
      new Set<Id>{ UserInfo.getUserId() },
      VenlinkDatabase.getWithoutSharingInstance()
    ); 

      Contact contact = new Contact();
      contact.AccountId = userDetails[0].AccountId;
      contact.FirstName = userInformation.firstName;
      contact.LastName = userInformation.lastName;
      contact.Email = userInformation.email;
      contact.Phone = userInformation.phone;
      contact.MobilePhone = userInformation.mobilePhone;
      contact.MailingStreet = userInformation.street;
      contact.MailingCity = userInformation.city;
      contact.MailingState = userInformation.state;
      contact.MailingPostalCode = userInformation.postalCode;
      contact.MailingCountry = userInformation.mailingCountry;
      if (userInformation.requesterPermission != null)
        contact.Requester_Permission__c = userInformation.requesterPermission;
      if (userInformation.requesterapprovePermission != null)
        contact.Request_Approver_Permission__c = userInformation.requesterapprovePermission;
      if (userInformation.legalPermission != null)
        contact.Legal_Permission__c = userInformation.legalPermission;
      if (userInformation.adminPermission != null)
        contact.Admin_Permission__c = userInformation.adminPermission;
      if (userInformation.insurancePermission != null)
        contact.Insurance_Permission__c = userInformation.insurancePermission;
      if (userInformation.securityPermission != null)
        contact.Security_Permission__c = userInformation.securityPermission;
      contact.Accounting_Permission__c = true;
      if (userInformation.payablePermission != null)
        contact.Accounts_Payable_Permission__c = userInformation.payablePermission;
      insert contact;
    System.enqueueJob(new SaveNewUserJob(userInformation,contact.Id));
    return new List<UserWrapper>();
  }

  public class SaveNewUserJob implements Queueable {
    private UserWrapper userInformation;
    private Id contactId;
    public SaveNewUserJob(UserWrapper userInformation,Id contactId) {
      this.userInformation = userInformation;
      this.contactId = contactId;
    }

    public void execute(QueueableContext context) {
      // Retrieve the current user's account ID
   
   List<User> userDetails = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
 

      // Prepare and insert User record
      User userdata = new User();
      userdata.ContactId = contactId;
      userdata.Title = userInformation.title;
      userdata.Email = userInformation.email;
      userdata.FirstName = userInformation.firstName;
      userdata.LastName = userInformation.lastName;
      userdata.Phone = userInformation.phone;
      userdata.MobilePhone = userInformation.mobilePhone;
      userdata.Department = userInformation.department;
      if (userInformation.managerId != null)
        userdata.ManagerId = userInformation.managerId;
      if (userInformation.isApproverItself != null)
        userdata.Is_Approver_Itself__c = userInformation.isApproverItself;
      userdata.IsActive = userInformation.isActive;

      // Set required fields
      userdata.Username = userInformation.email;
      userdata.Alias = userInformation.firstName.substring(0, Math.min(userInformation.firstName.length(), 5));
      userdata.TimeZoneSidKey = 'America/Los_Angeles'; 
      userdata.LocaleSidKey = 'en_US'; 
      userdata.EmailEncodingKey = 'UTF-8'; 
      userdata.ProfileId = userDetails[0].ProfileId; 
      userdata.LanguageLocaleKey = 'en_US'; 
      insert userdata;
      System.debug('userdataId----------------------------: ' + userdata);
      UserWrapper userWrappers = new UserWrapper();
      userWrappers.userId = userdata.Id;
      String profileName = userDetails[0].Profile.Name;

      String permissionSetName = '';

      if(profileName == 'Venlink Customer Portal User') {
        permissionSetName = 'VenlinkCustomerPortalAccess';
      } else if (profileName == 'Venlink Customer Portal User Lite') {
        permissionSetName = 'VenlinkCustomerPortalAccessLite';
      } 

      PermissionSet permissionSet = [SELECT Id FROM PermissionSet WHERE Name =:permissionSetName LIMIT 1];
      
      PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(
          AssigneeId = userdata.Id,
          PermissionSetId = permissionSet.Id
      );

      insert permissionSetAssignment;
      
        if (userdata.IsActive) {
        System.resetPassword(userdata.Id, true);
        }      
        
        Cust_UserPermissionService.updateUserPermission(userdata.Id);

      System.debug(
        'userWrappersUserId----------------------------: ' + userWrappers
      );
    }
  }
}