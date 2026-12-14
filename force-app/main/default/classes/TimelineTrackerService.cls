public with sharing class TimelineTrackerService {

    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('TimelineTrackerProcessor').newInstance();

            return Instance;
        }
        set;
    }

    private static API getService() {
        return Instance;
    }

    public static void cloneTemplateRecords(Id clientAccountId, Id requestId) {
        getService().cloneTemplateRecords(clientAccountId, requestId);
    }

    public static void updateVendorAccount(Id vendorRequestId, Id newAccountId) {
        getService().updateVendorAccount(vendorRequestId, newAccountId);
    }

    @AuraEnabled
    public static Map<String, Object> getActualRecords(Id accountId) {
        return getService().getActualRecords(accountId);
    }

    @AuraEnabled
    public static List<EmailMessage> getEmailMessages(Id caseId) {
        return getService().getEmailMessages(caseId);
    }

    @AuraEnabled
    public static List<EmailMessage> getEmailMessagesByIssueId(Id issueId) {
        return getService().getEmailMessagesByIssueId(issueId);
    }

    @AuraEnabled
    public static List<Timeline_Tracker__c> checkTimelineRecordsExist(Id accountId) {
        return getService().checkTimelineRecordsExist(accountId);
    }

    @AuraEnabled
    public static void updateTimelineTrackerStatus(Id timelineTrackerId, String status) {
        getService().updateTimelineTrackerStatus(timelineTrackerId, status);
    }

    @AuraEnabled
    public static void processTimelineTrackers(Id parentId, List<String> currentStepCodes, List<String> nextStepCodes) {
        getService().processTimelineTrackers(parentId, currentStepCodes, nextStepCodes);
    }

    @AuraEnabled
    public static void markTaskAsComplete(Id taskId) {
        getService().markTaskAsComplete(taskId);
    }

    @AuraEnabled
    public static void markTaskAsIncomplete(Id taskId) {
        getService().markTaskAsIncomplete(taskId);
    }

 
    public static void createVenLinkTasks(Set<Id> accountIds) {
        getService().createVenLinkTasks(accountIds);
    }

    public static void createAssessmentRecords(Set<Id> accountIds) {
        getService().createAssessmentRecords(accountIds);
    }

    public static void updateTimelineTrackerOnAssessmentCompletion(List<Assessments__c> assessments, Map<Id, Assessments__c> oldMap) {
        getService().updateTimelineTrackerOnAssessmentCompletion(assessments, oldMap);
    }
    
    @AuraEnabled
    public static Map<String,Object> getContactName(Id issueId) {
        return getService().getContactName(issueId);
    } 

    public static Map<String, Object> markIssueAsComplete(String recordId) {
       return getService().markIssueAsComplete(recordId);
    }

    public static Map<String, Object> validateTimelineTrackerCompletion(Id timelineTrackerId) {
        return getService().validateTimelineTrackerCompletion(timelineTrackerId);
    }

    public static Map<String, Object> validateTaskCompletion(Id taskId) {
        return getService().validateTaskCompletion(taskId);
    }

    @AuraEnabled
    public static void markTimelineTrackerAsIncomplete(Id timelineTrackerId) {
        getService().markTimelineTrackerAsIncomplete(timelineTrackerId);
    }

    @AuraEnabled
    public static String startStageManually(Id accountId, String stageName, List<String> stageStepCodes) {
        return getService().startStageManually(accountId, stageName, stageStepCodes);
    }
    
    @AuraEnabled
    public static Map<String, Object> calculateTimeMetricsForLists(Id accountId) {
        return getService().calculateTimeMetricsForLists(accountId);
    }
    
    public static Decimal calculateBusinessHours(DateTime startDateTime, DateTime endDateTime) {
        return TimelineTrackerProcessor.calculateBusinessHours(startDateTime, endDateTime);
    }
    
    public static Decimal calculateActualHours(DateTime startDateTime, DateTime endDateTime) {
        return TimelineTrackerProcessor.calculateActualHours(startDateTime, endDateTime);
    }
    
    public static Integer calculateBusinessDays(DateTime startDateTime, DateTime endDateTime) {
        return TimelineTrackerProcessor.calculateBusinessDays(startDateTime, endDateTime);
    }
    
    public static String formatHours(Decimal hours) {
        return TimelineTrackerProcessor.formatHours(hours);
    }
    
    public static Map<String, Object> getTimeCalculationSummary(DateTime startDateTime, DateTime endDateTime) {
        return TimelineTrackerProcessor.getTimeCalculationSummary(startDateTime, endDateTime);
    }
     /**
     * Overrides a conflict of interest issue by updating its status and adding comments
     * @param issueId The ID of the issue to override
     * @param overrideReason The reason for the override
     */
    @AuraEnabled
    public static void overrideConflictOfInterestIssue(Id issueId, String overrideReason) {
        getService().overrideConflictOfInterestIssue(issueId, overrideReason);
    }

    /**
     * Validates if the conflict of interest issue can be overridden (all action items complete)
     * @param issueId The ID of the issue to validate
     * @return Map containing canOverride boolean and message string
     */
    @AuraEnabled
    public static Map<String, Object> validateConflictOfInterestOverride(Id issueId) {
        return getService().validateConflictOfInterestOverride(issueId);
    }

    /**
     * Completes the REQUEST_INSURANCE_COVERAGE timeline tracker when Certificial Request ID is obtained
     * @param vendorAccountId The vendor account ID
     * @param certificialRequestId The Certificial Request ID obtained from enrollment response
     */
    public static void completeInsuranceCoverageRequest(Id vendorAccountId, String certificialRequestId) {
        TimelineTrackerProcessor.completeInsuranceCoverageRequest(vendorAccountId, certificialRequestId);
    }


    /**
     * Generic method to complete any timeline tracker by code
     * @param vendorAccountId The vendor account ID
     * @param timelineTrackerCode The timeline tracker code to complete
     */
    public static void completeTimelineTrackerByCode(Id vendorAccountId, String timelineTrackerCode) {
        TimelineTrackerProcessor.completeTimelineTrackerByCode(vendorAccountId, timelineTrackerCode);
    }

    // Define the API interface all processors must implement
    public interface API {
        void cloneTemplateRecords(Id clientAccountId, Id requestId);
        void updateVendorAccount(Id vendorRequestId, Id newAccountId);
        Map<String,Object> getContactName(Id issueId);
        Map<String, Object> getActualRecords(Id accountId);
        List<EmailMessage> getEmailMessages(Id caseId);
        List<EmailMessage> getEmailMessagesByIssueId(Id issueId);
        void updateTimelineTrackerStatus(Id timelineTrackerId, String status);
        void processTimelineTrackers(Id parentId, List<String> currentStepCodes, List<String> nextStepCodes);
        void markTaskAsComplete(Id taskId);
        void markTaskAsIncomplete(Id taskId);
        void createVenLinkTasks(set<Id> accountIds);
        void createAssessmentRecords(Set<Id> accountIds);
        void updateTimelineTrackerOnAssessmentCompletion(List<Assessments__c> assessments, Map<Id, Assessments__c> oldMap);
        Map<String, Object> markIssueAsComplete(String recordId);
        void markTimelineTrackerAsIncomplete(Id timelineTrackerId);
        Map<String, Object> validateTimelineTrackerCompletion(Id timelineTrackerId);
        Map<String, Object> validateTaskCompletion(Id taskId);
        String startStageManually(Id accountId, String stageName, List<String> stageStepCodes);
         void overrideConflictOfInterestIssue(Id issueId, String overrideReason);
        Map<String, Object> validateConflictOfInterestOverride(Id issueId);
        void completeTimelineTrackerByCode(Id vendorAccountId, String timelineTrackerCode);
        void completeInsuranceCoverageRequest(Id vendorAccountId, String certificialRequestId);
        List<Timeline_Tracker__c> checkTimelineRecordsExist(Id accountId);
        Map<String, Object> calculateTimeMetricsForLists(Id accountId);
        Decimal calculateBusinessHours(DateTime startDateTime, DateTime endDateTime);
        Decimal calculateActualHours(DateTime startDateTime, DateTime endDateTime);
        Integer calculateBusinessDays(DateTime startDateTime, DateTime endDateTime);
        String formatHours(Decimal hours);
        Map<String, Object> getTimeCalculationSummary(DateTime startDateTime, DateTime endDateTime);


    }  
}