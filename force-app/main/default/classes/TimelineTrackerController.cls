public with sharing class TimelineTrackerController {
    
    @AuraEnabled
    public static void cloneTemplateRecords(Id clientAccountId, Id requestId) {
        try {
            TimelineTrackerService.cloneTemplateRecords(clientAccountId, requestId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    @AuraEnabled
    public static  List<Timeline_Tracker__c> checkTimelineRecordsExist(Id accountId) {
        try {
            return TimelineTrackerService.checkTimelineRecordsExist(accountId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    @AuraEnabled
    public static void updateVendorAccount(Id vendorRequestId, Id newAccountId) {
        try {
            TimelineTrackerService.updateVendorAccount(vendorRequestId, newAccountId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> getActualRecords(Id accountId) {
        try {
            return TimelineTrackerService.getActualRecords(accountId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static List<EmailMessage> getEmailMessages(Id caseId) {
        try {
          system.debug('Getting email messages for caseId: ' + caseId );

            return TimelineTrackerService.getEmailMessages(caseId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static List<EmailMessage> getEmailMessagesByIssueId(Id issueId) {
        try {
            return TimelineTrackerService.getEmailMessagesByIssueId(issueId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static void updateTimelineTrackerStatus(Id timelineTrackerId, String status) {
        try {
            TimelineTrackerService.updateTimelineTrackerStatus(timelineTrackerId, status);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static void processTimelineTrackers(Id parentId, List<String> currentStepCodes, List<String> nextStepCodes) {
        try {
            TimelineTrackerService.processTimelineTrackers(parentId, currentStepCodes, nextStepCodes);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    @AuraEnabled
    public static void markTaskAsComplete(Id taskId) {
        try {
            TimelineTrackerService.markTaskAsComplete(taskId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static void markTaskAsIncomplete(Id taskId) {
        try {
            TimelineTrackerService.markTaskAsIncomplete(taskId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

 
    public static void createVenLinkTasks(Set<Id> accountIds) {
        try {
            TimelineTrackerService.createVenLinkTasks(accountIds);
        } catch (Exception ex) {
            throw new CustomAuraHandledException(ex.getMessage());
        }
    }

    public static void createAssessmentRecords(Set<Id> accountIds) {
        try {
            TimelineTrackerService.createAssessmentRecords(accountIds);
        } catch (Exception ex) {
            throw new CustomAuraHandledException(ex.getMessage());
        }
    }
       
    @AuraEnabled
    public static Map<String,Object> getContactName(Id issueId) {
        try {
            return TimelineTrackerService.getContactName(issueId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    public static void updateTimelineTrackerOnAssessmentCompletion(List<Assessments__c> assessments, Map<Id, Assessments__c> oldMap) {
        try {
            TimelineTrackerService.updateTimelineTrackerOnAssessmentCompletion(assessments, oldMap);
        } catch (Exception ex) {
            throw new CustomAuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> markIssueAsComplete(String issueId) {
        try {
          return  TimelineTrackerService.markIssueAsComplete(issueId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static void markTimelineTrackerAsIncomplete(Id timelineTrackerId) {
        try {
            TimelineTrackerService.markTimelineTrackerAsIncomplete(timelineTrackerId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> validateTimelineTrackerCompletion(Id timelineTrackerId) {
        try {
            return TimelineTrackerService.validateTimelineTrackerCompletion(timelineTrackerId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> validateTaskCompletion(Id taskId) {
        try {
            return TimelineTrackerService.validateTaskCompletion(taskId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static String startStageManually(Id accountId, String stageName, List<String> stageStepCodes) {
        try {
            return TimelineTrackerService.startStageManually(accountId, stageName, stageStepCodes);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    /**
     * Completes the REQUEST_INSURANCE_COVERAGE timeline tracker when Certificial Request ID is obtained
     * @param vendorAccountId The vendor account ID
     * @param certificialRequestId The Certificial Request ID obtained from enrollment response
     */
    public static void completeInsuranceCoverageRequest(Id vendorAccountId, String certificialRequestId) {
        try {
            TimelineTrackerService.completeInsuranceCoverageRequest(vendorAccountId, certificialRequestId);
        } catch(Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error completing insurance coverage request: ' + e.getMessage());
            // Log error but don't throw to prevent disruption of enrollment process
        }
    }
    /**
     * Generic method to complete any timeline tracker by code
     * @param vendorAccountId The vendor account ID
     * @param timelineTrackerCode The timeline tracker code to complete
     */
    public static void completeTimelineTrackerByCode(Id vendorAccountId, String timelineTrackerCode) {
        try {
            TimelineTrackerService.completeTimelineTrackerByCode(vendorAccountId, timelineTrackerCode);
        } catch(Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error completing timeline tracker ' + timelineTrackerCode + ': ' + e.getMessage());
            // Log error but don't throw to prevent disruption of the calling process
        }
    }
    /**
     * Overrides a conflict of interest issue
     * @param issueId The ID of the issue to override
     * @param overrideReason The reason for the override
     */
    @AuraEnabled
    public static void overrideConflictOfInterestIssue(Id issueId, String overrideReason) {
        try {
            TimelineTrackerService.overrideConflictOfInterestIssue(issueId, overrideReason);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    /**
     * Validates if a conflict of interest issue can be overridden
     * @param issueId The ID of the issue to validate
     * @return Map containing validation result and message
     */
    @AuraEnabled
    public static Map<String, Object> validateConflictOfInterestOverride(Id issueId) {
        try {
            return TimelineTrackerService.validateConflictOfInterestOverride(issueId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /**
     * Calculate business hours and actual hours for timeline tracker records
     * @param accountId Account ID to get timeline trackers for
     * @return Map containing time calculations for customer, vendor, and venlink lists
     */
    @AuraEnabled
    public static Map<String, Object> calculateTimeMetricsForLists(Id accountId) {
        try {
            return TimelineTrackerService.calculateTimeMetricsForLists(accountId);
        } catch (Exception ex) {
            throw new AuraHandledException('Error calculating time metrics: ' + ex.getMessage());
        }
    }
}