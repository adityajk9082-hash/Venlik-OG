/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-16-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class BActionItemsWrapper {
  @AuraEnabled
  public String actionItemId { get; set; }
  @AuraEnabled
  public String whatid { get; set; }
  @AuraEnabled
  public String whatName { get; set; }
  @AuraEnabled
  public String CreatedByName { get; set; }
  @AuraEnabled
  public String ownerName { get; set; }
  @AuraEnabled
  public Integer total { get; set; }
  @AuraEnabled
  public String CreatedByEmail { get; set; }
  @AuraEnabled
  public String WhatEmail { get; set; }
  @AuraEnabled
  public DateTime CompletedDateTime { get; set; }
  @AuraEnabled
  public DateTime CreatedDate { get; set; }
  @AuraEnabled
  public String Status { get; set; }
  @AuraEnabled
  public String RequesterEmail { get; set; }
  @AuraEnabled
  public String RequesterName { get; set; }
  @AuraEnabled
  public String AccountRegistrationStatus { get; set; }
  @AuraEnabled
  public Integer daysSinceCreated { get; set; }
  @AuraEnabled
  public String onboardingStage { get; set; }
  @AuraEnabled
  public String completedBy { get; set; }
  @AuraEnabled
  public DateTime completedOn { get; set; }
  @AuraEnabled
  public String subject { get; set; }
  @AuraEnabled
  public String taskSubtype { get; set; }
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String description { get; set; }
  @AuraEnabled
  public String ownerId { get; set; }
  @AuraEnabled
  public Date activityDate { get; set; }
  @AuraEnabled
  public String whoName { get; set; }
  @AuraEnabled
  public String timelineTrackerId { get; set; }
  @AuraEnabled
  public List<AccountHistory> historyList { get; set; }
  @AuraEnabled
  public Boolean isSupportAutoTask { get; set; }
  @AuraEnabled
  public String Type { get; set; }
  @AuraEnabled
  public String issueCategory { get; set; }
  @AuraEnabled
  public String issueType { get; set; }
  @AuraEnabled
  public String issueSubject { get; set; }
   @AuraEnabled
 public Boolean showButton { get; set; }
  @AuraEnabled
 public String customerProvidesOnboardingDocs { get; set; }
  @AuraEnabled
 public String healthSafetyVerificationRequired { get; set; }
  @AuraEnabled
 public String cyberSecurityVerificationRequired { get; set; }
  @AuraEnabled
 public Boolean isParentAccount { get; set; }
  @AuraEnabled
 public String vendorAnswer1 { get; set; }
  @AuraEnabled
 public String responsibleParty { get; set; }
  @AuraEnabled
  public List<Map<String, String>> attachmentFiles { get; set; }

  public BActionItemsWrapper() {
  }
  
  public BActionItemsWrapper(Task task, Account targetAccount) {
    this.actionItemId = task.Id;
    this.whatid = task.WhatId;
    this.whatName = task.What.Name;
    this.RequesterEmail = task.Requester_Email__c;
    this.RequesterName = task.Requester_Name__c;
    this.CreatedByName = task.CreatedBy.FirstName + ' ' + task.CreatedBy.LastName;
    this.whatName = task.What.Name;
    this.accountId = task.AccountId;
    // if (task.Account.Vendor_ID__c != null) {
    //     this.OwnerName = task.Owner.Name.replace(task.Account.Vendor_ID__c, '');
    // } else {
    //     this.OwnerName = task.Owner.Name;
    // }   
    this.CreatedByEmail = task.CreatedBy.Email;
    this.WhatEmail = task.What.Email;
    this.CompletedDateTime = task.CompletedDateTime;
    this.CreatedDate = task.CreatedDate;
    this.Status = task.Status;
    this.AccountRegistrationStatus = task.Account.Registration_Status__c;
    this.daysSinceCreated = this.CreatedDate.date().daysBetween(Date.today());
    this.onboardingStage = task.Onboarding_Stage__c;
    if (task.Completed_By__c != null) {
      this.completedBy = task.Completed_By__r.FirstName + ' ' + task.Completed_By__r.LastName;
    }
    this.completedOn = task.Completed_On__c;
    this.subject = task.Subject;
    this.taskSubtype = task.TaskSubtype;
    this.description = task.Description;
    this.ownerId = task.OwnerId;
    this.activityDate = task.ActivityDate;
    this.whoName = task.Who.Name;
    this.Type = task.Type;
    if (task.Issue__c != null) {
      this.issueCategory = task.Issue__r.Issue_Category__c;
      this.issueType = task.Issue__r.Issue_Type__c;
    }

    // For Health & Safety / Cyber Security assessments, keep the original stricter logic.
    // For all other assessment types (or non-assessment tasks), show the button whenever
    // a targetAccount is present, regardless of Customer_Provides_Onboarding_Docs__c.
    Boolean isHealthOrCyber = this.issueCategory == 'Health and Safety' ||
                              this.issueCategory == 'Cyber Security & Data Protection' ||
                              this.issueCategory == 'Cyber Security';

    if (targetAccount != null) {
      if (isHealthOrCyber) {
        this.showButton = (targetAccount.RecordType != null && targetAccount.RecordType.Name == 'Vendor Parent') ||
                          (targetAccount.Vendor_Type__r != null && targetAccount.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c == 'Yes');
      } else {
        // Other assessment types: show button for both Yes and No cases
        this.showButton = true;
      }
    } else {
      this.showButton = false;
    }
    this.issueSubject = task.Issue__r != null ? task.Issue__r.Subject__c : null;
    if (task.Issue__r != null && task.Issue__r.Timeline_Tracker__r != null && task.Issue__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Issue__r != null && task.Issue__r.Assessment__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Timeline_Tracker__c != null && task.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Timeline_Tracker__r.Responsible_Party__c;
    }
    // Fallback: for known task subjects where responsible party is a fixed business rule
    if (this.responsibleParty == null && task.Subject == 'Vendor Registration- Review and Complete Account Profile') {
      this.responsibleParty = 'Customer';
    }
    if (this.responsibleParty == null && task.Subject == 'Conduct Cyber Security Assessment') {
      this.responsibleParty = 'Venlink';
    }
    if (this.responsibleParty == null && task.Subject == 'Conduct Health and Safety Assessment') {
      this.responsibleParty = 'Venlink';
    }
    if(task.Account != null && task.Account.Vendor_Type__c != null &&  task.Account.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c != null){
      this.customerProvidesOnboardingDocs = task.Account.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c;
    }
    if(task.Account != null && task.Account.Vendor_Type__c != null){
      this.healthSafetyVerificationRequired = task.Account.Vendor_Type__r.Health_Safety_Verification_Required__c;
      this.cyberSecurityVerificationRequired = task.Account.Vendor_Type__r.Cyber_Security_Verification_Required__c;
    }
    // Check if this is a parent account (no ParentId or RecordType is Vendor_Parent)
    if(task.Account != null) {
      this.isParentAccount = (task.Account.ParentId == null || 
                              task.Account.RecordType?.DeveloperName == 'Vendor_Parent');
      this.vendorAnswer1 = task.Account.Answer_1__c;
    }

  }

  public BActionItemsWrapper(Task task, Account vendor , List<AccountHistory> historyList) {
    this.actionItemId = task.Id;
    this.whatid = task.WhatId;
    this.whatName = vendor.Name;
    this.RequesterEmail = task.Requester_Email__c;
    this.RequesterName = task.Requester_Name__c;
    this.showButton = task.Account != null && task.Account.Vendor_Type__r != null && task.Account.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c == 'Yes';
    this.CreatedByName = task.CreatedBy.FirstName + ' ' + task.CreatedBy.LastName;
    // if (task.Account.Vendor_ID__c != null) {
    //     this.OwnerName = task.Owner.Name.replace(task.Account.Vendor_ID__c, '');
    // } else {
    //     this.OwnerName = task.Owner.Name;
    // }
    this.CreatedByEmail = task.CreatedBy.Email;
    this.WhatEmail = task.What.Email;
    this.CompletedDateTime = task.CompletedDateTime;
    this.CreatedDate = task.CreatedDate;
    this.Status = task.Status;
    this.AccountRegistrationStatus = task.Account.Registration_Status__c;
    this.daysSinceCreated = this.CreatedDate.date().daysBetween(Date.today());
    this.onboardingStage = task.Onboarding_Stage__c;
    this.historyList = historyList;
    this.Type = task.Type;
    this.subject = task.Subject;
    this.isSupportAutoTask = task.Is_Support_Auto_Task__c;
    this.issueSubject = task.Issue__r != null ? task.Issue__r.Subject__c : null;
    if (task.Issue__r != null && task.Issue__r.Timeline_Tracker__r != null && task.Issue__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Issue__r != null && task.Issue__r.Assessment__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Timeline_Tracker__c != null && task.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Timeline_Tracker__r.Responsible_Party__c;
    }
    // Fallback: for known task subjects where responsible party is a fixed business rule
    if (this.responsibleParty == null && task.Subject == 'Vendor Registration- Review and Complete Account Profile') {
      this.responsibleParty = 'Customer';
    }
    if (this.responsibleParty == null && task.Subject == 'Conduct Cyber Security Assessment') {
      this.responsibleParty = 'Venlink';
    }
    if (this.responsibleParty == null && task.Subject == 'Conduct Health and Safety Assessment') {
      this.responsibleParty = 'Venlink';
    }
    if (task.Completed_By__c != null) {
      this.completedBy = task.Completed_By__r.FirstName + ' ' + task.Completed_By__r.LastName;
    }
    
    this.completedOn = task.Completed_On__c;
    String rejectedRegistrationStatus;
    String reactivatedRegistrationStatus;

    for (AccountHistory history : historyList) {
      if (history.Field == 'Account_Status__c' && history.NewValue == 'Canceled') {
          for (AccountHistory regHistory : historyList) {
              if (regHistory.Field == 'Registration_Status__c' && regHistory.CreatedDate <= history.CreatedDate) {
                  rejectedRegistrationStatus = String.valueOf(regHistory.NewValue);
              }
          }
          System.debug('Rejected Registration Status: ' + rejectedRegistrationStatus);
      }
      if (history.Field == 'Account_Status__c' && history.OldValue == 'Canceled') {
        Boolean registrationFound = false;
        for (AccountHistory regHistory : historyList) {
          if (regHistory.Field == 'Registration_Status__c' && regHistory.CreatedDate >= history.CreatedDate) {
              reactivatedRegistrationStatus = String.valueOf(regHistory.NewValue);
              registrationFound = true;
          }
        }
        if (registrationFound == false && this.AccountRegistrationStatus == 'Vendor Registration') {
          reactivatedRegistrationStatus = 'Vendor Registration (R)';
          this.AccountRegistrationStatus = reactivatedRegistrationStatus;
        }
        if (rejectedRegistrationStatus == 'Vendor Registration' && this.AccountRegistrationStatus == 'Vendor Registration') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Business Verification' && this.AccountRegistrationStatus == 'Business Verification') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Contract Negotiation' && this.AccountRegistrationStatus == 'Contract Negotiation') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Insurance Verification' && this.AccountRegistrationStatus == 'Insurance Verification') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Onboarding Complete' && this.AccountRegistrationStatus == 'Onboarding Complete') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }
        System.debug('Reactivated Registration Status: ' + reactivatedRegistrationStatus);
      }
    }
    if(task.Account != null && task.Account.Vendor_Type__c != null){
      this.healthSafetyVerificationRequired = task.Account.Vendor_Type__r.Health_Safety_Verification_Required__c;
      this.cyberSecurityVerificationRequired = task.Account.Vendor_Type__r.Cyber_Security_Verification_Required__c;
    }
    // Check if this is a parent account (no ParentId or RecordType is Vendor_Parent)
    if(task.Account != null) {
      this.isParentAccount = (task.Account.ParentId == null || 
                              task.Account.RecordType?.DeveloperName == 'Vendor_Parent');
      this.vendorAnswer1 = task.Account.Answer_1__c;
    }

  }

  public BActionItemsWrapper(Task task, Vendor_Request__c vendor, List<AccountHistory> historyList) {
      this.subject = task.Subject;
    this.actionItemId = task.Id;
    this.whatid = task.WhatId;
    this.whatName = vendor.Account_Name__c;
    this.RequesterEmail = task.Requester_Email__c;
    this.showButton = task.Account.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c == 'Yes';
    this.RequesterName = task.Requester_Name__c;
    this.CreatedByName = task.CreatedBy.FirstName + ' ' + task.CreatedBy.LastName;
    // if (task.Account.Vendor_ID__c != null) {
    //     this.OwnerName = task.Owner.Name.replace(task.Account.Vendor_ID__c, '');
    // } else {
    //     this.OwnerName = task.Owner.Name;
    // }
    this.CreatedByEmail = task.CreatedBy.Email;
    this.WhatEmail = vendor.Email__c;
    this.CompletedDateTime = task.CompletedDateTime;
    this.CreatedDate = task.CreatedDate;
    this.Status = task.Status;
    this.isSupportAutoTask = task.Is_Support_Auto_Task__c;
    this.AccountRegistrationStatus = vendor.Request_Status__c;
    this.daysSinceCreated = this.CreatedDate.date().daysBetween(Date.today());
    this.onboardingStage = task.Onboarding_Stage__c;
     if (task.Completed_By__c != null) {
      this.completedBy = task.Completed_By__r.FirstName + ' ' + task.Completed_By__r.LastName;
    }
    this.issueSubject = task.Issue__r != null ? task.Issue__r.Subject__c : null;
    if (task.Issue__r != null && task.Issue__r.Timeline_Tracker__r != null && task.Issue__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Issue__r != null && task.Issue__r.Assessment__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r != null && task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Issue__r.Assessment__r.Timeline_Tracker__r.Responsible_Party__c;
    } else if (task.Timeline_Tracker__c != null && task.Timeline_Tracker__r.Responsible_Party__c != null) {
      this.responsibleParty = task.Timeline_Tracker__r.Responsible_Party__c;
    }
    // Fallback: for known task subjects where responsible party is a fixed business rule
    if (this.responsibleParty == null && task.Subject == 'Vendor Registration- Review and Complete Account Profile') {
      this.responsibleParty = 'Customer';
    }
    this.historyList = historyList;
    this.completedOn = task.Completed_On__c;
    String rejectedRegistrationStatus;
    String reactivatedRegistrationStatus;

    for (AccountHistory history : historyList) {
      if (history.Field == 'Account_Status__c' && history.NewValue == 'Canceled') {
          for (AccountHistory regHistory : historyList) {
              if (regHistory.Field == 'Registration_Status__c' && regHistory.CreatedDate <= history.CreatedDate) {
                  rejectedRegistrationStatus = String.valueOf(regHistory.NewValue);
              }
          }
          System.debug('Rejected Registration Status: ' + rejectedRegistrationStatus);
      }
      if (history.Field == 'Account_Status__c' && history.OldValue == 'Canceled') {
        Boolean registrationFound = false;
        for (AccountHistory regHistory : historyList) {
          if (regHistory.Field == 'Registration_Status__c' && regHistory.CreatedDate >= history.CreatedDate) {
              reactivatedRegistrationStatus = String.valueOf(regHistory.NewValue);
              registrationFound = true;
          }
        }
        if (registrationFound == false && this.AccountRegistrationStatus == 'Vendor Registration') {
          reactivatedRegistrationStatus = 'Vendor Registration (R)';
          this.AccountRegistrationStatus = reactivatedRegistrationStatus;
        }
        if (rejectedRegistrationStatus == 'Vendor Registration' && this.AccountRegistrationStatus == 'Vendor Registration') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Business Verification' && this.AccountRegistrationStatus == 'Business Verification') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Contract Negotiation' && this.AccountRegistrationStatus == 'Contract Negotiation') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Insurance Verification' && this.AccountRegistrationStatus == 'Insurance Verification') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }else if (rejectedRegistrationStatus == 'Onboarding Complete' && this.AccountRegistrationStatus == 'Onboarding Complete') {
            this.AccountRegistrationStatus = reactivatedRegistrationStatus + ' ' + '(R)';
        }
        System.debug('Reactivated Registration Status: ' + reactivatedRegistrationStatus);
      }
    }
    if(task.Account != null && task.Account.Vendor_Type__c != null){
      this.healthSafetyVerificationRequired = task.Account.Vendor_Type__r.Health_Safety_Verification_Required__c;
      this.cyberSecurityVerificationRequired = task.Account.Vendor_Type__r.Cyber_Security_Verification_Required__c;
    }
    // Check if this is a parent account (no ParentId or RecordType is Vendor_Parent)
    if(task.Account != null) {
      this.isParentAccount = (task.Account.ParentId == null || 
                              task.Account.RecordType?.DeveloperName == 'Vendor_Parent');
      this.vendorAnswer1 = task.Account.Answer_1__c;
    }
  }
}