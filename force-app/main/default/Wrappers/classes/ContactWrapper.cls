/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-23-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class ContactWrapper {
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
  public String vendorAccountId { get; set; }
  @AuraEnabled
  public String accountStatus { get; set; }
  @AuraEnabled
  public Boolean isActive { get; set; }
  @AuraEnabled
  public Boolean isUpdate { get; set; }
  @AuraEnabled
  public Boolean associationOnly { get; set; }
  public ContactWrapper() {
  }
  public ContactWrapper(Contact contact) {
    this.contactId = contact.Id;
    this.contactName = contact.Name;
    this.email = contact.Email;
    this.phone = contact.Phone;
    // this.contactType = contact.Contact_Type__c;
    this.title = contact.Title;
    this.firstName = contact.FirstName;
    this.lastName = contact.LastName;
    // this.isActive = contact.Active__c;
    this.accountId = contact.AccountId;
    this.accountStatus = contact.Account.Account_Status__c;
  }
}
