public with sharing class NotesWrapper {
  @AuraEnabled
  public String id { get; set; }
  @AuraEnabled
  public String title { get; set; }
  @AuraEnabled
  public String textPreview { get; set; }
  @AuraEnabled
  public String createdBy { get; set; }
  @AuraEnabled
  public DateTime createdDate { get; set; }
  @AuraEnabled
  public String createdByFirstName { get; set; }
  @AuraEnabled
  public String createdByLastName { get; set; }
  @AuraEnabled
  public String createdByFullName { get; set; }
  @AuraEnabled
  public string content { get; set; }
  @AuraEnabled
  public string accountId { get; set; }

  public NotesWrapper() {
  }

  public NotesWrapper(Venlink_Note__c note) {
    this.id = note.Id;
    this.title = note.Title__c;
    this.textPreview = note.Body__c;
    this.createdBy = note.CreatedBy.Name;
    this.createdDate = note.CreatedDate;
    this.createdByFullName = note.CreatedBy.Name;
    this.content = note.Body__c;
    this.accountId = note.Account__c;
  }
}