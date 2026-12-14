public with sharing class TimelineTrackerWrapper {
    @AuraEnabled public Id trackerId { get; set; }
    @AuraEnabled public String trackerName { get; set; }
    @AuraEnabled public String customerAccountName { get; set; }
    @AuraEnabled public DateTime endDate { get; set; }
    @AuraEnabled public DateTime startDate { get; set; }
    @AuraEnabled public String responsibleParty { get; set; }
    @AuraEnabled public Decimal sequence { get; set; }
    @AuraEnabled public String status { get; set; }
    @AuraEnabled public String vendorAccountName { get; set; }
    @AuraEnabled public String title { get; set; }
    @AuraEnabled public String stage { get; set; }
    @AuraEnabled public Id vendorRequest { get; set; }
    @AuraEnabled public List<Case> cases { get; set; }
    @AuraEnabled public List<Object> enhancedCases { get; set; }
    @AuraEnabled public Map<Id, List<EmailMessage>> caseEmailsMap { get; set; }
    @AuraEnabled public String code { get; set; }
    @AuraEnabled public string LastModifiedBy { get; set; }
    @AuraEnabled public String LastModifiedByName { get; set; }
    @AuraEnabled public String lastStatusChangeBy { get; set; }
    @AuraEnabled public DateTime lastStatusChangeDate { get; set; }
    @AuraEnabled public String previousStatus { get; set; }
    @AuraEnabled public DateTime createdDate { get; set; }
    @AuraEnabled public Object createdBy { get; set; }
    @AuraEnabled public Timeline_Tracker__History trackerHistory { get; set; }
    @AuraEnabled public List<Object> parentCaseEmails { get; set; }
    @AuraEnabled public List<Object> enhancedTasks { get; set; }
    @AuraEnabled public List<Object> enhancedIssues { get; set; }
    @AuraEnabled public List<Object> enhancedAssessments { get; set; }
    @AuraEnabled public List<Object> enhancedEmails { get; set; }
    @AuraEnabled public String modifiedBy { get; set; }
    @AuraEnabled public String modifiedByName { get; set; }
    @AuraEnabled public DateTime modifiedDate { get; set; }
    @AuraEnabled public List<Contact> primaryContacts { get; set; }
    
    // Time calculation fields
    @AuraEnabled public Decimal businessHours { get; set; }
    @AuraEnabled public Decimal actualHours { get; set; }
    @AuraEnabled public Integer businessDays { get; set; }
    @AuraEnabled public String formattedBusinessHours { get; set; }
    @AuraEnabled public String formattedActualHours { get; set; }
    @AuraEnabled public Map<String, Object> timeCalculationSummary { get; set; }



    public TimelineTrackerWrapper() {
        this.caseEmailsMap = new Map<Id, List<EmailMessage>>();
        this.enhancedCases = new List<Object>();
        this.parentCaseEmails = new List<Object>();
        this.enhancedTasks = new List<Object>();
        this.enhancedIssues = new List<Object>();
        this.enhancedAssessments = new List<Object>();
        this.enhancedEmails = new List<Object>();
        this.primaryContacts = new List<Contact>();
        
        // Initialize time calculation fields
        this.businessHours = 0;
        this.actualHours = 0;
        this.businessDays = 0;
        this.formattedBusinessHours = '0h';
        this.formattedActualHours = '0h';
        this.timeCalculationSummary = new Map<String, Object>();
    }

    public TimelineTrackerWrapper(Timeline_Tracker__c tracker, List<Case> relatedCases) {
        this.trackerId = tracker.Id;
        this.trackerName = tracker.Name;
        this.customerAccountName = tracker.Customer_Account__r != null ? tracker.Customer_Account__r.Name : null;
        this.endDate = tracker.End_Date__c;
        this.startDate = tracker.Start_Date__c;
        this.responsibleParty = tracker.Responsible_Party__c;
        this.sequence = tracker.Sequence__c;
        this.status = tracker.Status__c;
        this.vendorAccountName = tracker.Vendor_Account__r != null ? tracker.Vendor_Account__r.Name : null;
        this.title = tracker.Title__c;
        this.stage = tracker.Stage__c;
        this.vendorRequest = tracker.Vendor_Request__c;
        this.cases = relatedCases != null ? relatedCases : new List<Case>();
        this.enhancedCases = new List<Object>();
        this.caseEmailsMap = new Map<Id, List<EmailMessage>>();
        this.parentCaseEmails = new List<Object>();
        this.enhancedTasks = new List<Object>();
        this.enhancedIssues = new List<Object>();
        this.enhancedEmails = new List<Object>();
        this.code = tracker.Code__c;
        this.LastModifiedBy = tracker.LastModifiedById;
        this.LastModifiedByName = tracker.LastModifiedBy.Name;
        this.createdDate = tracker.CreatedDate;
        this.createdBy = tracker.CreatedBy.Name;
        this.modifiedBy = tracker.Modified_By__c;
        this.modifiedByName = tracker.Modified_By__r != null ? tracker.Modified_By__r.Name : null;
        this.modifiedDate = tracker.Modified_Date__c;
        this.primaryContacts = new List<Contact>();
        
        // Set created date as default status change info (no history available in this constructor)
        this.lastStatusChangeBy = tracker.CreatedBy.Name;
        this.lastStatusChangeDate = tracker.CreatedDate;
        this.previousStatus = null;
        
        // Calculate time metrics
        calculateTimeMetrics(tracker);
    }
    
    // Method to calculate business hours, actual hours, and business days
    private void calculateTimeMetrics(Timeline_Tracker__c tracker) {
        DateTime startDateTime = tracker.Start_Date__c != null ? tracker.Start_Date__c : tracker.CreatedDate;
        DateTime endDateTime = tracker.End_Date__c != null ? tracker.End_Date__c : 
                              (tracker.Status__c == 'Completed' ? tracker.Modified_Date__c : DateTime.now());
        
        System.debug('TimelineTrackerWrapper calculateTimeMetrics for ' + tracker.Id + ': start=' + startDateTime + ', end=' + endDateTime);
        
        if (startDateTime != null && endDateTime != null) {
            try {
                // this.timeCalculationSummary = TimelineTrackerProcessor.getTimeCalculationSummary(startDateTime, endDateTime);
                this.businessHours = (Decimal) this.timeCalculationSummary.get('businessHours');
                this.actualHours = (Decimal) this.timeCalculationSummary.get('actualHours');
                this.businessDays = (Integer) this.timeCalculationSummary.get('businessDays');
                this.formattedBusinessHours = (String) this.timeCalculationSummary.get('formattedBusinessHours');
                this.formattedActualHours = (String) this.timeCalculationSummary.get('formattedActualHours');
                
                // Ensure businessHours is never null
                if (this.businessHours == null) {
                    this.businessHours = 0;
                }
                
                System.debug('TimelineTrackerWrapper calculated businessHours=' + this.businessHours + ', actualHours=' + this.actualHours);
            } catch (Exception e) {
                System.debug('Error in TimelineTrackerWrapper calculateTimeMetrics: ' + e.getMessage());
                this.businessHours = 0;
                this.actualHours = 0;
                this.businessDays = 0;
                this.formattedBusinessHours = '0h';
                this.formattedActualHours = '0h';
                this.timeCalculationSummary = new Map<String, Object>();
            }
        } else {
            System.debug('TimelineTrackerWrapper: startDateTime or endDateTime is null');
            this.businessHours = 0;
            this.actualHours = 0;
            this.businessDays = 0;
            this.formattedBusinessHours = '0h';
            this.formattedActualHours = '0h';
            this.timeCalculationSummary = new Map<String, Object>();
        }
    }

    public TimelineTrackerWrapper(Timeline_Tracker__c tracker, List<Case> relatedCases, Timeline_Tracker__History historyRecord) {
        this.trackerId = tracker.Id;
        this.trackerName = tracker.Name;
        this.customerAccountName = tracker.Customer_Account__r != null ? tracker.Customer_Account__r.Name : null;
        this.endDate = tracker.End_Date__c;
        this.startDate = tracker.Start_Date__c;
        this.responsibleParty = tracker.Responsible_Party__c;
        this.sequence = tracker.Sequence__c;
        this.status = tracker.Status__c;
        this.vendorAccountName = tracker.Vendor_Account__r != null ? tracker.Vendor_Account__r.Name : null;
        this.title = tracker.Title__c;
        this.stage = tracker.Stage__c;
        this.vendorRequest = tracker.Vendor_Request__c;
        this.cases = relatedCases != null ? relatedCases : new List<Case>();
        this.enhancedCases = new List<Object>();
        this.caseEmailsMap = new Map<Id, List<EmailMessage>>();
        this.parentCaseEmails = new List<Object>();
        this.enhancedTasks = new List<Object>();
        this.enhancedIssues = new List<Object>();
        this.enhancedEmails = new List<Object>();
        this.primaryContacts = new List<Contact>();
        this.code = tracker.Code__c;
        this.LastModifiedBy = tracker.LastModifiedById;
        this.LastModifiedByName = tracker.LastModifiedBy.Name;
        this.createdDate = tracker.CreatedDate;
        this.createdBy = tracker.CreatedBy;
        this.trackerHistory = historyRecord;
        this.modifiedBy = tracker.Modified_By__c;
        this.modifiedByName = tracker.Modified_By__r != null ? tracker.Modified_By__r.Name : null;
        this.modifiedDate = tracker.Modified_Date__c;

        // Calculate time metrics - THIS WAS MISSING!
        calculateTimeMetrics(tracker);
    }

    public TimelineTrackerWrapper(Id trackerId, Id vendorAccountId) {
        this.trackerId = trackerId;
        this.vendorAccountName = vendorAccountId != null ? String.valueOf(vendorAccountId) : null;
        this.enhancedCases = new List<Object>();
        this.caseEmailsMap = new Map<Id, List<EmailMessage>>();
        this.parentCaseEmails = new List<Object>();
        this.enhancedTasks = new List<Object>();
        this.enhancedIssues = new List<Object>();
        this.enhancedEmails = new List<Object>();
        this.primaryContacts = new List<Contact>();
        
        // Initialize time calculation fields
        this.businessHours = 0;
        this.actualHours = 0;
        this.businessDays = 0;
        this.formattedBusinessHours = '0h';
        this.formattedActualHours = '0h';
        this.timeCalculationSummary = new Map<String, Object>();
    }
}