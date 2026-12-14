public without sharing class TimelineTrackerProcessor implements TimelineTrackerService.API {
public static List<Timeline_Tracker__c> checkTimelineRecordsExist(Id accountId) {
    Id actualRecordTypeId = getRecordTypeId('Actual');

    List<Timeline_Tracker__c> existingRecords = TimelineTrackerSelector.newInstance()
        .selectActualRecordsByAccountIdAndRecordTypeId(accountId, actualRecordTypeId, VenlinkDatabase.getWithoutSharingInstance());

    return existingRecords;
  }

  public static void cloneTemplateRecords(Id clientAccountId, Id requestId) {
    // System.debug('AccountId: ' + clientAccountId);

    Id templateRecordTypeId = getRecordTypeId('Template');
    Id actualRecordTypeId = getRecordTypeId('Actual');
    // System.debug('Template RecordTypeId: ' + templateRecordTypeId);

    // Fetch data in advance (outside loops)
    VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();

    List<Timeline_Tracker__c> templates = TimelineTrackerSelector.newInstance()
        .selectByAccountIdAndRecordTypeId(clientAccountId, templateRecordTypeId, db);

    if (templates.isEmpty()) {
        // System.debug('No Template records found.');
        return;
    }

    List<Vendor_Request__c> requests = VendorRequestSelector.newInstance()
        .selectById(new Set<Id>{ requestId }, db);

    if (requests.isEmpty()) {
        // System.debug('Vendor Request not found');
        return;
    }

    Vendor_Request__c request = requests[0];
    String answer1 = request.Answer_1__c;
    String answer2 = request.Answer_2__c;
    String answer3 = request.Answer_3__c;
    String answer4 = request.Answer_4__c;

    // Get vendor type requirements - treating as String fields with 'Yes' values
    Boolean irsVerificationRequired = request.Vendor_Type_Lkp__r?.IRS_Verification_Required__c == 'Yes';
    Boolean bankVerificationRequired = request.Vendor_Type_Lkp__r?.Bank_Verification_Required__c == 'Yes';
    Boolean comprehensiveDDRequired = request.Vendor_Type_Lkp__r?.Comprehensive_Due_Diligence_Required__c == 'Yes';
    Boolean cyberSecurityRequired = request.Vendor_Type_Lkp__r?.Cyber_Security_Verification_Required__c == 'Yes';
    Boolean healthSafetyRequired = request.Vendor_Type_Lkp__r?.Health_Safety_Verification_Required__c == 'Yes';

    // --- Enhancement: fetch Required_Onboarding_Documents__c from customer account ---
    String requiredDocs = null;
    List<Account> customerAccounts = AccountSelector.newInstance()
        .selectByIds(new Set<Id>{ clientAccountId }, db);
    if (!customerAccounts.isEmpty()) {
        requiredDocs = customerAccounts[0].Required_Onboarding_Documents__c;
    }
    Set<String> requiredDocSet = new Set<String>();
    if (requiredDocs != null) {
        // Multi-picklist values are semicolon separated
        for (String doc : requiredDocs.split(';')) {
            requiredDocSet.add(doc.trim());
        }
    }

    // Map document type to tracker code using TimelineTrackerConstants
    Map<String, String> docTypeToCode = new Map<String, String>{
        'Bank Information' => TimelineTrackerConstants.UPLOAD_BANK_INFORMATION,
        'Pricing' => TimelineTrackerConstants.UPLOAD_PRICING_DOCUMENT,
        'Tax' => TimelineTrackerConstants.UPLOAD_TAX_DOCUMENT,
        'Contract' => TimelineTrackerConstants.UPLOAD_CONTRACT_DOCUMENT,
        'Sample Invoice' => TimelineTrackerConstants.UPLOAD_SAMPLE_INVOICE,
        'Insurance (COI)' => TimelineTrackerConstants.UPLOAD_CERTIFICATE_OF_INSURANCE
    };
    Set<String> allowedUploadCodes = new Set<String>();
    for (String docType : requiredDocSet) {
        if (docTypeToCode.containsKey(docType)) {
            allowedUploadCodes.add(docTypeToCode.get(docType));
        }
    }

    List<Timeline_Tracker__c> clones = new List<Timeline_Tracker__c>();

    for (Timeline_Tracker__c rec : templates) {
        Boolean isCreateUsernameCode = rec.Code__c == TimelineTrackerConstants.CREATE_USERNAME_AND_PASSWORD;
        Boolean isDueDiligence = rec.Stage__c == 'Due Diligence';
        Boolean isInsuranceVerification = rec.Stage__c == 'Insurance Verification';
        Boolean isApprovalProcess = rec.Code__c == TimelineTrackerConstants.APPROVAL_PROCESS_VENLINK_LEGAL;

        // Check vendor type requirements for assessment records
        Boolean isIrsAssessment = rec.Code__c == TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT;
        Boolean isBankAssessment = rec.Code__c == TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT;
        Boolean isComprehensiveDDAssessment = rec.Code__c == TimelineTrackerConstants.CONDUCT_COMPREHENSIVE_DUE_DILIGENCE_ASSESSMENT;
        Boolean isCyberSecurityAssessment = rec.Code__c == TimelineTrackerConstants.CONDUCT_CYBER_SECURITY_AND_DATA_PRIVACY_ASSESSMENT;
        Boolean isHealthSafetyAssessment = rec.Code__c == TimelineTrackerConstants.CONDUCT_HEALTH_AND_SAFETY_ASSESSMENT;

        // --- Enhancement: skip upload steps if not required ---
        if (docTypeToCode.values().contains(rec.Code__c) && !allowedUploadCodes.contains(rec.Code__c)) {
            continue;
        }

        if (answer1 != 'No' && isCreateUsernameCode) {
            continue;
        }

        // if (answer2 == 'No' && isDueDiligence) {
        //     continue;
        // }

        // Skip entire Due Diligence stage if all three DD requirements are not required
        if (isDueDiligence && !comprehensiveDDRequired && !cyberSecurityRequired && !healthSafetyRequired) {
            continue;
        }

        if (answer1 != 'Yes' && isApprovalProcess) {
            continue;
        }

        if (answer4 == 'No' && isInsuranceVerification) {
            continue;
        }

        // Skip assessment records if vendor type doesn't require them
        if (isIrsAssessment && !irsVerificationRequired) {
            continue;
        }

        if (isBankAssessment && !bankVerificationRequired) {
            continue;
        }

        if (isComprehensiveDDAssessment && !comprehensiveDDRequired) {
            continue;
        }

        if (isCyberSecurityAssessment && !cyberSecurityRequired) {
            continue;
        }

        if (isHealthSafetyAssessment && !healthSafetyRequired) {
            continue;
        }

        Timeline_Tracker__c clone = new Timeline_Tracker__c(
            Sequence__c = rec.Sequence__c,
            Responsible_Party__c = rec.Responsible_Party__c,
            RecordTypeId = actualRecordTypeId,
            Stage__c = rec.Stage__c,
            vendor_request__c = requestId,
            Title__c = rec.Title__c,
            Code__c = rec.Code__c,
            Customer_Account__c = clientAccountId
        );
        clones.add(clone);
    }

    if (!clones.isEmpty()) {
        insert clones;
        // System.debug('Cloned ' + clones.size() + ' records.');
    }
  }


    public static void updateVendorAccount(Id vendorRequestId, Id newAccountId) {
        // System.debug('Updating Vendor_Account__c for Vendor Request: ' + vendorRequestId);

        // Query all Timeline Tracker records linked to this Vendor Request
        VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
        List<Timeline_Tracker__c> trackersToUpdate = TimelineTrackerSelector.newInstance()
            .selectByVendorRequestId(vendorRequestId, db);

        if (trackersToUpdate.isEmpty()) {
            // System.debug('No Timeline Tracker records found for update.');
            return;
        }

        // Update Vendor_Account__c
        for (Timeline_Tracker__c tracker : trackersToUpdate) {
            tracker.Vendor_Account__c = newAccountId;
        }

        update trackersToUpdate;
        // System.debug('Updated ' + trackersToUpdate.size() + ' Timeline Tracker records.');
    }

    public static Id getRecordTypeId(String developerName) {
        RecordTypeInfo recordTypeInfo = Schema.SObjectType.Timeline_Tracker__c
            .getRecordTypeInfosByName()
            .get(developerName);

        if (recordTypeInfo != null && recordTypeInfo.isActive()) {
            return recordTypeInfo.getRecordTypeId();
        }

        throw new IllegalArgumentException('RecordType with DeveloperName ' + developerName + ' not found or inactive.');
    }

    @AuraEnabled
    public static Map<String, Object> getActualRecords(Id accountId) {
        Map<String, Object> returnMap = new Map<String, Object>();
        // System.debug('Fetching Actual records for AccountId: ' + accountId);

        // Get the RecordTypeId for "Actual"
        Id actualRecordTypeId = getRecordTypeId('Actual');
        // System.debug('Actual RecordTypeId: ' + actualRecordTypeId);

        // Fetch records using the selector
        VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
        List<Timeline_Tracker__c> actualRecords = TimelineTrackerSelector.newInstance()
            .selectActualRecordsByAccountIdAndRecordTypeIdWithStatusHistory(accountId, actualRecordTypeId, db);

        if (actualRecords.isEmpty()) {
            // System.debug('No Actual records found.');
            return returnMap; // Return empty map if no records found
        }

        List<Contact> primaryContacts = ContactSelector.newInstance()
            .selectByAccountIdWithType(
                new Set<Id>{ accountId },
                'Primary',
                VenlinkDatabase.getWithoutSharingInstance()
            );

        List<Case> cases = CaseSelector.newInstance()
            .selectByVendorCasesWithSearchString(
                new Set<Id>{ accountId },
                null,
                VenlinkDatabase.getWithoutSharingInstance()
            );

        // Fetch tasks and issues related to timeline trackers
        Set<Id> trackerIds = new Set<Id>();
        for (Timeline_Tracker__c tracker : actualRecords) {
            trackerIds.add(tracker.Id);
        }

        List<Task> tasks = TaskSelector.newInstance()
            .selectByTimelineTrackerIds(trackerIds, VenlinkDatabase.getWithoutSharingInstance());

        List<Issue__c> issues = IssueSelector.newInstance()
            .selectByTimelineTrackerIds(trackerIds, VenlinkDatabase.getWithoutSharingInstance());

        // Fetch assessments linked to timeline trackers
        List<Assessments__c> assessments = AssessmentSelector.newInstance()
            .selectByTimelineTrackerIds(trackerIds, VenlinkDatabase.getWithoutSharingInstance());
        
        // Check if this account has a parent - if so, fetch parent's Health & Safety and Cyber Security assessments
        List<Account> accountList = AccountSelector.newInstance()
            .selectByIds(new Set<Id>{ accountId }, db);
        
        Id parentAccountId = null;
        if (!accountList.isEmpty() && String.isNotBlank(accountList[0].ParentId)) {
            parentAccountId = accountList[0].ParentId;
        }
        
        // If this is a child account, also fetch parent's H&S and Cyber assessments for timeline visibility
        Map<String, Assessments__c> parentAssessmentsByType = new Map<String, Assessments__c>();
        if (parentAccountId != null) {
            List<Assessments__c> parentAssessments = AssessmentSelector.newInstance()
                .selectAssessmentByClientId(new Set<Id>{ parentAccountId }, db);
            
            // Keep track of parent H&S and Cyber assessments to map to child trackers
            for (Assessments__c parentAssm : parentAssessments) {
                String recordTypeName = parentAssm.RecordType != null ? parentAssm.RecordType.Name : null;
                if (recordTypeName == 'Health and Safety' || recordTypeName == 'Cyber Security') {
                    // Check if this parent assessment is NOT already in our list (avoid duplicates)
                    Boolean alreadyExists = false;
                    for (Assessments__c existingAssm : assessments) {
                        if (existingAssm.Id == parentAssm.Id) {
                            alreadyExists = true;
                            break;
                        }
                    }
                    if (!alreadyExists) {
                        // Store parent assessment for later mapping to child trackers
                        parentAssessmentsByType.put(recordTypeName, parentAssm);
                    }
                }
            }
        }

        Map<Id, List<Case>> trackerIdToCases = new Map<Id, List<Case>>();
        Map<Id, List<Task>> trackerIdToTasks = new Map<Id, List<Task>>();
        Map<Id, List<Issue__c>> trackerIdToIssues = new Map<Id, List<Issue__c>>();
        Map<Id, List<Assessments__c>> trackerIdToAssessments = new Map<Id, List<Assessments__c>>();

        Set<Id> caseIds = new Set<Id>();

        for (Case c : cases) {
            caseIds.add(c.Id);
            if (!trackerIdToCases.containsKey(c.Timeline_Tracker__c)) {
                trackerIdToCases.put(c.Timeline_Tracker__c, new List<Case>());
            }
            trackerIdToCases.get(c.Timeline_Tracker__c).add(c);
        }

        for (Task t : tasks) {
            if (!trackerIdToTasks.containsKey(t.Timeline_Tracker__c)) {
                trackerIdToTasks.put(t.Timeline_Tracker__c, new List<Task>());
            }
            trackerIdToTasks.get(t.Timeline_Tracker__c).add(t);
        }

        for (Issue__c i : issues) {
            if (!trackerIdToIssues.containsKey(i.Timeline_Tracker__c)) {
                trackerIdToIssues.put(i.Timeline_Tracker__c, new List<Issue__c>());
            }
            trackerIdToIssues.get(i.Timeline_Tracker__c).add(i);
        }

        for (Assessments__c a : assessments) {
          //  System.debug('Assessment: ' + a.Id + ', Timeline_Tracker__c: ' + a.Timeline_Tracker__c);
            if (a.Timeline_Tracker__c != null) {
                if (!trackerIdToAssessments.containsKey(a.Timeline_Tracker__c)) {
                    trackerIdToAssessments.put(a.Timeline_Tracker__c, new List<Assessments__c>());
                }
                trackerIdToAssessments.get(a.Timeline_Tracker__c).add(a);
            } else {
              //  System.debug('Assessment ' + a.Id + ' has null Timeline_Tracker__c field');
            }
        }
        
        // Map parent assessments to child trackers based on tracker code
        // This allows child accounts to see H&S and Cyber assessments from parent without updating Timeline_Tracker__c
        if (!parentAssessmentsByType.isEmpty()) {
            for (Timeline_Tracker__c tracker : actualRecords) {
                String matchedType = null;
                
                // Match tracker code to assessment type
                if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_HEALTH_AND_SAFETY_ASSESSMENT) {
                    matchedType = 'Health and Safety';
                } else if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_CYBER_SECURITY_AND_DATA_PRIVACY_ASSESSMENT) {
                    matchedType = 'Cyber Security';
                }
                
                // If we have a parent assessment of the matching type, add it to this tracker
                if (matchedType != null && parentAssessmentsByType.containsKey(matchedType)) {
                    Assessments__c parentAssm = parentAssessmentsByType.get(matchedType);
                    
                    // Check if this assessment is already mapped to this tracker
                    List<Assessments__c> existingList = trackerIdToAssessments.get(tracker.Id);
                    Boolean alreadyMapped = false;
                    if (existingList != null) {
                        for (Assessments__c existing : existingList) {
                            if (existing.Id == parentAssm.Id) {
                                alreadyMapped = true;
                                break;
                            }
                        }
                    }
                    
                    // Add parent assessment to child tracker if not already mapped
                    if (!alreadyMapped) {
                        if (!trackerIdToAssessments.containsKey(tracker.Id)) {
                            trackerIdToAssessments.put(tracker.Id, new List<Assessments__c>());
                        }
                        trackerIdToAssessments.get(tracker.Id).add(parentAssm);
                        System.debug('Mapped parent ' + matchedType + ' assessment ' + parentAssm.Id + 
                                    ' to child tracker ' + tracker.Id + ' for account ' + accountId);
                    }
                }
            }
        }

        // Fetch email messages for all cases
        List<EmailMessage> emailMessages = EmailMessageSelector.newInstance()
            .selectByCaseIds(caseIds, VenlinkDatabase.getWithoutSharingInstance());

        Map<Id, List<EmailMessage>> caseIdToEmails = new Map<Id, List<EmailMessage>>();
        for (EmailMessage email : emailMessages) {
            if (!caseIdToEmails.containsKey(email.ParentId)) {
                caseIdToEmails.put(email.ParentId, new List<EmailMessage>());
            }
            caseIdToEmails.get(email.ParentId).add(email);
        }

        // Fetch email messages directly associated with Timeline Trackers
        List<EmailMessage> timelineTrackerEmails = EmailMessageSelector.newInstance()
            .selectByTimelineTrackerIds(trackerIds, VenlinkDatabase.getWithoutSharingInstance());

        Map<Id, List<EmailMessage>> trackerIdToEmails = new Map<Id, List<EmailMessage>>();
        for (EmailMessage email : timelineTrackerEmails) {
            if (!trackerIdToEmails.containsKey(email.Timeline_Tracker__c)) {
                trackerIdToEmails.put(email.Timeline_Tracker__c, new List<EmailMessage>());
            }
            trackerIdToEmails.get(email.Timeline_Tracker__c).add(email);
        }

        // ============================================================
