public class UserWrapper {
  @AuraEnabled
  public Id userId { get; set; }
  @AuraEnabled
  public String name { get; set; }
  @AuraEnabled
  public String firstName { get; set; }
  @AuraEnabled
  public String lastName { get; set; }
  @AuraEnabled
  public String title { get; set; }
  @AuraEnabled
  public String managerName { get; set; }
  @AuraEnabled
  public Id managerId { get; set; }
  @AuraEnabled
  public String companyName { get; set; }
  @AuraEnabled
  public String department { get; set; }
  @AuraEnabled
  public String email { get; set; }
  @AuraEnabled
  public String emailToSalesforce { get; set; }
  @AuraEnabled
  public String phone { get; set; }
  @AuraEnabled
  public String mobilePhone { get; set; }
  @AuraEnabled
  public String aboutMe { get; set; }
  @AuraEnabled
  public String address { get; set; }
  @AuraEnabled
  public String usertype { get; set; }
  @AuraEnabled
  public String street { get; set; }
  @AuraEnabled
  public String city { get; set; }
  @AuraEnabled
  public String state { get; set; }
  @AuraEnabled
  public String postalCode { get; set; }
  @AuraEnabled
  public String facebook { get; set; }
  @AuraEnabled
  public String instagram { get; set; }
  @AuraEnabled
  public String linkedIn { get; set; }
  @AuraEnabled
  public String license { get; set; }
  @AuraEnabled
  public Boolean requesterPermission { get; set; }
  @AuraEnabled
  public Boolean requesterapprovePermission { get; set; }
  @AuraEnabled
  public Boolean isApproverItself { get; set; }
  @AuraEnabled
  public Boolean legalPermission { get; set; }
  @AuraEnabled
  public Boolean adminPermission { get; set; }
  @AuraEnabled
  public Boolean insurancePermission { get; set; }
  @AuraEnabled
  public Boolean securityPermission { get; set; }
  @AuraEnabled
  public Boolean accountPermission { get; set; }
  @AuraEnabled
  public Boolean payablePermission { get; set; }
  @AuraEnabled
  public String mailingCountry { get; set; }
  @AuraEnabled
  public String profileId { get; set; }
  @AuraEnabled
  public Address mailingAddress { get; set; }
  @AuraEnabled
  public Boolean isActive { get; set; }
  @AuraEnabled
  public String username { get; set; }
  @AuraEnabled
  public String alias { get; set; }
  @AuraEnabled
  public String timeZoneSidKey { get; set; }
  @AuraEnabled
  public String localeSidKey { get; set; }
  @AuraEnabled
  public String emailEncodingKey { get; set; }
  @AuraEnabled
  public String languageLocaleKey { get; set; }
  @AuraEnabled
  public String accountId { get; set; }

  public UserWrapper() {
  }

  public UserWrapper(User user) {
    this.userId = user.Id;
    this.firstName = user.FirstName;
    this.lastName = user.LastName;
    this.name = user.FirstName + ' ' + user.LastName;
    this.title = user.Title;
    this.username = user.Username;
    this.profileId = user.Profile.Name;
    this.managerName = user.Manager != null ? user.Manager.Name : null;
    this.managerId = user.ManagerId;
    this.emailToSalesforce = user.Email_to_Salesforce__c;
    this.companyName = user.CompanyName;
    this.department = user.Department;
    this.email = user.Email;
    this.phone = user.Phone;
    this.license = user.Profile.UserLicense.Name;
    this.mobilePhone = user.MobilePhone;
    this.aboutMe = user.aboutMe;
    this.usertype = user.UserType;
    this.facebook = user.Contact.Facebook__c;
    this.instagram = user.Contact.Instagram__c;
    this.linkedIn = user.Contact.LinkedIn__c;
    this.requesterPermission = user.Contact.Requester_Permission__c;
    this.requesterapprovePermission = user.Contact.Request_Approver_Permission__c;
    this.isApproverItself = user.Is_Approver_Itself__c;
    this.legalPermission = user.Contact.Legal_Permission__c;
    this.adminPermission = user.Contact.Admin_Permission__c;
    this.insurancePermission = user.Contact.Insurance_Permission__c;
    this.securityPermission = user.Contact.Security_Permission__c;
    this.accountPermission = user.Contact.Accounting_Permission__c;
    this.mailingCountry = user.Contact.MailingCountry;
    this.mailingAddress = user.Contact.MailingAddress;
    this.payablePermission = user.Contact.Accounts_Payable_Permission__c;
    this.accountId = user.AccountId;
    this.address =
      (user.Contact.MailingCountry != null ? user.street + ', ' : '') +
      (user.city != null ? user.city + ', ' : '') +
      (user.state != null ? user.state + ' ' : '') +
      (user.postalCode != null ? user.postalCode : '');
    this.isActive = user.IsActive;
  }
}