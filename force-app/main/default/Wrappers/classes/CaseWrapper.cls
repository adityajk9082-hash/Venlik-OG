/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-22-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class CaseWrapper {
  @AuraEnabled
  public String accountName { get; set; }
  @AuraEnabled
  public String subject { get; set; }
  @AuraEnabled
  public String description { get; set; }
  @AuraEnabled
  public Case caseRecord { get; set; }
  @AuraEnabled
  public String contactEmail { get; set; }
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String contactId { get; set; }
  @AuraEnabled
  public List<String> documentIds { get; set; }
  @AuraEnabled
  public Datetime deadline { get; set; }
  @AuraEnabled
  public String action { get; set; }
  @AuraEnabled
  public String comments { get; set; }
  @AuraEnabled
  public String recordType { get; set; }
  @AuraEnabled
  public String contactName { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String type { get; set; }
  @AuraEnabled
  public String caseId { get; set; }
  @AuraEnabled
  public String origin { get; set; }
  @AuraEnabled
  public DateTime CreatedDate { get; set; }
  @AuraEnabled
  public String timelineTrackerId { get; set; }
  @AuraEnabled
  public String parentId { get; set; }
  @AuraEnabled
  public String ownerName { get; set; }
  @AuraEnabled
  public String ownerId { get; set; }
  @AuraEnabled
  public String subType { get; set; }

  public CaseWrapper() {}

  public CaseWrapper(Case caseRecord, Account vendor) {
    this.accountName = caseRecord.Account.Name;
    this.caseRecord = caseRecord;
    this.contactEmail = caseRecord.Contact.Email;
    this.contactName = caseRecord.Contact.Name;
    this.contactId = caseRecord.ContactId;
    this.status = caseRecord.Status;
    this.type = caseRecord.Type;
    this.subType = caseRecord.Subtype__c;
    this.subject = caseRecord.Subject;
    this.description = caseRecord.description;
    this.caseId = caseRecord.Id;
    this.accountId = caseRecord.AccountId;
    this.deadline = caseRecord.ClosedDate;
    this.action = caseRecord.Corrective_Actions__c;
    this.comments = caseRecord.Comments;
    this.timelineTrackerId = caseRecord.Timeline_Tracker__c;
    this.parentId = caseRecord.ParentId;
    this.ownerId = caseRecord.OwnerId;
  }

  public CaseWrapper(Case caseRecord) {
    this.accountName = caseRecord.Account.Name;
    this.caseRecord = caseRecord;
    this.contactEmail = caseRecord.Contact.Email;
    this.contactName = caseRecord.Contact.Name;
    this.status = caseRecord.Status;
    this.type = caseRecord.Type;
    this.caseId = caseRecord.Id;
    this.CreatedDate = caseRecord.CreatedDate;
    this.origin = caseRecord.Origin;
    this.timelineTrackerId = caseRecord.Timeline_Tracker__c;
    this.parentId = caseRecord.ParentId;
    this.ownerId = caseRecord.OwnerId;

  }
}