// 🔥 PERMISSION + METADATA LOGIC (ADD THIS ONCE)
// ============================================================
Set<String> allQueues = new Set<String>();

if (FeatureManagement.checkPermission('Customer_Portal_Request_Approver')) {
    allQueues.add('Customer_Portal_Request_Approver');
}
if (FeatureManagement.checkPermission('Customer_Portal_Accounting')) {
    allQueues.add('Customer_Portal_Accounting');
}
if (FeatureManagement.checkPermission('Customer_Portal_Accounts_Payable')) {
    allQueues.add('Customer_Portal_Accounts_Payable');
}
if (FeatureManagement.checkPermission('Customer_Portal_Insurance')) {
    allQueues.add('Customer_Portal_Insurance');
}
if (FeatureManagement.checkPermission('Customer_Portal_Legal')) {
    allQueues.add('Customer_Portal_Legal');
}
if (FeatureManagement.checkPermission('Customer_Portal_Security')) {
    allQueues.add('Customer_Portal_Security');
}
if (FeatureManagement.checkPermission('Health_and_Safety')) {
    allQueues.add('Health_and_Safety');
}
// 🔹 Metadata
List<Issue_Category_Type_Mapping__mdt> metadataList = [
    SELECT Permission_Name__c, Category__c, Issue_Type__c
    FROM Issue_Category_Type_Mapping__mdt
    WHERE Override__c = true
];

// Build Map (Queue → Category+Type combinations using composite key)
Map<String, Set<String>> queueToCategoryTypeMap = new Map<String, Set<String>>();

for (Issue_Category_Type_Mapping__mdt rec : metadataList) {
    String queueKey = rec.Permission_Name__c != null ? rec.Permission_Name__c : '';
    String categoryVal = rec.Category__c != null ? rec.Category__c.toLowerCase() : '';
    String typeVal = rec.Issue_Type__c != null ? rec.Issue_Type__c.toLowerCase() : '';
    
    // Create composite key: category|type
    String compositeKey = categoryVal + '|' + typeVal;
    
    if (!queueToCategoryTypeMap.containsKey(queueKey)) {
        queueToCategoryTypeMap.put(queueKey, new Set<String>());
    }
    queueToCategoryTypeMap.get(queueKey).add(compositeKey);
}

// 🔹 Allowed Category+Type combinations
Set<String> allowedCategoryTypes = new Set<String>();

