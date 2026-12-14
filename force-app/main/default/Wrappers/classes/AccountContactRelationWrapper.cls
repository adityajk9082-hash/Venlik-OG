public with sharing class AccountContactRelationWrapper {

  @AuraEnabled
  public Id contactId { get; set; }
  @AuraEnabled
  public String firstName { get; set; }
  @AuraEnabled
  public String lastName { get; set; }
  @AuraEnabled
  public String contactName { get; set; }
  @AuraEnabled
  public String title { get; set; }
  @AuraEnabled
  public String email { get; set; }
  @AuraEnabled
  public String phone { get; set; }
  @AuraEnabled
  public String contactType { get; set; }
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String accountStatus { get; set; }
  @AuraEnabled
  public Boolean isActive { get; set; }
  public AccountContactRelationWrapper() {
  }
   public AccountContactRelationWrapper(AccountContactRelation AccountContactRelation) {
    this.contactId = AccountContactRelation.contact.Id;
    this.contactName = AccountContactRelation.contact.Name;
    this.firstName = AccountContactRelation.contact.FirstName;
    this.lastName = AccountContactRelation.contact.LastName;
    this.email = AccountContactRelation.contact.Email;
    this.phone = AccountContactRelation.contact.Phone;
    this.contactType = AccountContactRelation.Contact_Type__c;
    this.title = AccountContactRelation.contact.Title;
    this.accountId = AccountContactRelation.AccountId;
    this.isActive = AccountContactRelation.IsActive;
  }
}