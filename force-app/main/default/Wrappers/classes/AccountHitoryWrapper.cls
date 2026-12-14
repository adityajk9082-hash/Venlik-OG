public class AccountHitoryWrapper {
  @AuraEnabled
  public String Id { get; set; }
  @AuraEnabled
  public String Name { get; set; }
  @AuraEnabled
  public String Field { get; set; }
  @AuraEnabled
  public Object OldValue { get; set; }
  @AuraEnabled
  public Object NewValue { get; set; }
  @AuraEnabled
  public String CreatedBy { get; set; }
  @AuraEnabled
  public String AccountId { get; set; }
  @AuraEnabled
  public DateTime CreatedDate { get; set; }
  @AuraEnabled
  public List<Object> HistoryData { get; set; }
  @AuraEnabled
  public List<Object> caseRecords { get; set; }
  @AuraEnabled
  public List<Object> taskRecords { get; set; }
  @AuraEnabled
  public List<Object> emailRecords { get; set; }
    @AuraEnabled
  public String fieldLabel { get; set; }

  public AccountHitoryWrapper(Account accHistoryRecord) {
    this.Id = accHistoryRecord.Id;
    this.Name = accHistoryRecord.Name;
    this.HistoryData = new List<Object>();
    this.caseRecords = new List<Object>();
    this.taskRecords = new List<Object>();
    this.emailRecords = new List<Object>();
    //this.emailRecords = new List<Object> ();

    for (AccountHistory accHistories : accHistoryRecord.Histories) {
      this.HistoryData.add(accHistories);
      // this.HistoryData.add(accHistories.NewValue);
      // this.HistoryData.add(accHistories.CreatedBy);
      // this.HistoryData.add(accHistories.CreatedDate);
    }

    for (Case caseRecords : accHistoryRecord.Cases) {
      this.caseRecords.add(caseRecords);
      // this.caseRecords.add(caseRecords.Type);
      // this.caseRecords.add(caseRecords.Account.Account_Status__c);
      // this.caseRecords.add(caseRecords.CreatedDate);
    }

    for (Task taskRecords : accHistoryRecord.Tasks) {
      this.taskRecords.add(taskRecords);
      // this.caseRecords.add(taskRecords.Status);
      // this.caseRecords.add(taskRecords.ActivityDate);
      //this.caseRecords.add(taskRecords.CreatedDate);
    }
    for (EmailMessage emails : accHistoryRecord.Emails) {
      this.emailRecords.add(emails.FromAddress);
      this.emailRecords.add(emails.ToAddress);
      this.emailRecords.add(emails.Id);
    }
  }

  public AccountHitoryWrapper(AccountHistory history){
    this.Id = history.Id;
    this.Field = history.Field;
    this.OldValue = history.OldValue;
    this.NewValue = history.NewValue;
    this.createdBy = history.CreatedBy.FirstName + ' ' + history.CreatedBy.LastName;
    this.CreatedDate = history.CreatedDate;
    this.fieldLabel = (String)history.get('la');
    this.AccountId = history.AccountId;
  }
}