for (String queueName : allQueues) {
    if (queueToCategoryTypeMap.containsKey(queueName)) {
        allowedCategoryTypes.addAll(queueToCategoryTypeMap.get(queueName));
    }
}

        List<TimelineTrackerWrapper> wrappedRecords = new List<TimelineTrackerWrapper>();
        for (Timeline_Tracker__c record : actualRecords) {
            List<Contact> primaryContactOfAccount = primaryContacts != null ? primaryContacts : new List<Contact>();
            List<Case> relatedCases = trackerIdToCases.get(record.Id);
            List<Task> relatedTasks = trackerIdToTasks.get(record.Id);
            List<Issue__c> relatedIssues = trackerIdToIssues.get(record.Id);
            List<Assessments__c> relatedAssessments = trackerIdToAssessments.get(record.Id);
            Timeline_Tracker__History latestHistory = record.Histories != null && !record.Histories.isEmpty() ? record.Histories[0] : null;
            
            // Create enhanced cases with email messages
            List<Object> enhancedCases = new List<Object>();
            if (relatedCases != null) {
                for (Case c : relatedCases) {
                    Map<String, Object> caseWithEmails = new Map<String, Object>();
                    caseWithEmails.put('Id', c.Id);
                    caseWithEmails.put('Type', c.Type);
                    caseWithEmails.put('Status', c.Status);
                    caseWithEmails.put('CreatedDate', c.CreatedDate);
                    caseWithEmails.put('Subject', c.Subject);
                    
                    List<EmailMessage> caseEmails = caseIdToEmails.get(c.Id);
                    caseWithEmails.put('emailMessages', caseEmails != null ? caseEmails : new List<EmailMessage>());
                    
                    enhancedCases.add(caseWithEmails);
                }
            }

            // Create enhanced tasks
            List<Object> enhancedTasks = new List<Object>();
            if (relatedTasks != null) {
                for (Task t : relatedTasks) {
                    Map<String, Object> taskData = new Map<String, Object>();
                    taskData.put('Id', t.Id);
                    taskData.put('Subject', t.Subject);
                    taskData.put('Status', t.Status);
                    taskData.put('Type', t.Type);
                    taskData.put('Priority', t.Priority);
                    taskData.put('CreatedDate', t.CreatedDate);
                    taskData.put('ActivityDate', t.ActivityDate);
                    taskData.put('Description', t.Description);
                    taskData.put('OwnerId', t.OwnerId);
                    taskData.put('Owner', t.Owner);
                    enhancedTasks.add(taskData);
                }
            }

            // Create enhanced issues
            List<Object> enhancedIssues = new List<Object>();
            if (relatedIssues != null) {
                Set<Id> issueIds = new Set<Id>();
                for (Issue__c i : relatedIssues) {
                    issueIds.add(i.Id);
                }
                
                // Fetch tasks related to these issues
                List<Task> issueRelatedTasks = TaskSelector.newInstance()
                    .selectTasksRelatedToIssues(issueIds, VenlinkDatabase.getWithoutSharingInstance());
                
                // Fetch emails directly linked to issues via Issue__c lookup field only
                List<EmailMessage> directIssueEmails = EmailMessageSelector.newInstance()
                    .selectByIssueIds(issueIds, VenlinkDatabase.getWithoutSharingInstance());
                
                // Group tasks by their Issue__c field (direct relationship), WhatId field, or by description parsing
                Map<Id, List<Task>> issueIdToTasks = new Map<Id, List<Task>>();
                for (Task t : issueRelatedTasks) {
                      if (t.Issue__c != null) {
                          if (!issueIdToTasks.containsKey(t.Issue__c)) {
                              issueIdToTasks.put(t.Issue__c, new List<Task>());
                          }
                          issueIdToTasks.get(t.Issue__c).add(t);
                      }
                      
                      if (t.WhatId != null) {
                          if (!issueIdToTasks.containsKey(t.WhatId)) {
                              issueIdToTasks.put(t.WhatId, new List<Task>());
                          }
                          issueIdToTasks.get(t.WhatId).add(t);
                      }
                }
                
                // Group emails by Issue ID for direct issue relationships only
                Map<Id, List<EmailMessage>> issueIdToDirectEmails = new Map<Id, List<EmailMessage>>();
                for (EmailMessage email : directIssueEmails) {
                    if (email.Issue__c != null) {
                        if (!issueIdToDirectEmails.containsKey(email.Issue__c)) {
                            issueIdToDirectEmails.put(email.Issue__c, new List<EmailMessage>());
                        }
                        issueIdToDirectEmails.get(email.Issue__c).add(email);
                    }
                }
                
                for (Issue__c i : relatedIssues) {
                    Map<String, Object> issueData = new Map<String, Object>();
                    issueData.put('Id', i.Id);
                    issueData.put('Name', i.Name);
                    issueData.put('Status__c', i.Issue_Status__c);
                    issueData.put('Priority__c', i.Issue_category__c); // Using Issue_category__c as priority
                    issueData.put('CreatedDate', i.CreatedDate);
                     issueData.put('Details__c', i.Description__c); 
                    issueData.put('Description__c', i.Comments__c); // Using Comments__c as description
                    issueData.put('OwnerId', i.OwnerId);
                    issueData.put('Owner', i.Owner);
                    issueData.put('Type', i.Issue_Type__c);
                    issueData.put('Category', i.Issue_category__c);
                    issueData.put('Assessment__c', i.Case__c);

                     // =====================================================
    // 🔥 Override Permission Check (Category + Type)
    // =====================================================
    Boolean canOverride = false;

    String issueCategory = i.Issue_category__c != null ? i.Issue_category__c.toLowerCase() : '';
    String issueType = i.Issue_Type__c != null ? i.Issue_Type__c.toLowerCase() : '';
    String issueCompositeKey = issueCategory + '|' + issueType;

    if (allowedCategoryTypes.contains(issueCompositeKey) &&
        i.Issue_Status__c == 'Open') {
        canOverride = true;
    }

    issueData.put('canOverride', canOverride);
    // =====================================================

    // (KEEP YOUR EXISTING CODE BELOW — NO CHANGE)
                    
                    // Add associated tasks for this issue
                    List<Object> issueTasks = new List<Object>();
                    if (issueIdToTasks.containsKey(i.Id)) {
                        for (Task t : issueIdToTasks.get(i.Id)) {
                            Map<String, Object> taskData = new Map<String, Object>();
                            taskData.put('Id', t.Id);
                            taskData.put('Subject', t.Subject);
                            taskData.put('Status', t.Status);
                            taskData.put('Type', t.Type);
                            taskData.put('Priority', t.Priority);
                            taskData.put('CreatedDate', t.CreatedDate);
                            taskData.put('ActivityDate', t.ActivityDate);
                            taskData.put('Description', t.Description);
                            taskData.put('OwnerId', t.OwnerId);
                            taskData.put('Owner', t.Owner);
                            issueTasks.add(taskData);
                        }
                    }
                    issueData.put('associatedTasks', issueTasks);
                    
                    // Add associated emails for this issue (direct issue relationship only)
                    List<Object> issueEmails = new List<Object>();
                    
                    // Add emails directly linked to this issue
                    if (issueIdToDirectEmails.containsKey(i.Id)) {
                        for (EmailMessage email : issueIdToDirectEmails.get(i.Id)) {
                            Map<String, Object> emailData = new Map<String, Object>();
                            emailData.put('Id', email.Id);
                            emailData.put('Subject', email.Subject);
                            emailData.put('FromAddress', email.FromAddress);
                            emailData.put('ToAddress', email.ToAddress);
                            emailData.put('CreatedDate', email.CreatedDate);
                            emailData.put('TextBody', email.TextBody);
                            emailData.put('HtmlBody', email.HtmlBody);
                            emailData.put('Incoming', email.Incoming);
                            emailData.put('ParentId', email.ParentId);
                            emailData.put('RelatedToId', email.RelatedToId);
                            issueEmails.add(emailData);
                        }
                    }
                    
                    issueData.put('associatedEmails', issueEmails);
                    
                    // Add associated case for this issue using relationship data
                    Map<String, Object> issueCaseData = new Map<String, Object>();
                    if (i.Case__c != null && i.Case__r != null) {
                        issueCaseData.put('Id', i.Case__r.Id);
                        issueCaseData.put('CaseNumber', i.Case__r.CaseNumber);
                        issueCaseData.put('Subject', i.Case__r.Subject);
                        issueCaseData.put('Status', i.Case__r.Status);
                        issueCaseData.put('Type', i.Case__r.Type);
                        issueCaseData.put('Subtype__c', i.Case__r.Subtype__c);
                        issueCaseData.put('CreatedDate', i.Case__r.CreatedDate);
                        issueCaseData.put('ClosedDate', i.Case__r.ClosedDate);
                        issueCaseData.put('Description', i.Case__r.Description);
                        issueCaseData.put('OwnerId', i.Case__r.OwnerId);
                        issueCaseData.put('Owner', i.Case__r.Owner);
                        issueCaseData.put('AccountId', i.Case__r.AccountId);
                        issueCaseData.put('Origin', i.Case__r.Origin);
                    }
                    issueData.put('associatedCase', issueCaseData);
                    
                    enhancedIssues.add(issueData);
                }
            }
            
            // Create enhanced assessments
            List<Object> enhancedAssessments = new List<Object>();
            if (relatedAssessments != null) {
                // Collect all assessment IDs to fetch related issues
                Set<Id> assessmentIds = new Set<Id>();
                for (Assessments__c a : relatedAssessments) {
                    assessmentIds.add(a.Id);
                }
                
                // Fetch issues related to these assessments
                List<Issue__c> assessmentRelatedIssues = new List<Issue__c>();
                if (!assessmentIds.isEmpty()) {
                    assessmentRelatedIssues = IssueSelector.newInstance()
                        .selectIssueByAssessmentId(assessmentIds, VenlinkDatabase.getWithoutSharingInstance());
                }
                
                // Fetch tasks related to assessment issues
                Set<Id> assessmentIssueIds = new Set<Id>();
                for (Issue__c issue : assessmentRelatedIssues) {
                    assessmentIssueIds.add(issue.Id);
                }
                
                List<Task> assessmentIssueRelatedTasks = new List<Task>();
                if (!assessmentIssueIds.isEmpty()) {
                    assessmentIssueRelatedTasks = TaskSelector.newInstance()
                        .selectTasksRelatedToIssues(assessmentIssueIds, VenlinkDatabase.getWithoutSharingInstance());
                }
                
                // Fetch emails related to assessment issues
                List<EmailMessage> assessmentIssueRelatedEmails = new List<EmailMessage>();
                if (!assessmentIssueIds.isEmpty()) {
                    assessmentIssueRelatedEmails = EmailMessageSelector.newInstance()
                        .selectByIssueIds(assessmentIssueIds, VenlinkDatabase.getWithoutSharingInstance());
                }
                
                // System.debug('Fetched ' + assessmentIssueRelatedEmails.size() + ' emails related to assessment issues.');
                // System.debug('Assessment Issue IDs: ' + assessmentIssueIds);
                // System.debug('Assessment Related Issues Count: ' + assessmentRelatedIssues.size());                // Group tasks by issue ID
                Map<Id, List<Task>> assessmentIssueIdToTasks = new Map<Id, List<Task>>();
                for (Task t : assessmentIssueRelatedTasks) {
                    if (t.Issue__c != null) {
                        if (!assessmentIssueIdToTasks.containsKey(t.Issue__c)) {
                            assessmentIssueIdToTasks.put(t.Issue__c, new List<Task>());
                        }
                        assessmentIssueIdToTasks.get(t.Issue__c).add(t);
                    }
                }
                
                // Group emails by issue ID  
                Map<Id, List<EmailMessage>> assessmentIssueIdToEmails = new Map<Id, List<EmailMessage>>();
                for (EmailMessage email : assessmentIssueRelatedEmails) {
                    // System.debug('Processing email: ' + email.Id + ', Issue__c: ' + email.Issue__c + ', RelatedToId: ' + email.RelatedToId);
                    // System.debug('Email Issue__c in assessmentIssueIds: ' + assessmentIssueIds.contains(email.Issue__c));
                    // System.debug('Email RelatedToId in assessmentIssueIds: ' + assessmentIssueIds.contains(email.RelatedToId));
                    
                    // Check both Issue__c field and RelatedToId for grouping
                    Id emailIssueId = null;
                    if (email.Issue__c != null && assessmentIssueIds.contains(email.Issue__c)) {
                        emailIssueId = email.Issue__c;
                    } else if (email.RelatedToId != null && assessmentIssueIds.contains(email.RelatedToId)) {
                        emailIssueId = email.RelatedToId;
                    }
                    
                    if (emailIssueId != null) {
                        if (!assessmentIssueIdToEmails.containsKey(emailIssueId)) {
                            assessmentIssueIdToEmails.put(emailIssueId, new List<EmailMessage>());
                        }
                        assessmentIssueIdToEmails.get(emailIssueId).add(email);
                        // System.debug('Added email ' + email.Id + ' to issue ' + emailIssueId);
                    } else {
                        // System.debug('Email ' + email.Id + ' not added to any issue group');
                    }
                }
                
                // Group issues by assessment ID
                Map<Id, List<Issue__c>> assessmentIdToIssues = new Map<Id, List<Issue__c>>();
                for (Issue__c issue : assessmentRelatedIssues) {
                    if (!assessmentIdToIssues.containsKey(issue.Assessment__c)) {
                        assessmentIdToIssues.put(issue.Assessment__c, new List<Issue__c>());
                    }
                    assessmentIdToIssues.get(issue.Assessment__c).add(issue);
                }
                
                for (Assessments__c a : relatedAssessments) {
                    Map<String, Object> assessmentData = new Map<String, Object>();
                    assessmentData.put('Id', a.Id);
                    assessmentData.put('Name', a.Name);
                    assessmentData.put('Account__c', a.Account__c);
                    assessmentData.put('RecordTypeName', a.RecordType?.Name);
                    assessmentData.put('Assessment_Completion_Date__c', a.Assessment_Completion_Date__c);
                    assessmentData.put('CreatedDate', a.CreatedDate);
                    assessmentData.put('EMR_Rate__c', a.EMR_Rate__c);
                    assessmentData.put('TRIR_Score__c', a.TRIR_Score__c);
                    assessmentData.put('Comments__c', a.Comments__c);
                    assessmentData.put('Timeline_Tracker__c', a.Timeline_Tracker__c);
                    assessmentData.put('Status', a.Status__c);
                    
                    // Add related issues for this assessment
                    List<Object> assessmentIssues = new List<Object>();
                    if (assessmentIdToIssues.containsKey(a.Id)) {
                        for (Issue__c issue : assessmentIdToIssues.get(a.Id)) {
                            Map<String, Object> issueData = new Map<String, Object>();
                            issueData.put('Id', issue.Id);
                            issueData.put('Name', issue.Name);
                            issueData.put('Issue_Status__c', issue.Issue_Status__c);
                            issueData.put('Issue_Type__c', issue.Issue_Type__c);
                            issueData.put('Issue_Category__c', issue.Issue_category__c);
                            issueData.put('Comments__c', issue.Comments__c);
                            issueData.put('CreatedDate', issue.CreatedDate);
                              issueData.put('Details__c', issue.Description__c); // Added: Map Description__c field
                            issueData.put('Deadline__c', issue.Deadline__c);
                            issueData.put('Date_Resolved__c', issue.Date_Resolved__c);
                            issueData.put('Resolved_By__c', issue.Resolved_By__c);
                            issueData.put('OwnerId', issue.OwnerId);
                            issueData.put('Owner', issue.Owner);
                            issueData.put('Assessment__c', issue.Assessment__c);
                            Boolean canOverride = false;

String issueCategory = issue.Issue_category__c != null ? issue.Issue_category__c.toLowerCase() : '';
String issueType = issue.Issue_Type__c != null ? issue.Issue_Type__c.toLowerCase() : '';
String issueCompositeKey = issueCategory + '|' + issueType;

if (allowedCategoryTypes.contains(issueCompositeKey) &&
    issue.Issue_Status__c == 'Open') {
    canOverride = true;
}

issueData.put('canOverride', canOverride);
                            // Add related tasks for this assessment issue
                            List<Object> assessmentIssueTasks = new List<Object>();
                            if (assessmentIssueIdToTasks.containsKey(issue.Id)) {
                                for (Task t : assessmentIssueIdToTasks.get(issue.Id)) {
                                    Map<String, Object> taskData = new Map<String, Object>();
                                    taskData.put('Id', t.Id);
                                    taskData.put('Subject', t.Subject);
                                    taskData.put('Status', t.Status);
                                    taskData.put('Type', t.Type);
                                    taskData.put('Priority', t.Priority);
                                    taskData.put('CreatedDate', t.CreatedDate);
                                    taskData.put('ActivityDate', t.ActivityDate);
                                    taskData.put('Description', t.Description);
                                    taskData.put('OwnerId', t.OwnerId);
                                    taskData.put('Owner', t.Owner);
                                    taskData.put('Issue__c', t.Issue__c);
                                    assessmentIssueTasks.add(taskData);
                                }
                            }
                            issueData.put('relatedTasks', assessmentIssueTasks);
                            
                            // Add related emails for this assessment issue
                            List<Object> assessmentIssueEmails = new List<Object>();
                            if (assessmentIssueIdToEmails.containsKey(issue.Id)) {
                                for (EmailMessage email : assessmentIssueIdToEmails.get(issue.Id)) {
                                    Map<String, Object> emailData = new Map<String, Object>();
                                    emailData.put('Id', email.Id);
                                    emailData.put('Subject', email.Subject);
                                    emailData.put('FromAddress', email.FromAddress);
                                    emailData.put('ToAddress', email.ToAddress);
                                    emailData.put('TextBody', email.TextBody);
                                    emailData.put('HtmlBody', email.HtmlBody);
                                    emailData.put('Incoming', email.Incoming);
                                    emailData.put('CreatedDate', email.CreatedDate);
                                    emailData.put('RelatedToId', email.RelatedToId);
                                    emailData.put('ParentId', email.ParentId);
                                    assessmentIssueEmails.add(emailData);
                                }
                            }
                            issueData.put('relatedEmails', assessmentIssueEmails);
                            
                            // Add associated case for this assessment issue using relationship data
                            Map<String, Object> assessmentIssueCaseData = new Map<String, Object>();
                            if (issue.Case__c != null && issue.Case__r != null) {
                                assessmentIssueCaseData.put('Id', issue.Case__r.Id);
                                assessmentIssueCaseData.put('CaseNumber', issue.Case__r.CaseNumber);
                                assessmentIssueCaseData.put('Subject', issue.Case__r.Subject);
                                assessmentIssueCaseData.put('Status', issue.Case__r.Status);
                                assessmentIssueCaseData.put('Type', issue.Case__r.Type);
                                assessmentIssueCaseData.put('Subtype__c', issue.Case__r.Subtype__c);
                                assessmentIssueCaseData.put('CreatedDate', issue.Case__r.CreatedDate);
                                assessmentIssueCaseData.put('ClosedDate', issue.Case__r.ClosedDate);
                                assessmentIssueCaseData.put('Description', issue.Case__r.Description);
                                assessmentIssueCaseData.put('OwnerId', issue.Case__r.OwnerId);
                                assessmentIssueCaseData.put('Owner', issue.Case__r.Owner);
                                assessmentIssueCaseData.put('AccountId', issue.Case__r.AccountId);
                                assessmentIssueCaseData.put('Origin', issue.Case__r.Origin);
                            }
                            issueData.put('associatedCase', assessmentIssueCaseData);
                            
                            assessmentIssues.add(issueData);
                        }
                    }
                    assessmentData.put('relatedIssues', assessmentIssues);
                    
                    enhancedAssessments.add(assessmentData);
                }
            }
            
            TimelineTrackerWrapper wrapper = new TimelineTrackerWrapper(record, relatedCases, latestHistory);
            wrapper.enhancedCases = enhancedCases;
            wrapper.enhancedTasks = enhancedTasks;
            wrapper.enhancedIssues = enhancedIssues;
            wrapper.enhancedAssessments = enhancedAssessments;
            wrapper.primaryContacts = primaryContactOfAccount;
            
            // Add emails directly associated with this Timeline Tracker
            List<EmailMessage> trackerEmails = trackerIdToEmails.get(record.Id);
            wrapper.enhancedEmails = new List<Object>();
            if (trackerEmails != null) {
                for (EmailMessage email : trackerEmails) {
                    Map<String, Object> emailData = new Map<String, Object>();
                    emailData.put('Id', email.Id);
                    emailData.put('Subject', email.Subject);
                    emailData.put('FromAddress', email.FromAddress);
                    emailData.put('ToAddress', email.ToAddress);
                    emailData.put('TextBody', email.TextBody);
                    emailData.put('HtmlBody', email.HtmlBody);
                    emailData.put('CreatedDate', email.CreatedDate);
                    emailData.put('ParentId', email.ParentId);
                    emailData.put('RelatedToId', email.RelatedToId);
                    wrapper.enhancedEmails.add(emailData);
                }
            }
            
            wrappedRecords.add(wrapper);
        }

        List<Case> parentCases = CaseSelector.newInstance()
            .selectOnboardingInProgressParentCasesByAccountId(new Set<Id>{ accountId }, VenlinkDatabase.getWithoutSharingInstance());

        List<Account> accountRecord = AccountSelector.newInstance()
            .selectByIds(
                new Set<Id>{ accountId },
                VenlinkDatabase.getWithoutSharingInstance()
            );

        if (!accountRecord.isEmpty()) {
            String clientAccountId = accountRecord[0].Client_Account__c;

            List<Contact> contactList = ContactSelector.newInstance()
                .selectByAccountId(
                    new Set<Id>{ clientAccountId },
                    VenlinkDatabase.getWithoutSharingInstance()
                );

            Set<Id> contactIds = new Set<Id>();
            for (Contact contact : contactList) {
                contactIds.add(contact.Id);
            }
            List<User> users = UserSelector.newInstance()
                .selectByContactId(contactIds, VenlinkDatabase.getWithoutSharingInstance());

            returnMap.put('assignedToUsers', users);
        }

        returnMap.put('wrappedRecords', wrappedRecords);
        returnMap.put('parentCases', parentCases);
        return returnMap;
    }

    @AuraEnabled
    public static void updateTimelineTrackerStatus(Id timelineTrackerId, String status) {
        // System.debug('Updating status for Timeline Tracker ID: ' + timelineTrackerId + ' to: ' + status);

        if (String.isBlank(timelineTrackerId) || String.isBlank(status)) {
            throw new IllegalArgumentException('Timeline Tracker ID and Status must not be blank.');
        }

        // Use the selector class to fetch the Timeline Tracker record
        VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
        Timeline_Tracker__c tracker = TimelineTrackerSelector.newInstance()
            .selectById(timelineTrackerId, db);
        // System.debug('Tracker record:------' + tracker);

        // If trying to mark as completed, check for open issues first
        if (status == TimelineTrackerConstants.STATUS_COMPLETED) {
            // System.debug('Checking for non-closed issues before marking timeline tracker as completed');
            
            // Check for issues related to this timeline tracker that are not closed
            List<Issue__c> timelineTrackerIssues = IssueSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ timelineTrackerId }, db);
            
            // Filter for open issues (not closed)
            // Based on picklist values: Open, Close, On Hold
            List<Issue__c> openIssues = new List<Issue__c>();
            for (Issue__c issue : timelineTrackerIssues) {
                // Only allow completion if all issues are 'Close' status
                if (issue.Issue_Status__c != 'Closed') {
                    openIssues.add(issue);
                }
            }
            
            // Check for open action items (tasks with Type = 'Action Item' and Status != 'Completed')
            List<Task> timelineTrackerTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ timelineTrackerId }, db);
            
            List<Task> openActionItems = new List<Task>();
            for (Task task : timelineTrackerTasks) {
                if (task.Type == 'Action Item' && task.Status != 'Completed') {
                    openActionItems.add(task);
                }
            }
            
            // Prepare validation message
            if (!openIssues.isEmpty() || !openActionItems.isEmpty()) {
                String errorMessage = 'Cannot complete this step. ';
                
                if (!openIssues.isEmpty() && !openActionItems.isEmpty()) {
                    errorMessage += openIssues.size() + ' issue(s) and ' + 
                                  openActionItems.size() + ' action item(s) must be resolved first.';
                } else if (!openIssues.isEmpty()) {
                    errorMessage += openIssues.size() + ' issue(s) must be closed first.';
                } else {
                    errorMessage += openActionItems.size() + ' action item(s) must be completed first.';
                }
                
                throw new CustomAuraHandledException(errorMessage);
            }
        }

        // Update the status
        tracker.Status__c = status;
        
        // Update Modified_Date__c and Modified_By__c when marking as completed
        if (status == TimelineTrackerConstants.STATUS_COMPLETED) {
            tracker.Modified_Date__c = System.now();
            tracker.Modified_By__c = UserInfo.getUserId();
        }
        
        update tracker;

        // System.debug('Status updated successfully for Timeline Tracker ID: ' + timelineTrackerId);
    }

    /**
     * Helper method to get Assessment record type ID by developer name
     * Made public to allow access from TimelineTrackerTriggerHelper
     */
    public static Id getAssessmentRecordTypeId(String developerName) {
        RecordTypeInfo recordTypeInfo = Schema.SObjectType.Assessments__c
            .getRecordTypeInfosByDeveloperName()
            .get(developerName);

        if (recordTypeInfo != null && recordTypeInfo.isActive()) {
            return recordTypeInfo.getRecordTypeId();
        }

        throw new IllegalArgumentException('RecordType with DeveloperName ' + developerName + ' not found or inactive for Assessments__c.');
    }

    /**
     * Manually starts a stage by setting all its timeline tracker steps to In Progress
     * This provides an alternative to the automatic progression that happens in the trigger
     * Also creates a case for the stage being started (except for Account Management)
     * 
     * @param accountId The Account ID for which to start the stage
     * @param stageName The name of the stage to start (e.g., "Due Diligence", "Contract Negotiation")
     * @param stageStepCodes List of timeline tracker codes that belong to this stage
     * @return String Case ID if a case was created, null if no case was created
     */
    @AuraEnabled
    public static String startStageManually(Id accountId, String stageName, List<String> stageStepCodes) {
        //System.debug('TT.startStageManually - ENTER accountId=' + accountId + ', stageName=' + stageName + ', stageStepCodes=' + String.valueOf(stageStepCodes));
        
        if (String.isBlank(accountId) || String.isBlank(stageName) || stageStepCodes == null || stageStepCodes.isEmpty()) {
            throw new IllegalArgumentException('Account ID, Stage Name, and Stage Step Codes must not be blank.');
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            Id actualRecordTypeId = getRecordTypeId('Actual');
            
            // Get account details for case creation
            List<Account> accountList = AccountSelector.newInstance()
                .selectByIds(new Set<Id>{ accountId }, db);
            
            if (accountList.isEmpty()) {
                throw new AuraHandledException('Account not found with ID: ' + accountId);
            }
            
            Account vendorAccount = accountList[0];
            //System.debug('TT.startStageManually - Loaded vendorAccount Id=' + vendorAccount.Id + ', Name=' + vendorAccount.Name + ', ParentId=' + vendorAccount.ParentId);
            
            // Query timeline trackers for this stage
            TimelineTrackerSelector.API selector = TimelineTrackerSelector.newInstance();
            List<Timeline_Tracker__c> stageTrackers = selector.selectByAccountIdCodeAndRecordTypeId(
                actualRecordTypeId, 
                accountId, 
                stageStepCodes, 
                db
            );
            
            if (stageTrackers.isEmpty()) {
                throw new AuraHandledException('No timeline tracker records found for stage: ' + stageName);
            }
            //System.debug('TT.startStageManually - Found ' + stageTrackers.size() + ' timeline trackers for stage ' + stageName + ' and account ' + accountId);
            
            // Filter to only update trackers that are "Not Started" 
            // This allows manual starting without dependency validation
            List<Timeline_Tracker__c> trackersToStart = new List<Timeline_Tracker__c>();
            for (Timeline_Tracker__c tracker : stageTrackers) {
                if (tracker.Status__c == TimelineTrackerConstants.STATUS_NOT_STARTED) {
                    tracker.Status__c = TimelineTrackerConstants.STATUS_IN_PROGRESS;
                    tracker.Start_Date__c = System.now();
                    tracker.Modified_By__c = UserInfo.getUserId();
                    tracker.Modified_Date__c = System.now();
                    trackersToStart.add(tracker);
                    //System.debug('TT.startStageManually - Starting tracker Id=' + tracker.Id + ', Title=' + tracker.Title__c + ', Code=' + tracker.Code__c);
                }
            }
            
            if (trackersToStart.isEmpty()) {
                throw new AuraHandledException('All steps in the ' + stageName + ' stage are already started or completed.');
            }
            
            // Update the timeline trackers
            //System.debug('TT.startStageManually - Updating ' + trackersToStart.size() + ' trackers to In Progress');
            update trackersToStart;
            
            String caseId = null;
            // Create case for the stage being started (except for Account Management)
            if (stageName != 'Account Management') {
                caseId = createCaseForStage(accountId, stageName, vendorAccount.Name);
                //System.debug('TT.startStageManually - Created/located Case Id=' + caseId + ' for stage ' + stageName);
            }
            
            // Create auto-tasks and assessments for VenLink responsible trackers
            Set<Id> accountIds = new Set<Id>{ accountId };
            //System.debug('TT.startStageManually - Creating VenLink tasks and standard assessments for accountIds=' + accountIds);
            createVenLinkTasks(accountIds);
            createAssessmentRecords(accountIds);
            
            // Create Due Diligence assessments when stage indicates Due Diligence by name OR codes
            List<String> ddCodes = new List<String>{
                TimelineTrackerConstants.CONDUCT_HEALTH_AND_SAFETY_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_CYBER_SECURITY_AND_DATA_PRIVACY_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_COMPREHENSIVE_DUE_DILIGENCE_ASSESSMENT
            };
            Boolean hasDueDiligenceCodes = false;
            for (String code : stageStepCodes) {
                if (ddCodes.contains(code)) { hasDueDiligenceCodes = true; break; }
            }
            if (stageName == 'Due Diligence' || hasDueDiligenceCodes) {
                //System.debug('TT.startStageManually - Creating Due Diligence assessments for accountIds=' + accountIds + ' (stageName=' + stageName + ', hasDDCodes=' + hasDueDiligenceCodes + ')');
                createDueDiligenceAssessmentRecords(accountIds);
            }

            //System.debug('TT.startStageManually - SUCCESS started ' + trackersToStart.size() + ' steps for stage: ' + stageName + ', returning caseId=' + caseId);
            return caseId;
            
        } catch (Exception e) {
            //System.debug(LoggingLevel.ERROR, 'TT.startStageManually - ERROR for accountId=' + accountId + ', stageName=' + stageName + ' -> ' + e.getMessage());
            throw new AuraHandledException('Failed to start stage ' + stageName + ': ' + e.getMessage());
        }
    }
    
    /**
     * Creates a case for the specified stage, similar to Cust_VendorApproveHelper logic
     * Also sends notifications similar to the original helper
     * @param accountId The vendor account ID
     * @param stageName The stage name (Due Diligence, Contract Negotiation, etc.)
     * @param accountName The account name for case subject
     * @return String The ID of the created case, null if no case was created
     */
    private static String createCaseForStage(Id accountId, String stageName, String accountName) {
        try {
            Case newCase = new Case();
            newCase.AccountId = accountId;
            newCase.Type = 'Vendor Onboarding';
            
            // Set subtype and subject based on stage name, following Cust_VendorApproveHelper pattern
            if (stageName == 'Due Diligence') {
                newCase.Subtype__c = 'Business Verification';
                newCase.Subject = 'Business Verification - Vendor Onboarding for Account - ' + accountName;
            } else if (stageName == 'Contract Negotiation') {
                newCase.Subtype__c = 'Contract Negotiation';
                newCase.Subject = 'Contract Negotiation - Vendor Onboarding for Account - ' + accountName;
            } else if (stageName == 'Insurance Verification') {
                newCase.Subtype__c = 'Insurance Verification';
                newCase.Subject = 'Insurance Verification - Vendor Onboarding for Account - ' + accountName;
            } else if (stageName == 'Onboarding Completed') {
                newCase.Subtype__c = 'Complete Onboarding';
                newCase.Subject = 'Complete Onboarding - Vendor Onboarding for Account - ' + accountName;
            } else {
                // Generic case for other stages
                newCase.Subtype__c = stageName;
                newCase.Subject = stageName + ' - Vendor Onboarding for Account - ' + accountName;
            }
            
            // Check if a case already exists for this account and subtype to avoid duplicates
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            List<Case> existingCases = CaseSelector.newInstance()
                .selectByAccountIdsAndSubtype(new Set<Id>{ accountId }, newCase.Subtype__c, db);
            
            if (existingCases.isEmpty()) {
                insert newCase;
                // System.debug('Created case for stage: ' + stageName + ', Account: ' + accountName + ', Case ID: ' + newCase.Id);
                
                return newCase.Id;
                
            } else {
                // System.debug('Case already exists for stage: ' + stageName + ', Account: ' + accountName + ', skipping creation');
                return existingCases[0].Id; // Return existing case ID
            }
            
        } catch (Exception e) {
            // System.debug('Error creating case for stage ' + stageName + ': ' + e.getMessage());
            // Don't throw exception here to avoid blocking the main stage start process
            return null;
        }
    }
    
    @AuraEnabled
    public static void processTimelineTrackers(Id parentId, List<String> currentStepCodes, List<String> nextStepCodes) {
        // System.debug('Vendor Request ID: ' + parentId + ', Current Codes: ' + currentStepCodes + ', Next Codes: ' + nextStepCodes);

        // Input validation
        if (parentId == null || currentStepCodes == null || currentStepCodes.isEmpty() || nextStepCodes == null || nextStepCodes.isEmpty()) {
            throw new IllegalArgumentException('Vendor Request ID, Current Step Codes, and Next Step Codes must not be blank.');
        }

        Id actualRecordTypeId = getRecordTypeId('Actual');
        VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
        String idPrefix = String.valueOf(parentId).substring(0, 3);
        Id userToSet = UserInfo.getUserId(); // Default to current user

        if (idPrefix == Vendor_Request__c.SObjectType.getDescribe().getKeyPrefix()) {
            List<Vendor_Request__c> requests = VendorRequestSelector.newInstance()
                .selectById(new Set<Id>{parentId}, db);
        } else if (idPrefix == Account.SObjectType.getDescribe().getKeyPrefix()) {
            List<Account> accountList = AccountSelector.newInstance()
                .selectByIds(new Set<Id>{parentId}, db);

            // 🔍 Special logic for APPROVE_VENDOR_REQUEST
            if (currentStepCodes.contains('APPROVE_VENDOR_REQUEST') && !accountList.isEmpty()) {
                Account acc = accountList[0];
                if (acc.Request_Approver__c != null && isValidUserId(acc.Request_Approver__c)) {
                    userToSet = acc.Request_Approver__c;
                    // System.debug('UserToSet assigned from Account.Request_Approver__c: ' + userToSet);
                } else {
                    // System.debug('Request_Approver__c is null or invalid, keeping default user: ' + userToSet);
                }
            }
        } else {
            throw new IllegalArgumentException('Invalid parentId. Must be Vendor_Request__c or Account.');
        }

        // Final safety check
        if (userToSet == null || !isValidUserId(userToSet)) {
            userToSet = UserInfo.getUserId();
            // System.debug('userToSet was null or invalid, falling back to current user: ' + userToSet);
        }

        TimelineTrackerSelector.API selector = TimelineTrackerSelector.newInstance();
        List<Timeline_Tracker__c> trackersToUpdate;
        List<Timeline_Tracker__c> trackersToStart;

        if (idPrefix == Vendor_Request__c.SObjectType.getDescribe().getKeyPrefix()) {
            // System.debug('Processing Vendor_Request__c with ID: ' + parentId);
            trackersToUpdate = selector.selectByRecordTypeIdRequestIdAndCode(actualRecordTypeId, parentId, currentStepCodes, db);
            trackersToStart = selector.selectByRecordTypeIdRequestIdAndCode(actualRecordTypeId, parentId, nextStepCodes, db);
        } else {
            // System.debug('Processing Account with ID: ' + parentId);
            trackersToUpdate = selector.selectByAccountIdCodeAndRecordTypeId(actualRecordTypeId, parentId, currentStepCodes, db);
            trackersToStart = selector.selectByAccountIdCodeAndRecordTypeId(actualRecordTypeId, parentId, nextStepCodes, db);
        }

        // System.debug('Trackers to Update: ' + trackersToUpdate);
        // System.debug('Trackers to Start: ' + trackersToStart);

        // 🚫 Mark current trackers as Completed
        Set<Id> updatedIds = new Set<Id>();
        for (Timeline_Tracker__c tracker : trackersToUpdate) {
            updatedIds.add(tracker.Id);
            tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
            tracker.Modified_By__c = userToSet;
            tracker.Modified_Date__c = System.now();
        }

        // Filter out already-updated trackers and only start trackers that are not already completed
        List<Timeline_Tracker__c> filteredTrackers = new List<Timeline_Tracker__c>();
        for (Timeline_Tracker__c tracker : trackersToStart) {
            // Don't set to In Progress if it's already been marked as completed in this transaction
            // or if it's already completed in the database
            if (!updatedIds.contains(tracker.Id) && 
                tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                filteredTrackers.add(tracker);
            }
        }

        // Set status = In Progress
        for (Timeline_Tracker__c tracker : filteredTrackers) {
            tracker.Status__c = TimelineTrackerConstants.STATUS_IN_PROGRESS;
            tracker.Start_Date__c = System.now();
        }

        // System.debug('Filtered Trackers to Start: ' + filteredTrackers);

        // DML
        if (!trackersToUpdate.isEmpty()) {
            update trackersToUpdate;
            // System.debug('Successfully updated ' + trackersToUpdate.size() + ' trackers to completed');
        }

        if (!filteredTrackers.isEmpty()) {
            update filteredTrackers;
            // System.debug('Successfully updated ' + filteredTrackers.size() + ' trackers to in progress');
        }
    }


    /**
     * Helper method to validate if a User ID is valid and accessible
     */
    private static Boolean isValidUserId(Id userId) {
        if (userId == null) {
            return false;
        }
        
        List<User> userCheck = UserSelector.newInstance()
            .selectActiveUsersById(new Set<Id>{ userId }, VenlinkDatabase.getWithoutSharingInstance());
        return !userCheck.isEmpty();
    }

  @AuraEnabled
    public static Map<String,Object> getContactName(Id issueId) {
        Map<String,Object> returnMap = new Map<String,Object>();

        List<Issue__c> issues = IssueSelector.newInstance()
            .selectById(new Set<Id>{ issueId }, VenlinkDatabase.getWithoutSharingInstance());

        if (issues.isEmpty()) return returnMap;

        Issue__c issue = issues[0];
        Id vendorId          = issue.Vendor_Account__c;
        String issueType     = issue.Issue_Type__c;
        String issueCategory = issue.Issue_category__c;
        returnMap.put('issueType', issueType);
        returnMap.put('issueCategory', issueCategory);

        List<EmailMessage> emailMessages = EmailMessageSelector.newInstance()
            .selectByIssueIds(new Set<Id>{ issueId }, VenlinkDatabase.getWithoutSharingInstance());
        returnMap.put('emailMessages', emailMessages);

        return returnMap;
    }



    public static void createVenLinkTasks(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            return;
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();            
            
            // System.debug('Creating VenLink tasks for account IDs: ' + accountIds);
            
            // Query timeline trackers for VenLink responsible party with Vendor Registration stage using selector
            List<Timeline_Tracker__c> allVenlinkTrackers = TimelineTrackerSelector.newInstance()
                .selectByAccountIdsAndResponsiblePartyAndStage(accountIds, 'VenLink', 'Vendor Registration', 'Actual', db);
            
            // System.debug('Found ' + allVenlinkTrackers.size() + ' VenLink timeline trackers before filtering');
            
            // Filter out specific codes that should not have tasks created
            Set<String> excludedCodes = new Set<String>{
                TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT
               // TimelineTrackerConstants.REVIEW_AND_APPROVE_VENDOR_REGISTRATION_ONBOARDING_STAGE
            };
            
            List<Timeline_Tracker__c> venlinkTrackers = new List<Timeline_Tracker__c>();
            for (Timeline_Tracker__c tracker : allVenlinkTrackers) {
                // System.debug('Processing tracker with code: ' + tracker.Code__c + ', excluded: ' + excludedCodes.contains(tracker.Code__c));
                if (!excludedCodes.contains(tracker.Code__c)) {
                    venlinkTrackers.add(tracker);
                } else {
                    // System.debug('Excluding tracker with code: ' + tracker.Code__c + ' for account: ' + tracker.Vendor_Account__c);
                }
            }
            
            // System.debug('Found ' + venlinkTrackers.size() + ' VenLink timeline trackers after excluding specific codes');
            
            if (venlinkTrackers.isEmpty()) {
                // System.debug('No VenLink timeline trackers found for the provided account IDs after excluding specific codes. All ' + allVenlinkTrackers.size() + ' trackers were filtered out.');
                return;
            }
            
            // Get tracker IDs for checking existing tasks
            Set<Id> trackerIds = new Set<Id>();
            for (Timeline_Tracker__c tracker : venlinkTrackers) {
                trackerIds.add(tracker.Id);
            }
            
            // Check for existing auto-created tasks for these timeline trackers
            List<Task> existingTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(trackerIds, db);
            
            // Create a set of tracker IDs that already have tasks
            Set<Id> trackersWithExistingTasks = new Set<Id>();
            for (Task existingTask : existingTasks) {
                if (existingTask.Timeline_Tracker__c != null && existingTask.Is_Support_Auto_Task__c == true) {
                    trackersWithExistingTasks.add(existingTask.Timeline_Tracker__c);
                }
            }
            
            // Query parent cases with subtype = 'Vendor Registration' using selector
            List<Case> parentCases = CaseSelector.newInstance()
                .selectByAccountIdsAndSubtype(accountIds, 'Vendor Registration', db);
            
            // System.debug('Found ' + parentCases.size() + ' parent cases with Vendor Registration subtype');
            
            // Create a map of Account ID to Case for easy lookup
            Map<Id, Case> accountToCaseMap = new Map<Id, Case>();
            for (Case parentCase : parentCases) {
                accountToCaseMap.put(parentCase.AccountId, parentCase); // key = AccountId, value = full Case
                // System.debug('Mapped case ' + parentCase.Id + ' to account ' + parentCase.AccountId);
            }
            
            // System.debug('Account to Case mapping created with ' + accountToCaseMap.size() + ' entries');
            
            List<Task> tasksToCreate = new List<Task>();
            
            for(Timeline_Tracker__c tracker : venlinkTrackers) {
                // System.debug('Processing tracker: ' + tracker.Id + ' for vendor account: ' + tracker.Vendor_Account__c);
                
                // Skip creating task if one already exists for this timeline tracker
                if (trackersWithExistingTasks.contains(tracker.Id)) {
                    // System.debug('Task already exists for timeline tracker: ' + tracker.Id + ', skipping creation');
                    continue;
                }
                
                // Get the parent case for this account
                Case parentCase = accountToCaseMap.get(tracker.Vendor_Account__c);
                
                if(parentCase != null) {
                    // System.debug('Found parent case ' + parentCase.Id + ' for tracker ' + tracker.Id);
                    Task newTask = new Task();
                    newTask.Subject = tracker.Title__c;
                    newTask.Description = 'Please complete the task related to ' + tracker.Title__c;
                    newTask.Status = 'Not Started';
                    newTask.Priority = 'Normal';
                    newTask.Type = 'Support';
                    newTask.ActivityDate = Date.today().addDays(7); // Due date 7 days from now
                    newTask.WhatId = parentCase.Id; // Link to parent case with Vendor Registration subtype
                    newTask.Timeline_Tracker__c = tracker.Id; // Custom field to maintain timeline tracker reference
                    newTask.OwnerId = parentCase.OwnerId; // Set owner to the parent case owner
                    newTask.Is_Support_Auto_Task__c = true; // Custom field to indicate this is an auto-created task for support
                    tasksToCreate.add(newTask);
                    // System.debug('Created task for tracker: ' + tracker.Id + ' with subject: ' + newTask.Subject);
                } else {
                    // System.debug('No parent case found for vendor account: ' + tracker.Vendor_Account__c + ' for tracker: ' + tracker.Id);
                }
            }
            
            // System.debug('Total tasks to create: ' + tasksToCreate.size());
            
            if(!tasksToCreate.isEmpty()) {
                insert tasksToCreate;
                // System.debug('Successfully created ' + tasksToCreate.size() + ' tasks for VenLink responsible party');
            } else {
                // System.debug('No new tasks to create - either all timeline trackers already have existing auto-created tasks or no parent cases were found');
            }
        } catch(Exception e) {
            // System.debug('Error creating VenLink tasks: ' + e.getMessage());
            // System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }

    /**
     * Creates Assessment records automatically for specified account IDs and assessment types
     * Similar to createVenLinkTasks but for assessments
     */
    public static void createAssessmentRecords(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            return;
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Get record type IDs for the assessment record types
            Id irsRecordTypeId = getAssessmentRecordTypeId('IRS_Verification');
            Id bankRecordTypeId = getAssessmentRecordTypeId('Bank_Verification');

            // Query timeline trackers for specific assessment codes
            List<String> assessmentCodes = new List<String>{
                TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT
            };

            List<Timeline_Tracker__c> assessmentTrackers = new List<Timeline_Tracker__c>();
            
            // Get trackers for each account since the selector method only accepts single accountId
            for (Id accountId : accountIds) {
                List<Timeline_Tracker__c> trackersForAccount = TimelineTrackerSelector.newInstance()
                    .selectByAccountIdCodeAndRecordTypeId(getRecordTypeId('Actual'), accountId, assessmentCodes, db);
                assessmentTrackers.addAll(trackersForAccount);
            }

            if (assessmentTrackers.isEmpty()) {
                // System.debug('No assessment timeline trackers found for the provided account IDs');
                return;
            }

            // Get tracker IDs for checking existing assessments
            Set<Id> trackerIds = new Set<Id>();
            for (Timeline_Tracker__c tracker : assessmentTrackers) {
                trackerIds.add(tracker.Id);
            }

            // Check for existing assessments for these timeline trackers
            List<Assessments__c> existingAssessments = AssessmentSelector.newInstance()
                .selectByTimelineTrackerIds(trackerIds, db);

            // Create a set of tracker IDs that already have assessments
            Set<Id> trackersWithExistingAssessments = new Set<Id>();
            for (Assessments__c existingAssessment : existingAssessments) {
                if (existingAssessment.Timeline_Tracker__c != null) {
                    trackersWithExistingAssessments.add(existingAssessment.Timeline_Tracker__c);
                }
            }

            // Create assessments for trackers that don't have them
            List<Assessments__c> assessmentsToCreate = new List<Assessments__c>();

            for (Timeline_Tracker__c tracker : assessmentTrackers) {
                // Skip creating assessment if one already exists for this timeline tracker
                if (trackersWithExistingAssessments.contains(tracker.Id)) {
                    // System.debug('Assessment already exists for timeline tracker: ' + tracker.Id + ', skipping creation');
                    continue;
                }

                Assessments__c newAssessment = new Assessments__c();
                newAssessment.Account__c = tracker.Vendor_Account__c;
                newAssessment.Timeline_Tracker__c = tracker.Id;
                newAssessment.Comments__c = 'Assessment for ' + tracker.Title__c;
                newAssessment.Status__c = 'In Progress';
                newAssessment.Assessment_Completion_Date__c = null; // Will be set when completed

                // Set record type based on tracker code
                if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_IRS_VERIFICATION_ASSESSMENT) {
                    newAssessment.RecordTypeId = irsRecordTypeId;
                } else if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_BANK_VERIFICATION_ASSESSMENT) {
                    newAssessment.RecordTypeId = bankRecordTypeId;
                }

                if (newAssessment.RecordTypeId != null) {
                    assessmentsToCreate.add(newAssessment);
                }
            }

            if (!assessmentsToCreate.isEmpty()) {
                insert assessmentsToCreate;
                // System.debug('Created ' + assessmentsToCreate.size() + ' assessment records automatically');
            } else {
                // System.debug('No new assessments to create - all timeline trackers already have existing assessments');
            }

        } catch (Exception e) {
            // System.debug('Error creating assessment records: ' + e.getMessage());
        }
    }

    /**
     * Creates Assessment records for Due Diligence stage assessment trackers
     * This method creates assessments for Health and Safety, Cyber Security, and Comprehensive Due Diligence
     * @param accountIds Set of account IDs for which to create assessments
     */
    public static void createDueDiligenceAssessmentRecords(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            return;
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Get record type IDs for the Due Diligence assessment record types
            Id healthSafetyRecordTypeId = getAssessmentRecordTypeId('Health_and_Safety');
            Id cyberSecurityRecordTypeId = getAssessmentRecordTypeId('Cyber_Security');
            Id comprehensiveDDRecordTypeId = getAssessmentRecordTypeId('Due_Diligence');

            // Query timeline trackers for Due Diligence assessment codes
            List<String> dueDiligenceAssessmentCodes = new List<String>{
                TimelineTrackerConstants.CONDUCT_HEALTH_AND_SAFETY_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_CYBER_SECURITY_AND_DATA_PRIVACY_ASSESSMENT,
                TimelineTrackerConstants.CONDUCT_COMPREHENSIVE_DUE_DILIGENCE_ASSESSMENT
            };

            List<Timeline_Tracker__c> assessmentTrackers = new List<Timeline_Tracker__c>();
            
            // Get trackers for each account
            for (Id accountId : accountIds) {
                List<Timeline_Tracker__c> trackersForAccount = TimelineTrackerSelector.newInstance()
                    .selectByAccountIdCodeAndRecordTypeId(getRecordTypeId('Actual'), accountId, dueDiligenceAssessmentCodes, db);
                assessmentTrackers.addAll(trackersForAccount);
            }

            if (assessmentTrackers.isEmpty()) {
            // System.debug('No Due Diligence assessment timeline trackers found');
            return;
        }

        // Check for existing assessments by account and record type (including parent assessments)
        Map<Id, Set<String>> accountToExistingRecordTypes = new Map<Id, Set<String>>();
        
        // Get accounts to check for parent IDs
        List<Account> accounts = AccountSelector.newInstance()
            .selectByIds(accountIds, db);
        
        // Build map of account ID to parent ID
        Map<Id, Id> accountToParentMap = new Map<Id, Id>();
        Set<Id> allAccountIdsToCheck = new Set<Id>(accountIds);
        
        for (Account acc : accounts) {
            if (String.isNotBlank(acc.ParentId)) {
                accountToParentMap.put(acc.Id, acc.ParentId);
                allAccountIdsToCheck.add(acc.ParentId); // Add parent IDs to check for existing assessments
            }
        }
        
        // Link any existing parent assessments (H&S, Cyber, Due Diligence) to child trackers for visibility
        linkExistingParentAssessmentsToChildTrackers(
            assessmentTrackers,
            accountToParentMap,
            healthSafetyRecordTypeId,
            cyberSecurityRecordTypeId,
            comprehensiveDDRecordTypeId,
            db
        );
        
        // Use the existing selector method to get assessments by account IDs (now includes parents)
        List<Assessments__c> existingAssessments = AssessmentSelector.newInstance()
            .selectAssessmentByClientId(allAccountIdsToCheck, db);

        // Build map of existing record types per account (including parent assessments for children)
        for (Assessments__c existingAssessment : existingAssessments) {
            if (existingAssessment.Account__c != null && existingAssessment.RecordType?.Name != null) {
                
                // Add assessment to the account it belongs to
                if (!accountToExistingRecordTypes.containsKey(existingAssessment.Account__c)) {
                    accountToExistingRecordTypes.put(existingAssessment.Account__c, new Set<String>());
                }
                accountToExistingRecordTypes.get(existingAssessment.Account__c).add(existingAssessment.RecordType.Name);
                
                // If this is a parent assessment, also make it available to child accounts
                for (Id childAccountId : accountIds) {
                    Id parentId = accountToParentMap.get(childAccountId);
                    if (parentId == existingAssessment.Account__c) {
                        // This assessment belongs to the parent of a child account we're processing
                        if (!accountToExistingRecordTypes.containsKey(childAccountId)) {
                            accountToExistingRecordTypes.put(childAccountId, new Set<String>());
                        }
                        accountToExistingRecordTypes.get(childAccountId).add(existingAssessment.RecordType.Name);
                        System.debug('Child account ' + childAccountId + ' inheriting ' + existingAssessment.RecordType.Name + ' assessment from parent: ' + parentId);
                    }
                }
            }
        }

        // Create assessments for trackers where record type doesn't already exist for the account
        List<Assessments__c> assessmentsToCreate = new List<Assessments__c>();

        for (Timeline_Tracker__c tracker : assessmentTrackers) {
            if (tracker.Vendor_Account__c == null) {
                continue;
            }

            // Get existing record types for this account
            Set<String> existingRecordTypeNames = accountToExistingRecordTypes.get(tracker.Vendor_Account__c);
            if (existingRecordTypeNames == null) {
                existingRecordTypeNames = new Set<String>();
            }

            // Determine record type for the new assessment based on tracker code
            Id recordTypeIdToAssign;
            String recordTypeNameToAssign;

            if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_HEALTH_AND_SAFETY_ASSESSMENT) {
                recordTypeIdToAssign = healthSafetyRecordTypeId;
                recordTypeNameToAssign = 'Health and Safety';
            } else if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_CYBER_SECURITY_AND_DATA_PRIVACY_ASSESSMENT) {
                recordTypeIdToAssign = cyberSecurityRecordTypeId;
                recordTypeNameToAssign = 'Cyber Security';
            } else if (tracker.Code__c == TimelineTrackerConstants.CONDUCT_COMPREHENSIVE_DUE_DILIGENCE_ASSESSMENT) {
                recordTypeIdToAssign = comprehensiveDDRecordTypeId;
                recordTypeNameToAssign = 'Due Diligence';
            }

            // Only create new assessment if that record type doesn't already exist for this account
            // For Health & Safety and Cyber Security, check if parent has them (don't create on child if parent has them)
            if (recordTypeIdToAssign != null && !existingRecordTypeNames.contains(recordTypeNameToAssign)) {
                
                // For Health & Safety and Cyber Security assessments, create on parent if child needs them
                Id targetAccountId = tracker.Vendor_Account__c;
                Id parentId = accountToParentMap.get(tracker.Vendor_Account__c);
                
                // If this is Health & Safety or Cyber Security and account has a parent, create on parent instead
                if ((recordTypeNameToAssign == 'Health and Safety' || recordTypeNameToAssign == 'Cyber Security') 
                    && parentId != null) {
                    targetAccountId = parentId;
                    System.debug('Creating ' + recordTypeNameToAssign + ' assessment on parent account: ' + parentId + ' instead of child: ' + tracker.Vendor_Account__c);
                }
                
                Assessments__c newAssessment = new Assessments__c();
                newAssessment.Account__c = targetAccountId;
                newAssessment.Timeline_Tracker__c = tracker.Id;
                newAssessment.Comments__c = 'Assessment for ' + tracker.Title__c;
                newAssessment.Status__c = 'In Progress';
                newAssessment.Assessment_Completion_Date__c = null;
                newAssessment.RecordTypeId = recordTypeIdToAssign;

                assessmentsToCreate.add(newAssessment);
            } else {
                System.debug('Assessment with record type ' + recordTypeNameToAssign + ' already exists for account: ' + tracker.Vendor_Account__c + ' (or inherited from parent), skipping creation');
            }
        }

            if (!assessmentsToCreate.isEmpty()) {
                insert assessmentsToCreate;
                // System.debug('Created ' + assessmentsToCreate.size() + ' Due Diligence assessment records');
            } else {
                // System.debug('No new Due Diligence assessments to create - all timeline trackers already have existing assessments');
            }

        } catch (Exception e) {
            // System.debug('Error creating Due Diligence assessment records: ' + e.getMessage());
        }
    }

    /**
     * Link existing parent assessments to the child's trackers so they appear in the child's timeline
     */
    private static void linkExistingParentAssessmentsToChildTrackers(
        List<Timeline_Tracker__c> assessmentTrackers,
        Map<Id, Id> accountToParentMap,
        Id healthSafetyRecordTypeId,
        Id cyberSecurityRecordTypeId,
        Id comprehensiveDDRecordTypeId,
        VenlinkDatabase.API db
    ) {
        // try {
            if (assessmentTrackers == null || assessmentTrackers.isEmpty() || accountToParentMap == null || accountToParentMap.isEmpty()) {
                return;
            }

            // Collect unique parent IDs
            Set<Id> parentIds = new Set<Id>();
            for (Id childId : accountToParentMap.keySet()) {
                Id p = accountToParentMap.get(childId);
                if (p != null) parentIds.add(p);
            }
            if (parentIds.isEmpty()) {
                return;
            }

            // Fetch all parent assessments once
            List<Assessments__c> parentAssessments = AssessmentSelector.newInstance()
                .selectAssessmentByClientId(parentIds, db);

            // Only update parent assessments that have blank status (don't touch Timeline_Tracker__c)
            // This preserves multi-child visibility by not overwriting the tracker link
            List<Assessments__c> toUpdate = new List<Assessments__c>();
            for (Assessments__c parentAssm : parentAssessments) {
                // Only set status if it's blank - parent assessments should remain linked to parent's tracker
                if (String.isBlank(parentAssm.Status__c)) {
                    parentAssm.Status__c = 'In Progress';
                    toUpdate.add(parentAssm);
                }
            }

            if (!toUpdate.isEmpty()) {
                update toUpdate;
            }
            
            //System.debug('TT.linkExisting - Parent assessments found: ' + parentAssessments.size() + 
                        //  '. Child accounts will see these via dynamic hierarchy lookup in getActualRecords.');
        // } catch (Exception ex) {
        //     //System.debug('TT.linkExisting - Error processing parent assessments: ' + ex.getMessage());
        // }
    }

    /**
     * Updates Timeline Tracker status to Completed when associated Assessment status becomes Completed
     * This method should be called from Assessment trigger when status changes to 'Completed'
     * 
     * Usage: This method is automatically invoked from the VenlinkAssessmentTriggerProd trigger
     * when an Assessment record's Status__c field is updated to 'Completed'.
     * 
     * @param assessments List of Assessment records (Trigger.new)
     * @param oldMap Map of old Assessment records (Trigger.oldMap)
     */
    public static void updateTimelineTrackerOnAssessmentCompletion(List<Assessments__c> assessments, Map<Id, Assessments__c> oldMap) {
        if (assessments == null || assessments.isEmpty()) {
            return;
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Collect Timeline Tracker IDs for assessments that changed to 'Completed' status
            Set<Id> timelineTrackerIdsToComplete = new Set<Id>();
            
            for (Assessments__c assessment : assessments) {
                // Check if status changed to 'Completed' and there's an associated Timeline Tracker
                if (assessment.Status__c == 'Completed' && 
                    assessment.Timeline_Tracker__c != null &&
                    (oldMap == null || oldMap.get(assessment.Id).Status__c != 'Completed')) {
                    
                    timelineTrackerIdsToComplete.add(assessment.Timeline_Tracker__c);
                    // System.debug('Assessment ' + assessment.Id + ' completed, will update Timeline Tracker: ' + assessment.Timeline_Tracker__c);
                }
            }
            
            if (timelineTrackerIdsToComplete.isEmpty()) {
                // System.debug('No Timeline Trackers to update based on assessment completion');
                return;
            }
            
            // Validate that all related tasks and action items are completed before allowing assessment completion
            validateRelatedTasksAndIssuesCompletion(timelineTrackerIdsToComplete, db);
            
            // Query Timeline Trackers that need to be updated
            List<Timeline_Tracker__c> trackersToUpdate = new List<Timeline_Tracker__c>();
            for (Id trackerId : timelineTrackerIdsToComplete) {
                Timeline_Tracker__c tracker = TimelineTrackerSelector.newInstance()
                    .selectById(trackerId, db);
                if (tracker != null) {
                    trackersToUpdate.add(tracker);
                }
            }
            
            if (trackersToUpdate.isEmpty()) {
                // System.debug('No Timeline Tracker records found for update');
                return;
            }
            
            // Update Timeline Tracker status to Completed
            for (Timeline_Tracker__c tracker : trackersToUpdate) {
                if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                    tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
                    tracker.Modified_By__c = UserInfo.getUserId();
                    tracker.Modified_Date__c = System.now();
                    // System.debug('Updating Timeline Tracker ' + tracker.Id + ' status to Completed due to assessment completion');
                }
            }
            
            if (!trackersToUpdate.isEmpty()) {
                update trackersToUpdate;
                // System.debug('Successfully updated ' + trackersToUpdate.size() + ' Timeline Tracker(s) to Completed status');
            }
            
        } catch (CustomAuraHandledException e) {
            // Re-throw validation errors to prevent assessment completion
            throw e;
        } catch (Exception e) {
            // System.debug('Error updating Timeline Tracker on assessment completion: ' + e.getMessage());
            // Don't throw exception to avoid blocking assessment updates for other errors
        }
    }

    /**
     * Helper method to validate that all related tasks and action items are completed
     * before allowing assessment completion
     */
    private static void validateRelatedTasksAndIssuesCompletion(Set<Id> timelineTrackerIds, VenlinkDatabase.API db) {
        if (timelineTrackerIds == null || timelineTrackerIds.isEmpty()) {
            return;
        }
        
        try {
            List<String> validationErrors = new List<String>();
            
            // Check for incomplete tasks related to these timeline trackers
            List<Task> relatedTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(timelineTrackerIds, db);
            
            List<Task> incompleteTasks = new List<Task>();
            for (Task task : relatedTasks) {
                if (task.Status != 'Completed' && !task.IsClosed) {
                    incompleteTasks.add(task);
                }
            }
            
            if (!incompleteTasks.isEmpty()) {
                validationErrors.add('Cannot complete assessment. ' + incompleteTasks.size() + ' task(s)/action item(s) must be completed first.');
            }
            
            // Check for open issues related to these timeline trackers
            List<Issue__c> relatedIssues = IssueSelector.newInstance()
                .selectByTimelineTrackerIds(timelineTrackerIds, db);
            
            List<Issue__c> openIssues = new List<Issue__c>();
            for (Issue__c issue : relatedIssues) {
                if (issue.Issue_Status__c != 'Closed') {
                    openIssues.add(issue);
                }
            }
            
            if (!openIssues.isEmpty()) {
                validationErrors.add('Cannot complete assessment. ' + openIssues.size() + ' issue(s) must be closed first.');
            }
            
            // If there are validation errors, throw exception to prevent assessment completion
            if (!validationErrors.isEmpty()) {
                String errorMessage = String.join(validationErrors, ' ');
                throw new CustomAuraHandledException(errorMessage);
            }
            
        } catch (CustomAuraHandledException e) {
            // Re-throw validation errors
            throw e;
        } catch (Exception e) {
            // System.debug('Error validating related tasks and issues: ' + e.getMessage());
            // Don't throw exception for query errors to avoid blocking assessment updates
        }
    }

    @AuraEnabled
    public static void markTaskAsComplete(Id taskId) {
        // System.debug('Marking task as complete: ' + taskId);
        
        if (String.isBlank(taskId)) {
            throw new IllegalArgumentException('Task ID must not be blank.');
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Query the task using TaskSelector
            List<Task> tasks = TaskSelector.newInstance()
                .selectById(new Set<Id>{ taskId }, db);
            // System.debug('Tasks found: ' + tasks);
            
            if (tasks.isEmpty()) {
                throw new IllegalArgumentException('Task not found with ID: ' + taskId);
            }
            
            Task taskToUpdate = tasks[0];
            // System.debug('Task to update: ' + taskToUpdate);
            
            // If there's a related timeline tracker, check for non-closed issues first
            if (taskToUpdate.Timeline_Tracker__c != null &&  taskToUpdate.Is_Support_Auto_Task__c == true ) {
                // System.debug('Task has related Timeline Tracker: ' + taskToUpdate.Timeline_Tracker__c);
                
                // Check for issues related to this timeline tracker that are not closed
                List<Issue__c> timelineTrackerIssues = IssueSelector.newInstance()
                    .selectByTimelineTrackerIds(new Set<Id>{ taskToUpdate.Timeline_Tracker__c }, db);
                
                // Filter for open issues (not closed)
                // Based on picklist values: Open, Close, On Hold
                List<Issue__c> openIssues = new List<Issue__c>();
                for (Issue__c issue : timelineTrackerIssues) {
                    // Only allow completion if all issues are 'Closed' or 'Overridden' status
                    if (issue.Issue_Status__c != 'Closed' && issue.Issue_Status__c != 'Overridden') {
                        openIssues.add(issue);
                    }
                }
                
                // Check for open action items (tasks with Type = 'Action Item' and Status != 'Completed')
                // but exclude the current task being completed
                List<Task> timelineTrackerTasks = TaskSelector.newInstance()
                    .selectByTimelineTrackerIds(new Set<Id>{ taskToUpdate.Timeline_Tracker__c }, db);
                
                List<Task> openActionItems = new List<Task>();
                for (Task task : timelineTrackerTasks) {
                    if (task.Id != taskId && // Don't include the current task
                        task.Type == 'Action Item' && task.Status != 'Completed') {
                        openActionItems.add(task);
                    }
                }
                
                // Check for open cases related to this timeline tracker
                List<Case> timelineTrackerCases = CaseSelector.newInstance()
                    .selectByTimelineTrackerId(new Set<String>{ taskToUpdate.Timeline_Tracker__c }, db);
                
                List<Case> openCases = new List<Case>();
                for (Case caseRecord : timelineTrackerCases) {
                    if (caseRecord.Status != 'Closed' && caseRecord.Status != 'Merged') {
                        openCases.add(caseRecord);
                    }
                }
                
                // Prepare validation message
                if (!openIssues.isEmpty() || !openActionItems.isEmpty() || !openCases.isEmpty()) {
                    String errorMessage = 'Cannot complete this task. ';
                    
                    List<String> openItems = new List<String>();
                    if (!openIssues.isEmpty()) {
                        openItems.add(openIssues.size() + ' open issue(s)');
                    }
                    if (!openActionItems.isEmpty()) {
                        openItems.add(openActionItems.size() + ' open action item(s)');
                    }
                    if (!openCases.isEmpty()) {
                        openItems.add(openCases.size() + ' open case(s)');
                    }
                    
                    if (openItems.size() > 1) {
                        String lastItem = openItems.remove(openItems.size() - 1);
                        errorMessage += 'There are ' + String.join(openItems, ', ') + ' and ' + lastItem + 
                                      ' related to this timeline tracker that must be resolved first.';
                    } else if (openItems.size() == 1) {
                        errorMessage += 'There are ' + openItems[0] + ' related to this timeline tracker that must be resolved first.';
                    }
                    
                    throw new CustomAuraHandledException(errorMessage);
                }
            }
            
            // Update task status to Completed
            taskToUpdate.Status = 'Completed';
            taskToUpdate.Completed_By__c = UserInfo.getUserId();
            taskToUpdate.Completed_On__c = System.now();
            update taskToUpdate;
            
            // If there's a related timeline tracker, update its status as well
            if (taskToUpdate.Timeline_Tracker__c != null &&  taskToUpdate.Is_Support_Auto_Task__c == true ) {
                Timeline_Tracker__c tracker = TimelineTrackerSelector.newInstance()
                    .selectById(taskToUpdate.Timeline_Tracker__c, db);
                // System.debug('Tracker found: ' + tracker);
                if (tracker != null) {
                    tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
                    tracker.Modified_By__c =  taskToUpdate.Completed_By__c; // Set to task owner
                    // System.debug('Updating tracker status to completed: ' + tracker.Id);
                    tracker.Modified_Date__c = taskToUpdate.Completed_On__c;
                    update tracker;
                    // System.debug('Updated timeline tracker status to completed: ' + tracker.Id);
                }
            }
            
            // System.debug('Task marked as complete successfully: ' + taskId);
            
        } catch(Exception e) {
            // System.debug('Error marking task as complete: ' + e.getMessage());
            throw new CustomAuraHandledException('Failed to mark task as complete: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void markTaskAsIncomplete(Id taskId) {
        // System.debug('Marking task as incomplete: ' + taskId);
        
        if (String.isBlank(taskId)) {
            throw new IllegalArgumentException('Task ID must not be blank.');
        }

        try {
            // Get database instance
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Query the task using TaskSelector
            List<Task> tasks = TaskSelector.newInstance()
                .selectById(new Set<Id>{ taskId }, db);
            
            if (tasks.isEmpty()) {
                throw new IllegalArgumentException('Task not found with ID: ' + taskId);
            }
            
            Task taskToUpdate = tasks[0];
            
            // Only allow completed tasks to be marked as incomplete
            if (taskToUpdate.Status != 'Completed') {
                throw new CustomAuraHandledException('Only completed tasks can be marked as incomplete.');
            }
            
            // Update task status to In Progress
            taskToUpdate.Status = 'In Progress';
            taskToUpdate.Completed_By__c = null;
            taskToUpdate.Completed_On__c = null;
            update taskToUpdate;
            
            // System.debug('Task marked as incomplete successfully: ' + taskId);
            
        } catch(CustomAuraHandledException e) {
            throw e;
        } catch(Exception e) {
            // System.debug('Error marking task as incomplete: ' + e.getMessage());
            throw new CustomAuraHandledException('Failed to mark task as incomplete: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Timeline_Tracker__c> getAssociatedTimelineTrackersForCase(Id caseId) {
        // System.debug('Fetching associated timeline trackers for Case ID: ' + caseId);
        
        if (caseId == null) {
            throw new IllegalArgumentException('Case ID must not be null.');
        }
        set<Id> caseIds = new Set<Id>{ caseId };

        try {
            // First, get the related AccountId from the Case
            Case caseRecord = CaseSelector.newInstance()
                .selectById(caseIds, VenlinkDatabase.getWithoutSharingInstance())
                .get(0);
            if (caseRecord == null) {
                throw new IllegalArgumentException('Case not found with ID: ' + caseId);
            }
            Id accountId = caseRecord.AccountId;
            // System.debug('Associated Account ID: ' + accountId);

            if (accountId == null) {
                throw new CustomAuraHandledException('No Account associated with this Case.');
            }

            // Get RecordTypeId for 'Actual'
            Id recordTypeId = getRecordTypeId('Actual');

            // Query the timeline tracker records
            
            // Fetch timeline tracker records using the selector
             VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
        List<Timeline_Tracker__c> trackers = TimelineTrackerSelector.newInstance()
            .selectActualRecordsByAccountIdAndRecordTypeId(accountId, recordTypeId, db);
            if (trackers.isEmpty()) {
                // System.debug('No timeline trackers found for Account ID: ' + accountId);
            }
            // System.debug('Found ' + trackers.size() + ' timeline trackers for Account ID: ' + accountId);
          

            return trackers;

        } catch (Exception e) {
            throw new CustomAuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static Map<String, Object> markIssueAsComplete(String issueId){
        Map<String, Object> returnMap = new Map<String, Object>();
        try {
          String statusValue = '';  
            // Get all related tasks for this issue
            List<Task> issueRelatedTasks = TaskSelector.newInstance()
                .selectTasksRelatedToIssues(new Set<Id>{issueId}, VenlinkDatabase.getWithoutSharingInstance());
            
            // Check if any task is not completed
            for (Task t : issueRelatedTasks) {
                if (t.Status != 'Completed') {
                  statusValue = t.Status;
                  returnMap.put('Warning','Cannot close this issue. Related Action Item(s) are still incomplete and must be completed first.');
                return returnMap;
                    // AuraHandledException e = new AuraHandledException('Please complete all Action Items before closing the Issue.');
                    // e.setMessage('Please complete all Action Items before closing the Issue.');
                    // throw e;
                }  
            }

            // Get the issue record to check for related case
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            List<Issue__c> issues = IssueSelector.newInstance().selectById(new Set<Id>{issueId}, db);
            Issue__c currentIssue = issues.isEmpty() ? null : issues[0];
            
            if (currentIssue == null) {
                returnMap.put('Warning', 'Issue not found.');
                return returnMap;
            }
            
            // Check if there is a related case and if it's closed using the lookup relationship
            if (currentIssue.Case__c != null && currentIssue.Case__r != null && currentIssue.Case__r.Status != 'Closed' && currentIssue.Case__r.Status != 'Merged' ) {
                returnMap.put('Warning', 'Cannot close this issue. The related case must be closed first before closing the issue.');
                return returnMap;
            }

            Issue__c issue = new Issue__c();
            issue.Id = issueId;
            issue.Issue_Status__c ='Closed';
            update issue;
            returnMap.put('Success','Issue marked as complete successfully');
            return returnMap;
        // } catch (AuraHandledException e) {
        //     throw e;
        } catch (Exception e) {
            AuraHandledException ahe = new AuraHandledException('Error marking issue as complete: ' + e.getMessage());
            ahe.setMessage('Error marking issue as complete: ' + e.getMessage());
            throw ahe;
        }

        // List<Task> issueRelatedTasks = TaskSelector.newInstance()
        //             .selectTasksRelatedToIssues(new Set<Id>{issue.Id}, VenlinkDatabase.getWithoutSharingInstance());

        // issueRelatedTasks[0].Status = 'Completed';
        // update issueRelatedTasks;
    }

    @AuraEnabled
    public static void markTimelineTrackerAsIncomplete(Id timelineTrackerId) {
        // System.debug('Marking Timeline Tracker as Incomplete: ' + timelineTrackerId);

        if (String.isBlank(timelineTrackerId)) {
            throw new IllegalArgumentException('Timeline Tracker ID must not be blank.');
        }

        try {
            // Use the selector class to fetch the Timeline Tracker record
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            Timeline_Tracker__c tracker = TimelineTrackerSelector.newInstance()
                .selectById(timelineTrackerId, db);

            if (tracker == null) {
                throw new IllegalArgumentException('Timeline Tracker not found with ID: ' + timelineTrackerId);
            }

            // Only allow VenLink responsible party trackers to be marked as incomplete
            if (tracker.Responsible_Party__c != 'VenLink') {
                throw new CustomAuraHandledException('Only VenLink timeline trackers can be marked as incomplete.');
            }

            // Only allow completed trackers to be marked as incomplete
            if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                throw new CustomAuraHandledException('Only completed timeline trackers can be marked as incomplete.');
            }

            // Update the status to In Progress
            tracker.Status__c = TimelineTrackerConstants.STATUS_IN_PROGRESS;
            tracker.Modified_By__c = UserInfo.getUserId();
            tracker.Modified_Date__c = System.now();
            
            // Also mark associated completed tasks as incomplete
            List<Task> associatedTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ timelineTrackerId }, db);
                
            List<Task> tasksToUpdate = new List<Task>();
            for (Task task : associatedTasks) {
                if (task.Status == 'Completed') {
                    task.Status = 'In Progress';
                    task.Completed_By__c = null;
                    task.Completed_On__c = null;
                    tasksToUpdate.add(task);
                }
            }
            
            // Update tasks if any need to be marked incomplete
            if (!tasksToUpdate.isEmpty()) {
                update tasksToUpdate;
                // System.debug('Marked ' + tasksToUpdate.size() + ' associated tasks as incomplete');
            }
            
            update tracker;

            // System.debug('Timeline Tracker marked as Incomplete successfully: ' + timelineTrackerId);
        } catch (CustomAuraHandledException e) {
            throw e;
        } catch (Exception e) {
            // System.debug('Error marking Timeline Tracker as incomplete: ' + e.getMessage());
            throw new CustomAuraHandledException('Failed to mark timeline tracker as incomplete: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> validateTimelineTrackerCompletion(Id timelineTrackerId) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('canComplete', true);
        result.put('message', '');
        
        try {
            if (String.isBlank(timelineTrackerId)) {
                result.put('canComplete', false);
                result.put('message', 'Timeline Tracker ID is required.');
                return result;
            }

            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Check for open issues related to this timeline tracker
            List<Issue__c> timelineTrackerIssues = IssueSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ timelineTrackerId }, db);
            
            List<Issue__c> openIssues = new List<Issue__c>();
            for (Issue__c issue : timelineTrackerIssues) {
                if (issue.Issue_Status__c != 'Closed') {
                    openIssues.add(issue);
                }
            }
            
            // Check for open action items (tasks with Type = 'Action Item' and Status != 'Completed')
            List<Task> timelineTrackerTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ timelineTrackerId }, db);
            
            List<Task> openActionItems = new List<Task>();
            for (Task task : timelineTrackerTasks) {
                if (task.Type == 'Action Item' && task.Status != 'Completed') {
                    openActionItems.add(task);
                }
            }
            
            // Prepare validation message
            if (!openIssues.isEmpty() || !openActionItems.isEmpty()) {
                result.put('canComplete', false);
                String message = 'Cannot complete this step. ';
                
                if (!openIssues.isEmpty() && !openActionItems.isEmpty()) {
                    message += 'There are ' + openIssues.size() + ' open issue(s) and ' + 
                              openActionItems.size() + ' open action item(s) that must be resolved first.';
                } else if (!openIssues.isEmpty()) {
                    message += 'There are ' + openIssues.size() + ' open issue(s) that must be closed first.';
                } else {
                    message += 'There are ' + openActionItems.size() + ' open action item(s) that must be completed first.';
                }
                
                result.put('message', message);
            }
            
        } catch (Exception e) {
            result.put('canComplete', false);
            result.put('message', 'Error validating completion: ' + e.getMessage());
        }
        
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> validateTaskCompletion(Id taskId) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('canComplete', true);
        result.put('message', '');
        
        try {
            if (String.isBlank(taskId)) {
                result.put('canComplete', false);
                result.put('message', 'Task ID is required.');
                return result;
            }

            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Get the task details
            List<Task> tasks = TaskSelector.newInstance()
                .selectById(new Set<Id>{ taskId }, db);
            
            if (tasks.isEmpty()) {
                result.put('canComplete', false);
                result.put('message', 'Task not found.');
                return result;
            }
            
            Task taskToValidate = tasks[0];
            
            // Only validate for tasks with a Timeline Tracker
            if (taskToValidate.Timeline_Tracker__c == null) {
                // For tasks without Timeline Tracker, no specific validation needed
                return result; 
            }
            
            // Check for open issues related to this timeline tracker
            List<Issue__c> timelineTrackerIssues = IssueSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ taskToValidate.Timeline_Tracker__c }, db);
            
            List<Issue__c> openIssues = new List<Issue__c>();
            for (Issue__c issue : timelineTrackerIssues) {
                if (issue.Issue_Status__c != 'Closed') {
                    openIssues.add(issue);
                }
            }
            
            // Check for open action items (tasks with Type = 'Action Item' and Status != 'Completed')
            // but exclude the current task being validated
            List<Task> timelineTrackerTasks = TaskSelector.newInstance()
                .selectByTimelineTrackerIds(new Set<Id>{ taskToValidate.Timeline_Tracker__c }, db);
            
            List<Task> openActionItems = new List<Task>();
            for (Task task : timelineTrackerTasks) {
                if (task.Id != taskId && // Don't include the current task
                    task.Type == 'Action Item' && task.Status != 'Completed') {
                    openActionItems.add(task);
                }
            }
            
            // Prepare validation message
            if (!openIssues.isEmpty() || !openActionItems.isEmpty()) {
                result.put('canComplete', false);
                String message = 'Cannot complete this task. ';
                
                if (!openIssues.isEmpty() && !openActionItems.isEmpty()) {
                    message += 'There are ' + openIssues.size() + ' open issue(s) and ' + 
                              openActionItems.size() + ' open action item(s) related to this timeline tracker that must be resolved first.';
                } else if (!openIssues.isEmpty()) {
                    message += 'There are ' + openIssues.size() + ' open issue(s) related to this timeline tracker that must be closed first.';
                } else {
                    message += 'There are ' + openActionItems.size() + ' open action item(s) related to this timeline tracker that must be completed first.';
                }
                
                result.put('message', message);
            }
            
        } catch (Exception e) {
            result.put('canComplete', false);
            result.put('message', 'Error validating task completion: ' + e.getMessage());
        }
        
        return result;
    }
    /**
     * Updates the REQUEST_INSURANCE_COVERAGE timeline tracker to completed status
     * when the Certificial Request ID is obtained during vendor enrollment
     * @param vendorAccountId The vendor account ID
     * @param certificialRequestId The Certificial Request ID obtained from enrollment response
     */
    public static void completeInsuranceCoverageRequest(Id vendorAccountId, String certificialRequestId) {
        if (String.isBlank(vendorAccountId) || String.isBlank(certificialRequestId)) {
            // System.debug('Invalid parameters: vendorAccountId=' + vendorAccountId + ', certificialRequestId=' + certificialRequestId);
            return;
        }
        
        try {
            // Get the Actual record type ID
            Id actualRecordTypeId = getRecordTypeId('Actual');
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // CRITICAL: Validate that the Account actually has the Certificial Request ID set
            List<Account> accounts = AccountSelector.newInstance()
                .selectByIds(new Set<Id>{vendorAccountId}, db);
            
            if (accounts.isEmpty()) {
                // System.debug('Account not found: ' + vendorAccountId);
                return;
            }
            
            Account vendorAccount = accounts[0];
            
            // Validate that the Certificial Request ID on the account matches what we expect
            if (String.isBlank(vendorAccount.Certificial_Request_Id__c) || 
                vendorAccount.Certificial_Request_Id__c != certificialRequestId) {
                // System.debug('Certificial Request ID mismatch or missing. Account: ' + 
                //            vendorAccount.Certificial_Request_Id__c + ', Expected: ' + certificialRequestId);
                return;
            }
            
            // Find the REQUEST_INSURANCE_COVERAGE timeline tracker for this account
            List<Timeline_Tracker__c> insuranceCoverageTrackers = TimelineTrackerSelector.newInstance()
                .selectByAccountIdCodeAndRecordTypeId(
                    actualRecordTypeId, 
                    vendorAccountId, 
                    new List<String>{TimelineTrackerConstants.REQUEST_INSURANCE_COVERAGE}, 
                    db
                );
            
            if (insuranceCoverageTrackers.isEmpty()) {
                // System.debug('No REQUEST_INSURANCE_COVERAGE timeline tracker found for account: ' + vendorAccountId);
                return;
            }
            
            // Update the timeline tracker to completed status
            Timeline_Tracker__c tracker = insuranceCoverageTrackers[0];
            
            // Only update if not already completed
            if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
                tracker.Modified_By__c = UserInfo.getUserId();
                tracker.Modified_Date__c = System.now();
                tracker.End_Date__c = System.now();
                
                update tracker;
                
                // System.debug('Successfully completed REQUEST_INSURANCE_COVERAGE timeline tracker for account: ' + vendorAccountId + 
                //            ', Certificial Request ID: ' + certificialRequestId);
            } else {
                // System.debug('REQUEST_INSURANCE_COVERAGE timeline tracker already completed for account: ' + vendorAccountId);
            }
            
        } catch (Exception e) {
            // System.debug('Error completing REQUEST_INSURANCE_COVERAGE timeline tracker: ' + e.getMessage());
            // Log the error but don't throw to avoid blocking the main enrollment process
            LogWrapper logWrapper = new LogWrapper();
            logWrapper.logType = 'Error Log';
            logWrapper.errorMessage = 'Error completing REQUEST_INSURANCE_COVERAGE timeline tracker: ' + e.getMessage();
            logWrapper.stackTrace = e.getStackTraceString();
            logWrapper.module = 'Timeline Tracker';
            logWrapper.method = 'TimelineTrackerProcessor.completeInsuranceCoverageRequest';
            logWrapper.parameters = 'vendorAccountId: ' + vendorAccountId + ', certificialRequestId: ' + certificialRequestId;
            LogService.addLog(logWrapper);
            LogService.persistLogs();
        }
    }

    /**
     * Generic method to complete any timeline tracker by code
     * @param vendorAccountId The vendor account ID
     * @param timelineTrackerCode The timeline tracker code to complete
     */
    public static void completeTimelineTrackerByCode(Id vendorAccountId, String timelineTrackerCode) {
        if (String.isBlank(vendorAccountId) || String.isBlank(timelineTrackerCode)) {
            // System.debug('Invalid parameters: vendorAccountId=' + vendorAccountId + ', timelineTrackerCode=' + timelineTrackerCode);
            return;
        }
        
        try {
            // Get the Actual record type ID
            Id actualRecordTypeId = getRecordTypeId('Actual');
            VenlinkDatabase.API db = VenlinkDatabase.getWithoutSharingInstance();
            
            // Find the timeline tracker for this account and code
            List<Timeline_Tracker__c> timelineTrackers = TimelineTrackerSelector.newInstance()
                .selectByAccountIdCodeAndRecordTypeId(
                    actualRecordTypeId, 
                    vendorAccountId, 
                    new List<String>{timelineTrackerCode}, 
                    db
                );
            
            if (timelineTrackers.isEmpty()) {
                // System.debug('No timeline tracker found with code ' + timelineTrackerCode + ' for account: ' + vendorAccountId);
                return;
            }
            
            // Update the timeline tracker to completed status
            Timeline_Tracker__c tracker = timelineTrackers[0];
            
            // Only update if not already completed
            if (tracker.Status__c != TimelineTrackerConstants.STATUS_COMPLETED) {
                tracker.Status__c = TimelineTrackerConstants.STATUS_COMPLETED;
                tracker.Modified_By__c = UserInfo.getUserId();
                tracker.Modified_Date__c = System.now();
                tracker.End_Date__c = System.now();
                
                update tracker;
                
                // System.debug('Successfully completed timeline tracker ' + timelineTrackerCode + ' for account: ' + vendorAccountId);
            } else {
                // System.debug('Timeline tracker ' + timelineTrackerCode + ' already completed for account: ' + vendorAccountId);
            }
            
        } catch (Exception e) {
            // System.debug('Error completing timeline tracker ' + timelineTrackerCode + ': ' + e.getMessage());
            // Log the error but don't throw to avoid blocking the main process
            LogWrapper logWrapper = new LogWrapper();
            logWrapper.logType = 'Error Log';
            logWrapper.errorMessage = 'Error completing timeline tracker ' + timelineTrackerCode + ': ' + e.getMessage();
            logWrapper.stackTrace = e.getStackTraceString();
            logWrapper.module = 'Timeline Tracker';
            logWrapper.method = 'TimelineTrackerProcessor.completeTimelineTrackerByCode';
            logWrapper.parameters = 'vendorAccountId: ' + vendorAccountId + ', timelineTrackerCode: ' + timelineTrackerCode;
            LogService.addLog(logWrapper);
            LogService.persistLogs();
        }
    }
     /**
     * Overrides a conflict of interest issue by updating its status and adding comments
     * @param issueId The ID of the issue to override
     * @param overrideReason The reason for the override
     */
    public void overrideConflictOfInterestIssue(Id issueId, String overrideReason) {
        try {
            // Get the issue
            List<Issue__c> issues = IssueSelector.newInstance()
                .selectById(new Set<Id>{ issueId }, VenlinkDatabase.getWithoutSharingInstance());

            if (issues.isEmpty()) {
                throw new CustomAuraHandledException('Issue not found');
            }

            Issue__c existingIssue = issues[0];

            // Create new issue object with minimal fields for update (following same pattern as markIssueAsComplete)
            Issue__c issue = new Issue__c();
            issue.Id = issueId;
            issue.Issue_Status__c = 'Overridden';

            // Store the override reason ONLY in the Description__c field (not in Comments)
            if (String.isNotBlank(overrideReason)) {
                issue.Description__c = overrideReason.trim();
            }

            update issue;

           // System.debug('### Conflict of interest issue overridden successfully');

        } catch (Exception e) {
          //  System.debug('### Error overriding conflict of interest issue: ' + e.getMessage());

            // Log the error
            LogWrapper logWrapper = new LogWrapper();
            logWrapper.logType = 'Error Log';
            logWrapper.errorMessage = 'Error overriding conflict of interest issue: ' + e.getMessage();
            logWrapper.stackTrace = e.getStackTraceString();
            logWrapper.module = 'Timeline Tracker';
            logWrapper.method = 'TimelineTrackerProcessor.overrideConflictOfInterestIssue';
            logWrapper.parameters = 'issueId: ' + issueId + ', overrideReason: ' + overrideReason;
            LogService.addLog(logWrapper);
            LogService.persistLogs();

            throw new CustomAuraHandledException('Failed to override conflict of interest: ' + e.getMessage());
        }
    }

    /**
     * Validates if the conflict of interest issue can be overridden (all action items complete)
     * @param issueId The ID of the issue to validate
     * @return Map containing canOverride boolean and message string
     */
    public Map<String, Object> validateConflictOfInterestOverride(Id issueId) {
        Map<String, Object> result = new Map<String, Object>();
        try {
            // Query all related action items for the issue using TaskSelector
            List<Task> relatedTasks = TaskSelector.newInstance()
                .selectTasksRelatedToIssues(new Set<Id>{issueId}, VenlinkDatabase.getWithoutSharingInstance());

            // Filter for Action Item type tasks
            List<Task> actionItemTasks = new List<Task>();
            for (Task task : relatedTasks) {
                if (task.Type == 'Action Item') {
                    actionItemTasks.add(task);
                }
            }

            Integer incompleteCount = 0;
            for (Task t : actionItemTasks) {
                if (t.Status != 'Completed') {
                    incompleteCount++;
                }
            }

            if (incompleteCount > 0) {
                result.put('canOverride', false);
                result.put('message', 'Cannot override conflict of interest. ' + incompleteCount + ' action item(s) must be completed first.');
            } else {
                result.put('canOverride', true);
                result.put('message', 'All action items are complete. You may override.');
            }

        } catch (Exception ex) {
            System.debug('### Error validating conflict of interest override: ' + ex.getMessage());

            // Log the error
            LogWrapper logWrapper = new LogWrapper();
            logWrapper.logType = 'Error Log';
            logWrapper.errorMessage = 'Error validating conflict of interest override: ' + ex.getMessage();
            logWrapper.stackTrace = ex.getStackTraceString();
            logWrapper.module = 'Timeline Tracker';
            logWrapper.method = 'TimelineTrackerProcessor.validateConflictOfInterestOverride';
            logWrapper.parameters = 'issueId: ' + issueId;
            LogService.addLog(logWrapper);
            LogService.persistLogs();

            result.put('canOverride', false);
            result.put('message', 'Validation failed: ' + ex.getMessage());
        }
        return result;
    }
    
    // =================== BUSINESS HOURS CALCULATION METHODS ===================
    
    // Default business hours: Monday-Friday, 9 AM - 5 PM
    private static final Integer DEFAULT_START_HOUR = 9;
    private static final Integer DEFAULT_END_HOUR = 17;
    
    /**
     * Calculate business hours between two datetimes using Salesforce built-in method
     * @param startDateTime Start date and time
     * @param endDateTime End date and time
     * @return Decimal number of business hours
     */
    public static Decimal calculateBusinessHours(DateTime startDateTime, DateTime endDateTime) {
        if (startDateTime == null || endDateTime == null || startDateTime >= endDateTime) {
            return 0;
        }

        try {
            List<BusinessHours> businessHoursList = [SELECT Id, Name, MondayStartTime, MondayEndTime, 
                                                    TuesdayStartTime, TuesdayEndTime, WednesdayStartTime, WednesdayEndTime,
                                                    ThursdayStartTime, ThursdayEndTime, FridayStartTime, FridayEndTime,
                                                    SaturdayStartTime, SaturdayEndTime, SundayStartTime, SundayEndTime,
                                                    TimeZoneSidKey FROM BusinessHours WHERE IsDefault = true LIMIT 1];
            if (businessHoursList.isEmpty()) {
               // System.debug('No default business hours found in org');
                return 0;
            }
            
            BusinessHours bh = businessHoursList[0];
            //System.debug('Using Business Hours: ' + bh.Name + ', TimeZone: ' + bh.TimeZoneSidKey);
            //System.debug('Monday: ' + bh.MondayStartTime + ' - ' + bh.MondayEndTime);
            //System.debug('Tuesday: ' + bh.TuesdayStartTime + ' - ' + bh.TuesdayEndTime);
            //System.debug('Friday: ' + bh.FridayStartTime + ' - ' + bh.FridayEndTime);
            
            Id bhId = bh.Id;
            Long milliseconds = BusinessHours.diff(bhId, startDateTime, endDateTime);
            Decimal hours = milliseconds / (1000.0 * 60 * 60);
            
           // System.debug('Business hours calculation: start=' + startDateTime + ', end=' + endDateTime + ', milliseconds=' + milliseconds + ', hours=' + hours);
            
            // Check if business hours seems to be 24/7 (indicating misconfiguration)
            Long totalMilliseconds = endDateTime.getTime() - startDateTime.getTime();
            Decimal totalHours = totalMilliseconds / (1000.0 * 60 * 60);
            
            //System.debug('Total calendar hours: ' + totalHours + ', Business hours: ' + hours);
            
            // If business hours equals total hours, the org likely has 24/7 business hours
            // Fall back to standard 8-hour business day calculation (Mon-Fri, 8 AM - 5 PM)
            if (Math.abs(hours - totalHours) < 1) {
                //System.debug('Business hours appears to be 24/7 - using standard 8-hour business day fallback');
                return calculateStandardBusinessHours(startDateTime, endDateTime);
            }
            
            return hours;
        } catch (Exception e) {
            System.debug('Error calculating business hours: ' + e.getMessage());
            return 0;
        }
    }
    
    /**
     * Fallback method for standard business hours calculation (Mon-Fri, 8 AM - 5 PM)
     * Used when org's business hours are misconfigured as 24/7
     */
    private static Decimal calculateStandardBusinessHours(DateTime startDateTime, DateTime endDateTime) {
        if (startDateTime == null || endDateTime == null || startDateTime >= endDateTime) {
            return 0;
        }
        
        Decimal businessHours = 0;
        Date currentDate = startDateTime.date();
        Date endDate = endDateTime.date();
        
        while (currentDate <= endDate) {
            DateTime currentDateTime = DateTime.newInstance(currentDate, Time.newInstance(12, 0, 0, 0));
            String dayOfWeek = currentDateTime.format('EEEE');
            
            // Skip weekends
            if (dayOfWeek == 'Saturday' || dayOfWeek == 'Sunday') {
                currentDate = currentDate.addDays(1);
                continue;
            }
            
            // Standard business hours: 8 AM to 5 PM (9 hours)
            DateTime dayStart = DateTime.newInstance(currentDate, Time.newInstance(8, 0, 0, 0));
            DateTime dayEnd = DateTime.newInstance(currentDate, Time.newInstance(17, 0, 0, 0));
            
            DateTime effectiveStart = currentDate == startDateTime.date() ? 
                (startDateTime > dayStart ? startDateTime : dayStart) : dayStart;
            DateTime effectiveEnd = currentDate == endDateTime.date() ? 
                (endDateTime < dayEnd ? endDateTime : dayEnd) : dayEnd;
            
            if (effectiveStart < effectiveEnd) {
                Long millisDiff = effectiveEnd.getTime() - effectiveStart.getTime();
                Decimal hoursInDay = millisDiff / (1000.0 * 60 * 60);
                businessHours += hoursInDay;
            }
            
            currentDate = currentDate.addDays(1);
        }
        
       // System.debug('Standard business hours calculation result: ' + businessHours + ' hours');
        return businessHours;
    }
    
    /**
     * Calculate total actual hours (including weekends and non-business hours)
     * @param startDateTime Start date and time
     * @param endDateTime End date and time
     * @return Decimal number of actual hours
     */
    public static Decimal calculateActualHours(DateTime startDateTime, DateTime endDateTime) {
        if (startDateTime == null || endDateTime == null || startDateTime >= endDateTime) {
            return 0;
        }
        
        Long millisDiff = endDateTime.getTime() - startDateTime.getTime();
        return millisDiff / (1000.0 * 60 * 60);
    }
    
    /**
     * Calculate business days between two dates
     * @param startDateTime Start date and time
     * @param endDateTime End date and time
     * @return Integer number of business days
     */
    public static Integer calculateBusinessDays(DateTime startDateTime, DateTime endDateTime) {
        if (startDateTime == null || endDateTime == null || startDateTime >= endDateTime) {
            return 0;
        }
        
        Integer businessDays = 0;
        Date currentDate = startDateTime.date();
        Date endDate = endDateTime.date();
        
        while (currentDate <= endDate) {
            DateTime tempDateTime = DateTime.newInstance(currentDate, Time.newInstance(12, 0, 0, 0));
            String dayOfWeek = tempDateTime.format('EEEE');
            
            if (dayOfWeek != 'Saturday' && dayOfWeek != 'Sunday') {
                businessDays++;
            }
            
            currentDate = currentDate.addDays(1);
        }
        
        return businessDays;
    }
    
    /**
     * Format hours into a human-readable format
     * @param hours Decimal hours
     * @return Formatted string (e.g., "2d 3h 30m")
     */
    public static String formatHours(Decimal hours) {
        if (hours == null || hours <= 0) {
            return '0h';
        }
        
        Integer totalMinutes = (Integer)(hours * 60);
        Integer days = totalMinutes / (8 * 60); // Assuming 8-hour work day
        Integer remainingMinutes = totalMinutes - (days * 8 * 60);
        Integer hoursInDay = remainingMinutes / 60;
        Integer minutes = Math.mod(remainingMinutes, 60);
        
        List<String> parts = new List<String>();
        
        if (days > 0) {
            parts.add(days + 'd');
        }
        if (hoursInDay > 0) {
            parts.add(hoursInDay + 'h');
        }
        if (minutes > 0 || parts.isEmpty()) {
            parts.add(minutes + 'm');
        }
        
        return String.join(parts, ' ');
    }
    
    /**
     * Get time calculation summary for a record
     * @param startDateTime Start date and time
     * @param endDateTime End date and time (if null, uses current time)
     * @return Map with calculation results
     */
    public static Map<String, Object> getTimeCalculationSummary(DateTime startDateTime, DateTime endDateTime) {
        if (endDateTime == null) {
            endDateTime = DateTime.now();
        }
        
        Map<String, Object> summary = new Map<String, Object>();
        
        Decimal businessHours = calculateBusinessHours(startDateTime, endDateTime);
        Decimal actualHours = calculateActualHours(startDateTime, endDateTime);
        Integer businessDays = calculateBusinessDays(startDateTime, endDateTime);
        
        summary.put('businessHours', businessHours);
        summary.put('actualHours', actualHours);
        summary.put('businessDays', businessDays);
        summary.put('formattedBusinessHours', formatHours(businessHours));
        summary.put('formattedActualHours', formatHours(actualHours));
        summary.put('startDateTime', startDateTime);
        summary.put('endDateTime', endDateTime);
        
        return summary;
    }
    
    /**
     * Calculate stage-level business hours by finding min start and max end dates per stage
     * This calculates the actual duration of each stage, not the sum of individual record hours
     * @param wrapperRecords List of TimelineTrackerWrapper records to process  
     * @return Map<String, Decimal> where key is stage name and value is business hours duration for that stage
     */
    @AuraEnabled
    public static Map<String, Decimal> calculateStageBusinessHours(List<TimelineTrackerWrapper> wrapperRecords) {
        if (wrapperRecords == null || wrapperRecords.isEmpty()) {
            return new Map<String, Decimal>();
        }
        
        // Group records by stage and find min/max dates per stage
        Map<String, List<TimelineTrackerWrapper>> recordsByStage = new Map<String, List<TimelineTrackerWrapper>>();
        Map<String, DateTime> stageMinStartDate = new Map<String, DateTime>();
        Map<String, DateTime> stageMaxEndDate = new Map<String, DateTime>();
        
        // Group records by stage and track date ranges
        for (TimelineTrackerWrapper wrapper : wrapperRecords) {
            if (wrapper == null || String.isBlank(wrapper.stage)) {
                continue;
            }
            
            String stageName = wrapper.stage;
            
            // Group records by stage
            if (!recordsByStage.containsKey(stageName)) {
                recordsByStage.put(stageName, new List<TimelineTrackerWrapper>());
            }
            recordsByStage.get(stageName).add(wrapper);
            
            // Determine start and end dates for this record
            DateTime recordStartDate = wrapper.startDate != null ? wrapper.startDate : wrapper.createdDate;
            DateTime recordEndDate = wrapper.endDate != null ? wrapper.endDate : 
                                   (wrapper.modifiedDate != null ? wrapper.modifiedDate : DateTime.now());
            
            if (recordStartDate != null) {
                DateTime currentMinStart = stageMinStartDate.get(stageName);
                if (currentMinStart == null || recordStartDate < currentMinStart) {
                    stageMinStartDate.put(stageName, recordStartDate);
                }
            }
            
            if (recordEndDate != null) {
                DateTime currentMaxEnd = stageMaxEndDate.get(stageName);
                if (currentMaxEnd == null || recordEndDate > currentMaxEnd) {
                    stageMaxEndDate.put(stageName, recordEndDate);
                }
            }
        }
        
        // Calculate business hours for each stage based on min start to max end
        Map<String, Decimal> stageBusinessHoursMap = new Map<String, Decimal>();
        
        for (String stageName : recordsByStage.keySet()) {
            DateTime minStart = stageMinStartDate.get(stageName);
            DateTime maxEnd = stageMaxEndDate.get(stageName);
            
          //  System.debug('Stage: ' + stageName + ', Records: ' + recordsByStage.get(stageName).size());
            
            if (minStart != null && maxEnd != null && minStart < maxEnd) {
                Decimal stageDurationHours = calculateBusinessHours(minStart, maxEnd);
                stageBusinessHoursMap.put(stageName, stageDurationHours);
                
               // System.debug('Stage ' + stageName + ' duration: ' + stageDurationHours + ' hours');
            } else {
                stageBusinessHoursMap.put(stageName, 0);
                //System.debug('Stage ' + stageName + ' has no valid date range');
            }
        }
        
        return stageBusinessHoursMap;
    }
    
    /**
     * Calculate business hours and actual hours for timeline tracker records
     * @param accountId Account ID to get timeline trackers for
     * @return Map containing time calculations for customer, vendor, and venlink lists
     */
    @AuraEnabled
    public static Map<String, Object> calculateTimeMetricsForLists(Id accountId) {
        Map<String, Object> result = getActualRecords(accountId);
        
        // Get the lists from the result
        List<Object> customerList = (List<Object>) result.get('customerList');
        List<Object> vendorList = (List<Object>) result.get('vendorList');
        List<Object> venlinkList = (List<Object>) result.get('venlinkList');
        
        // Calculate time metrics for each list
        Map<String, Object> timeMetrics = new Map<String, Object>();
        
        if (customerList != null) {
            timeMetrics.put('customerTimeMetrics', calculateListTimeMetrics(customerList));
        }
        
        if (vendorList != null) {
            timeMetrics.put('vendorTimeMetrics', calculateListTimeMetrics(vendorList));
        }
        
        if (venlinkList != null) {
            timeMetrics.put('venlinkTimeMetrics', calculateListTimeMetrics(venlinkList));
        }
        
        // Add individual record time metrics to the result
        result.put('timeMetrics', timeMetrics);
        
        return result;
    }
    
    /**
     * Calculate aggregate time metrics for a list of timeline tracker records
     */
    private static Map<String, Object> calculateListTimeMetrics(List<Object> recordList) {
        Decimal totalBusinessHours = 0;
        Decimal totalActualHours = 0;
        Integer totalBusinessDays = 0;
        Integer completedRecords = 0;
        Integer inProgressRecords = 0;
        Integer notStartedRecords = 0;
        
        for (Object record : recordList) {
            if (record instanceof TimelineTrackerWrapper) {
                TimelineTrackerWrapper wrapper = (TimelineTrackerWrapper) record;
                
                if (wrapper.businessHours != null) {
                    totalBusinessHours += wrapper.businessHours;
                }
                
                if (wrapper.actualHours != null) {
                    totalActualHours += wrapper.actualHours;
                }
                
                if (wrapper.businessDays != null) {
                    totalBusinessDays += wrapper.businessDays;
                }
                
                // Count records by status
                if (wrapper.status == 'Completed') {
                    completedRecords++;
                } else if (wrapper.status == 'In Progress') {
                    inProgressRecords++;
                } else {
                    notStartedRecords++;
                }
            }
        }
        
        Map<String, Object> metrics = new Map<String, Object>();
        metrics.put('totalBusinessHours', totalBusinessHours);
        metrics.put('totalActualHours', totalActualHours);
        metrics.put('totalBusinessDays', totalBusinessDays);
        metrics.put('formattedTotalBusinessHours', formatHours(totalBusinessHours));
        metrics.put('formattedTotalActualHours', formatHours(totalActualHours));
        metrics.put('completedRecords', completedRecords);
        metrics.put('inProgressRecords', inProgressRecords);
        metrics.put('notStartedRecords', notStartedRecords);
        metrics.put('totalRecords', recordList.size());
        
        // Calculate average time per record
        if (recordList.size() > 0) {
            metrics.put('avgBusinessHoursPerRecord', totalBusinessHours / recordList.size());
            metrics.put('avgActualHoursPerRecord', totalActualHours / recordList.size());
        }
        
        return metrics;
    }
    
    // Helper methods for time calculations
    private static DateTime getLatestTime(DateTime time1, DateTime time2) {
        return time1 > time2 ? time1 : time2;
    }
    
    private static DateTime getEarliestTime(DateTime time1, DateTime time2) {
        return time1 < time2 ? time1 : time2;
    }


  public static List<EmailMessage> getEmailMessages(Id caseId) {

      List<Case> relatedCases = CaseSelector.newInstance()
          .selectById(new Set<Id>{caseId}, VenlinkDatabase.getWithoutSharingInstance());

      if (relatedCases.isEmpty()) {
          System.debug('### No Case found for Id: ' + caseId);
          return new List<EmailMessage>();
      }

      Case relatedCase = relatedCases[0];

      List<EmailMessage> emailMessages = EmailMessageSelector.newInstance()
          .selectByCaseId(new Set<Id>{relatedCase.Id}, VenlinkDatabase.getWithoutSharingInstance());

      return emailMessages;
  }

  public static List<EmailMessage> getEmailMessagesByIssueId(Id issueId) {
      if (issueId == null) {
          return new List<EmailMessage>();
      }
      List<EmailMessage> emailMessages = EmailMessageSelector.newInstance()
          .selectByIssueIds(new Set<Id>{issueId}, VenlinkDatabase.getWithoutSharingInstance());
      return emailMessages;
  }


}