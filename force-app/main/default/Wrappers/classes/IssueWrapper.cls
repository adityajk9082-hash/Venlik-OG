public with sharing class IssueWrapper {
    @AuraEnabled
    public String templateKey { get; set; }
    @AuraEnabled
    public Id issueId { get; set; }
    @AuraEnabled
    public String timelineTrackerId { get; set; }
    @AuraEnabled
    public String caseId { get; set; }
    @AuraEnabled
    public String issueStatus { get; set; }
    @AuraEnabled
    public String issueComments { get; set; }
    @AuraEnabled
    public Date deadlineDate { get; set; }
    @AuraEnabled
    public DateTime issueCreatedDate { get; set; }
    @AuraEnabled
    public String issueType { get; set; }
    @AuraEnabled
    public String issueVendorAccountId { get; set; }
    @AuraEnabled
    public String issueVendorAccount { get; set; }
    @AuraEnabled
    public String issueVendorPrimaryContact { get; set; }
    @AuraEnabled
    public String issueVendorPrimaryEmail { get; set; }
    @AuraEnabled
    public String correctiveActions { get; set; }
    @AuraEnabled
    public String agreementId { get; set; }
    @AuraEnabled
    public String insuranceId { get; set; }
    @AuraEnabled
    public String vendorRequestId { get; set; }
    @AuraEnabled
    public String issueName { get; set; }
    @AuraEnabled
    public String issueCategory { get; set; }
    @AuraEnabled
    public String assessments { get; set; }
    @AuraEnabled
    public String subject { get; set; }
    @AuraEnabled
    public Date resolvedDate { get; set; }
    @AuraEnabled
    public String resolvedBy { get; set; }
    @AuraEnabled
    public Integer daysSinceCreated { get; set; }
    @AuraEnabled
    public String insuranceName { get; set; }
    @AuraEnabled
    public String agreementName { get; set; }
    @AuraEnabled
    public List<Task> tasks { get; set; }
    @AuraEnabled
    public String taskSubject { get; set; }
    @AuraEnabled
    public Id childAccountId { get; set; }
    @AuraEnabled
    public Boolean canOverride { get; set; }
    @AuraEnabled
    public String description { get; set; }

    public IssueWrapper() {

    }

    public IssueWrapper(Issue__c issue) {
        this.issueId = issue.Id;
        this.timelineTrackerId = issue.Timeline_Tracker__c;
        this.caseId = issue.Case__c;
        this.issueStatus = issue.Issue_Status__c;
        this.issueComments = issue.Comments__c;
        this.issueCreatedDate = issue.CreatedDate;
        this.issueType = issue.Issue_Type__c;
        this.deadlineDate = issue.Deadline__c;
        this.issueVendorAccount = issue.Vendor_Account__r.Name;
        this.issueVendorAccountId = issue.Vendor_Account__c;
        this.insuranceId = issue.Insurance__c;
        this.agreementId = issue.Agreement__c;
        this.issueVendorPrimaryContact = issue.Vendor_Account__r.Vendor_Request__r.First_Name__c +' ' + issue.Vendor_Account__r.Vendor_Request__r.Last_Name__c;
        this.issueVendorPrimaryEmail = issue.Vendor_Account__r.Vendor_Request__r.Email__c;
        this.correctiveActions = issue.Corrective_Actions__c;
        this.issueName = issue.Name;
        this.daysSinceCreated = issue.CreatedDate.date().daysBetween(Date.today());
        this.issueCategory = issue.Issue_category__c;
        this.assessments = issue.Assessment__c;
        this.subject = issue.Subject__c;
        this.resolvedBy =  issue.Resolved_By__c;
        this.resolvedDate = issue.Date_Resolved__c;
        this.insuranceName = issue.Insurance__r.Name;
        this.agreementName = issue.Agreement__r.ContractNumber;
        this.tasks = issue.Tasks;
        this.canOverride = false;
        this.description = issue.Description__c;

    }

    public IssueWrapper(Account vendor, String type, String issueCategory, String assessments, String subject, String agreement, String insurance) {
        this.issueVendorAccountId = vendor.Id;
        this.issueType = type; 
        this.issueCategory = issueCategory;
        this.assessments = assessments;
        this.subject = subject;
        this.insuranceId = insurance;
        this.agreementId = agreement;
    }

    public Issue__c toIssueRecord() {
        Issue__c issue = new Issue__c();
        issue.Vendor_Account__c = this.issueVendorAccountId;
        issue.Issue_Type__c = this.issueType;
        issue.Issue_category__c = this.issueCategory;
        if(this.assessments != null) issue.Assessment__c = this.assessments;
        issue.Subject__c = this.subject;
        if(this.insuranceId != null) issue.Insurance__c = this.insuranceId;
        if(this.agreementId != null) issue.Agreement__c = this.agreementId;
        return issue;
    }

    public class IssueGroupWrapper {
        @AuraEnabled public String category;
        @AuraEnabled public List<IssueTypeWrapper> types;

        public IssueGroupWrapper(String category, List<IssueTypeWrapper> types) {
            this.category = category;
            this.types = types;
        }
    }

    public class IssueTypeWrapper {
        @AuraEnabled public String type;
        @AuraEnabled public Integer total;

        public IssueTypeWrapper(String type, Integer total) {
            this.type = type;
            this.total = total;
        }
    }

}