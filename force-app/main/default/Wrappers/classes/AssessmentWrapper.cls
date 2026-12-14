public with sharing class AssessmentWrapper {
    @AuraEnabled
    public String assessmentId { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String accountId { get; set; }
    @AuraEnabled
    public String accountName { get; set; }
    @AuraEnabled
    public String assessmentType { get; set; }
    @AuraEnabled
    public String recordTypeId { get; set; }
    @AuraEnabled
    public Boolean ncciWorkers { get; set; }
    @AuraEnabled
    public String recordType { get; set; }
    @AuraEnabled
    public String fatalitiesValue { get; set; }
    @AuraEnabled
    public String fatalitiesRangeStatus { get; set; }
    @AuraEnabled
    public Decimal ssqScore { get; set; }
    @AuraEnabled
    public String ssqScoreStatus { get; set; }
    @AuraEnabled
    public Date assessmentDate { get; set; }
    @AuraEnabled
    public String emrRate { get; set; }
    @AuraEnabled
    public String emrRangeStatus { get; set; }
    @AuraEnabled
    public String yearStartedRecordingStatistics { get; set; }
    @AuraEnabled
    public Boolean osha300AForms { get; set; }
    @AuraEnabled
    public Boolean osha300Logs { get; set; }
    @AuraEnabled
    public Boolean ncciWorkersCompLetter { get; set; }
    @AuraEnabled
    public String trirScore { get; set; }
    @AuraEnabled
    public String trirScoreStatus { get; set; }
    @AuraEnabled
    public String fatalities { get; set; }
    @AuraEnabled
    public DateTime createdDate { get; set; }
    @AuraEnabled
    public String documentedAndSignedHSEPolicy { get; set; }
    @AuraEnabled
    public String performReviewsToMakeImprovements { get; set; }
    @AuraEnabled
    public String companyBeenProsecuted { get; set; }
    @AuraEnabled
    public String riskManagementProcedureAndRegister { get; set; }
    @AuraEnabled
    public String reportingMonthlySafetyStatistics { get; set; }
    @AuraEnabled
    public String documentedImplementedManagementSystem { get; set; }
    @AuraEnabled
    public String oshaCitationsPresent { get; set; }
    @AuraEnabled
    public String utilizeContractEmployeesTempAgencies { get; set; }
    @AuraEnabled
    public String ownRentBorrowOrLeaseEquipment { get; set; }
    @AuraEnabled
    public String vendorProvideProfessionalService { get; set; }
    @AuraEnabled
    public String vendorHaveVehiclesUsedForWork { get; set; }
    @AuraEnabled
    public String vendorTransportHazardousMaterial { get; set; }
    @AuraEnabled
    public String vendorUseAnyAircraftForWork { get; set; }
    @AuraEnabled
    public String dronesToPerformWork { get; set; }
    @AuraEnabled
    public String provideSoftwareOrAccessSystemsData { get; set; }
    @AuraEnabled
    public String vendorUseUnmannedAerialVehicles { get; set; }
    @AuraEnabled
    public String drillingDownholeUndergroundWork { get; set; }
    @AuraEnabled
    public String additionalInsuredStatus { get; set; }
    @AuraEnabled
    public String waiverOfSubrogation { get; set; }
    @AuraEnabled
    public String workWithHazardousMaterial { get; set; }
    @AuraEnabled
    public String conflictOfInterest { get; set; }
    @AuraEnabled
    public String asbestosHandling { get; set; }
    @AuraEnabled
    public Date dateVerified { get; set; }
    @AuraEnabled
    public String investigatorName { get; set; }
    @AuraEnabled
    public String phone { get; set; }
    @AuraEnabled
    public String sourceOfPhone { get; set; }
    @AuraEnabled
    public String jobSites { get; set; }
    @AuraEnabled
    public String generateAnIssue { get; set; }
    @AuraEnabled
    public String describeYourAffiliation { get; set; }
    @AuraEnabled  
    public String contractorId { get; set; }
    @AuraEnabled
    public String oiVendorId { get; set; }
    @AuraEnabled
    public String subscribedToVeriforce { get; set; }
    @AuraEnabled
    public String enrolledInOpenInvoice { get; set; }
    @AuraEnabled
    public String involvesHighRiskActivities { get; set; }
    @AuraEnabled
    public List<String> healthAndSafetyDocs { get; set; }
    @AuraEnabled
    public List<String> cyberPenetrationReport { get; set; }
    @AuraEnabled 
    public List<String> cyberInsuranceDocs { get; set; }
    @AuraEnabled
    public List<String> cyberAgreementDocs { get; set; }
    @AuraEnabled
    public List<String> tinDocs { get; set; }
    @AuraEnabled
    public List<String> achDocs { get; set; } 
    @AuraEnabled
    public String comments { get; set; }
    @AuraEnabled
    public Integer issueCount { get; set; }
    @AuraEnabled
    public String ddosMitigation { get; set; }
    @AuraEnabled
    public String regularSecurityPatches { get; set; }
    @AuraEnabled
    public String dataStorageLocation { get; set; }
    @AuraEnabled
    public String cyberInsuranceCoverage { get; set; }
    @AuraEnabled
    public String testReport { get; set; }
    @AuraEnabled
    public String dataBranch { get; set; }
    @AuraEnabled
    public String incidentResponsePlan { get; set; }
    @AuraEnabled
    public String accessToSensitive { get; set; }
    @AuraEnabled
    public String supportSSO { get; set; }
    @AuraEnabled
    public String correctiveActionFlag { get; set; }
    @AuraEnabled
    public String notes { get; set; }
    @AuraEnabled
    public Date dateOfInvestigation { get; set; }
    @AuraEnabled
    public String thirdPartySecurityAudits { get; set; }
    @AuraEnabled
    public String dataHandlingthirdPartySecurityAudits { get; set; }
    @AuraEnabled
    public String encryptData { get; set; }
    @AuraEnabled
    public String encryptionStandardsUsed { get; set; }
    @AuraEnabled
    public String enforceMFA { get; set; }
    @AuraEnabled
    public String accessControlFramework { get; set; }
    @AuraEnabled
    public String dataRetentionPolicy { get; set; }
    @AuraEnabled
    public String shareClientData { get; set; }
    @AuraEnabled
    public String doesYourCompanyComplyWithTheFollow { get; set; }
    @AuraEnabled
    public String notifyClientsOfDataBreach { get; set; }
    @AuraEnabled
    public String lastPenetrationTestReport { get; set; }
    @AuraEnabled
    public String whatTypeOfDataDoesYourServiceHave { get; set; }
    @AuraEnabled
    public String thirdPartyVettedForSecurity { get; set; }
    @AuraEnabled
    public String haveDataProcessingAgreements { get; set; }
    @AuraEnabled
    public Date investigationOpen {get; set; }
     @AuraEnabled
    public String deliverProducts { get; set; }
    @AuraEnabled
    public Date investigationClose { get; set; }
    @AuraEnabled
    public String dueDiligenceTitle { get; set; }
    @AuraEnabled
    public Boolean businessRegistration { get; set; }
    @AuraEnabled
    public Boolean permittingAndRegulatory { get; set; }
    @AuraEnabled
    public Boolean professionalLicences { get; set; }
    @AuraEnabled
    public Boolean transportation { get; set; }
    @AuraEnabled
    public String summaryOfInvestigation { get; set; }
    @AuraEnabled
    public String status { get; set; }
    @AuraEnabled
    public Boolean ownershipManagement { get; set; }
    @AuraEnabled
    public Boolean sanctionsWatchlist { get; set; }
    @AuraEnabled
    public Boolean openSourceInquiries { get; set; }
    @AuraEnabled
    public Boolean creditWorthiness { get; set; }
    @AuraEnabled
    public Boolean financialStatementReview { get; set; }
    @AuraEnabled
    public Boolean uncategorized { get; set; }
    @AuraEnabled
    public Boolean vendorCorrectiveAction { get; set; }
    @AuraEnabled
    public Boolean dataProtectionAndAccessControl { get; set; }
    @AuraEnabled public String dataProtectionDescription { get; set; }
    @AuraEnabled public String businessRegistrationDescription { get; set; }
    @AuraEnabled public String creditWorthinessDescription { get; set; }
    @AuraEnabled public String financialStatementDescription { get; set; }
    @AuraEnabled public String openSourceInquiriesDescription { get; set; }
    @AuraEnabled public String ownershipAndManagementDescription { get; set; }
    @AuraEnabled public String permittingAndRegulatoryDescription { get; set; }
    @AuraEnabled public String professionalLicensesDescription { get; set; }
    @AuraEnabled public String sanctionsAndWatchlistDescription { get; set; }
    @AuraEnabled public String transportationDescription { get; set; }
    @AuraEnabled public String uncategorizedDescription { get; set; }
    @AuraEnabled public String vendorCorrectiveDescription { get; set; }
    @AuraEnabled public String oshaInspectionLast3Years { get; set; }
    @AuraEnabled public String trainingProgramsType { get; set; }
    @AuraEnabled public String trainingFrequency { get; set; }
    @AuraEnabled public String trainingProvider { get; set; }
    @AuraEnabled public String trainingDocumentationMethod { get; set; }
    @AuraEnabled public String supervisorsHazardKnowledge { get; set; }
    @AuraEnabled public String hazardKnowledgeMethod { get; set; }
    @AuraEnabled public String operatorHazardProcedures { get; set; }
    @AuraEnabled public String jobPlanningToolType { get; set; }
    @AuraEnabled public String jobHazardAnalysisPerformed { get; set; }
    @AuraEnabled public String planningToolUsageScope { get; set; }
    @AuraEnabled public String crewInvolvedInPlanning { get; set; }
    @AuraEnabled public String planningToolInWorkArea { get; set; }
    @AuraEnabled public String hazardAnalysisMaintained { get; set; }
   
    @AuraEnabled
    public String safetyMeetingFrequency { get; set; }
    @AuraEnabled
    public String emergencyHazardTrainingMethod { get; set; }
    @AuraEnabled
    public String safetyMeetingProcess { get; set; }
    // @AuraEnabled
    // public String meetingDocumentationMethod { get; set; }
    // @AuraEnabled
    // public String siteSafetyCommunication { get; set; }

    
    @AuraEnabled public String inspectionFrequency { get; set; }
    @AuraEnabled public String inspectionDocumentationMethod { get; set; }
    @AuraEnabled public String inspectionFindingsClosure { get; set; }
    @AuraEnabled public String shortServiceIdentified { get; set; }
    @AuraEnabled public String shortServiceIdentificationMethod { get; set; }
    @AuraEnabled public String shortServiceSupervision { get; set; }
    @AuraEnabled public String useSubcontractors { get; set; }
    @AuraEnabled public String subcontractorSelectionProcess { get; set; }
    @AuraEnabled public String subcontractorComplianceVerification { get; set; }
        // Certification Section Fields
    @AuraEnabled public String signatureOfOfficerPrincipal { get; set; }
    @AuraEnabled public Date signatureDate { get; set; }
    @AuraEnabled public String printName { get; set; }
    @AuraEnabled public String telephoneNumber { get; set; }
    @AuraEnabled public String signatureAddress { get; set; }
    @AuraEnabled public String signatureTitle { get; set; }
    @AuraEnabled public String contractorName { get; set; }
    @AuraEnabled public Date safetyStatisticsDate { get; set; }
    @AuraEnabled public String emrReportYear1 { get; set; }
    @AuraEnabled public String emrReportYear2 { get; set; }
    @AuraEnabled public String emrReportYear3 { get; set; }
    @AuraEnabled public String numberOfFatalitiesYear1 { get; set; }
    @AuraEnabled public String numberOfFatalitiesYear2 { get; set; }
    @AuraEnabled public String numberOfFatalitiesYear3 { get; set; }
    @AuraEnabled public String lostRestrictedCasesYear1 { get; set; }
    @AuraEnabled public String lostRestrictedCasesYear2 { get; set; }
    @AuraEnabled public String lostRestrictedCasesYear3 { get; set; }
    @AuraEnabled public String lostWorkdayCasesYear1 { get; set; }
    @AuraEnabled public String lostWorkdayCasesYear2 { get; set; }
    @AuraEnabled public String lostWorkdayCasesYear3 { get; set; }
    @AuraEnabled public String numberOfLostWorkdayYear1 { get; set; }
    @AuraEnabled public String numberOfLostWorkdayYear2 { get; set; }
    @AuraEnabled public String numberOfLostWorkdayYear3 { get; set; }
    @AuraEnabled public String restrictedWorkdaysForYear1 { get; set; }
    @AuraEnabled public String restrictedWorkdaysForYear2 { get; set; }
    @AuraEnabled public String restrictedWorkdaysForYear3 { get; set; }
    @AuraEnabled public String hoursWorkedForYear1 { get; set; }
    @AuraEnabled public String hoursWorkedForYear2 { get; set; }
    @AuraEnabled public String hoursWorkedForYear3 { get; set; }
    @AuraEnabled public String recordableInjuriesForYear1 { get; set; }
    @AuraEnabled public String recordableInjuriesForYear2 { get; set; }
    @AuraEnabled public String recordableInjuriesForYear3 { get; set; }
    @AuraEnabled public Decimal lostTimeIncidentRateYear1 { get; set; }
    @AuraEnabled public Decimal lostTimeIncidentRateYear2 { get; set; }
    @AuraEnabled public Decimal lostTimeIncidentRateYear3 { get; set; }
    @AuraEnabled public Decimal recordableIncidentRateYear1 { get; set; }
    @AuraEnabled public Decimal recordableIncidentRateYear2 { get; set; }
    @AuraEnabled public Decimal recordableIncidentRateYear3 { get; set; }
    @AuraEnabled public Boolean informationAccuracyAcknowledgement { get; set; }

   
   
    
    public AssessmentWrapper() {}

    public AssessmentWrapper(Assessments__c assessments , Integer issueCount) {
        this.assessmentId = assessments.Id;
        this.name = assessments.Name;
        this.accountId = assessments.Account__c;
        this.accountName = assessments.Account__r.Name;
        this.assessmentType = assessments.RecordType.Name;
        this.recordTypeId = assessments.RecordTypeId;
        this.assessmentDate = assessments.Assessment_Completion_Date__c;
        this.fatalitiesValue = assessments.Fatalities_Value__c != null ? String.valueOf(assessments.Fatalities_Value__c) : null;
        this.emrRate = assessments.EMR_Rate__c;
        this.yearStartedRecordingStatistics = assessments.Year_you_Started_Recording_Statistics__c;
        this.osha300AForms = assessments.OSHA_300A_Forms_for_Past_3_Years__c;
        this.osha300Logs = assessments.OSHA_300_Logs__c;
        this.ncciWorkersCompLetter = assessments.NCCI_Workers_Comp_Letter__c;
        this.trirScore = assessments.TRIR_Score__c;
        this.fatalities = assessments.Fatalities__c;
        this.fatalitiesRangeStatus = assessments.Fatalities_Range_Status__c;
        this.emrRangeStatus = assessments.EMR_Range_Status__c;
        this.ssqScore = assessments.SSQ_Score__c;
        this.ssqScoreStatus = assessments.SSQ_Score_Status__c;
        this.trirScoreStatus = assessments.TRIR_Range_Status__c;

        this.createdDate = assessments.CreatedDate;
        this.documentedAndSignedHSEPolicy = assessments.Documented_and_Signed_HSE_Policy__c;
        this.performReviewsToMakeImprovements = assessments.Perform_Reviews_to_Make_Improvements__c;
        this.companyBeenProsecuted = assessments.Company_been_Prosecuted__c;
        this.riskManagementProcedureAndRegister = assessments.Risk_Management_Procedure_and_Register__c;
        this.reportingMonthlySafetyStatistics = assessments.Reporting_Monthly_Safety_Statistics__c;
        this.documentedImplementedManagementSystem = assessments.Documented_Implemented_Management_System__c;
        this.oshaCitationsPresent = assessments.OSHA_Citations_Present__c;
        this.utilizeContractEmployeesTempAgencies = assessments.Utilize_Contract_Employees_Temp_Agencie__c;
        this.ownRentBorrowOrLeaseEquipment = assessments.Own_Rent_Borrow_or_Lease_Equipment__c;
        this.vendorProvideProfessionalService = assessments.Vendor_provide_professional_service__c;
        this.vendorHaveVehiclesUsedForWork = assessments.Vendor_have_vehicles_used_for_work__c;
        this.vendorTransportHazardousMaterial = assessments.Vendor_transport_hazardous_material__c;
        this.vendorUseAnyAircraftForWork = assessments.Vendor_use_any_aircraft_for_work__c;
        this.provideSoftwareOrAccessSystemsData = assessments.Provide_Software_or_Access_Systems_Data__c;
        this.dronesToPerformWork = assessments.Vendor_use_unmanned_aerial_vehicles__c;
        this.drillingDownholeUndergroundWork = assessments.Drilling_Downhole_Underground_Work__c;
        this.additionalInsuredStatus = assessments.Additional_Insured_Status__c;
        this.waiverOfSubrogation = assessments.Waiver_of_Subrogation__c;
        this.workWithHazardousMaterial = assessments.Work_With_Hazardous_Material__c;
        this.asbestosHandling = assessments.Remove_Asbestos__c; 
        this.conflictOfInterest = assessments.Conflict_of_Interest__c; 
        this.dateVerified = assessments.Date_Verified__c; 
        this.investigatorName = assessments.Investigator_Name__c; 
        this.oshaInspectionLast3Years = assessments.OSHA_Inspection_Last3Years__c;
        this.trainingProgramsType = assessments.Training_Programs_Type__c;
        this.trainingFrequency = assessments.Training_Frequency__c;
        this.trainingProvider = assessments.Training_Provider__c;
        this.trainingDocumentationMethod = assessments.Training_Documentation_Method__c;
        this.supervisorsHazardKnowledge = assessments.Supervisors_Hazard_Knowledge__c;
        this.hazardKnowledgeMethod = assessments.Hazard_Knowledge_Method__c;
        this.operatorHazardProcedures = assessments.Operator_Hazard_Procedures__c;
        this.jobPlanningToolType = assessments.Job_Planning_Tool_Type__c;
        this.jobHazardAnalysisPerformed  = assessments.Job_Hazard_Analysis_Performed__c;
        this.planningToolUsageScope = assessments.Planning_Tool_Usage_Scope__c;
        this.crewInvolvedInPlanning = assessments.Crew_Involved_In_Planning__c;
        this.planningToolInWorkArea = assessments.Planning_Tool_In_Work_Area__c;
        this.hazardAnalysisMaintained = assessments.Hazard_Analysis_Maintained__c; 
        this.safetyMeetingFrequency = assessments.Safety_Meeting_Frequency__c;
        this.emergencyHazardTrainingMethod = assessments.Emergency_Hazard_Training_Method__c;
        this.safetyMeetingProcess = assessments.Safety_Meeting_Process__c;
        // this.meetingDocumentationMethod = assessments.Meeting_Documentation_Method__c;
        // this.siteSafetyCommunication = assessments.Site_Safety_Communication__c;
        this.inspectionFrequency = assessments.Inspection_Frequency__c;
        this.inspectionDocumentationMethod = assessments.Inspection_Documentation_Method__c; 
        this.inspectionFindingsClosure = assessments.Inspection_Findings_Closure__c;
        this.shortServiceIdentified = assessments.Short_Service_Identified__c;
        this.shortServiceIdentificationMethod = assessments.Short_Service_Identification_Method__c; 
        this.shortServiceSupervision = assessments.Short_Service_Supervision__c;
        this.useSubcontractors = assessments.Use_Subcontractors__c;
        this.subcontractorSelectionProcess = assessments.Subcontractor_Selection_Process__c;
        this.subcontractorComplianceVerification = assessments.Subcontractor_Compliance_Verification__c;
        this.signatureOfOfficerPrincipal = assessments.Signature_Of_Officer_Principal__c;
        this.signatureDate = assessments.Signature_Date__c;
        this.printName = assessments.Print_Name__c;
        this.telephoneNumber = assessments.Telephone_Number__c;
        this.signatureAddress = assessments.Signature_Address__c;
        this.signatureTitle = assessments.Signature_Title__c;

        this.contractorName = assessments.Contractor_Name__c;
        this.safetyStatisticsDate = assessments.Safety_Statistics_Date__c;
        this.emrReportYear1 = assessments.EMR_Report_Year_1__c != null ? String.valueOf(assessments.EMR_Report_Year_1__c) : null;
        this.emrReportYear2 = assessments.EMR_Report_Year_2__c != null ? String.valueOf(assessments.EMR_Report_Year_2__c) : null;
        this.emrReportYear3 = assessments.EMR_Report_Year_3__c != null ? String.valueOf(assessments.EMR_Report_Year_3__c) : null;
        this.numberOfFatalitiesYear1 = assessments.Number_of_Fatalities_Year_1__c != null ? String.valueOf(assessments.Number_of_Fatalities_Year_1__c) : null;
        this.numberOfFatalitiesYear2 = assessments.Number_of_Fatalities_Year_2__c != null ? String.valueOf(assessments.Number_of_Fatalities_Year_2__c) : null;
        this.numberOfFatalitiesYear3 = assessments.Number_of_Fatalities_Year_3__c != null ? String.valueOf(assessments.Number_of_Fatalities_Year_3__c) : null;
        this.lostRestrictedCasesYear1 = assessments.Lost_Restricted_Cases_Year_1__c != null ? String.valueOf(assessments.Lost_Restricted_Cases_Year_1__c) : null;
        this.lostRestrictedCasesYear2 = assessments.Lost_Restricted_Cases_Year_2__c != null ? String.valueOf(assessments.Lost_Restricted_Cases_Year_2__c) : null;
        this.lostRestrictedCasesYear3 = assessments.Lost_Restricted_Cases_Year_3__c != null ? String.valueOf(assessments.Lost_Restricted_Cases_Year_3__c) : null;
        this.lostWorkdayCasesYear1 = assessments.Lost_Workday_Cases_Year_1__c != null ? String.valueOf(assessments.Lost_Workday_Cases_Year_1__c) : null;
        this.lostWorkdayCasesYear2 = assessments.Lost_Workday_Cases_Year_2__c != null ? String.valueOf(assessments.Lost_Workday_Cases_Year_2__c) : null;
        this.lostWorkdayCasesYear3 = assessments.Lost_Workday_Cases_Year_3__c != null ? String.valueOf(assessments.Lost_Workday_Cases_Year_3__c) : null;
        this.numberOfLostWorkdayYear1 = assessments.Number_Of_Lost_Workday_Year_1__c != null ? String.valueOf(assessments.Number_Of_Lost_Workday_Year_1__c) : null;
        this.numberOfLostWorkdayYear2 = assessments.Number_Of_Lost_Workday_Year_2__c != null ? String.valueOf(assessments.Number_Of_Lost_Workday_Year_2__c) : null;
        this.numberOfLostWorkdayYear3 = assessments.Number_Of_Lost_Workday_Year_3__c != null ? String.valueOf(assessments.Number_Of_Lost_Workday_Year_3__c) : null;
        this.restrictedWorkdaysForYear1 = assessments.Restricted_Workdays_For_Year_1__c != null ? String.valueOf(assessments.Restricted_Workdays_For_Year_1__c) : null;
        this.restrictedWorkdaysForYear2 = assessments.Restricted_Workdays_For_Year_2__c != null ? String.valueOf(assessments.Restricted_Workdays_For_Year_2__c) : null;
        this.restrictedWorkdaysForYear3 = assessments.Restricted_Workdays_For_Year_3__c != null ? String.valueOf(assessments.Restricted_Workdays_For_Year_3__c) : null;
        this.hoursWorkedForYear1 = assessments.Hours_Worked_For_Year_1__c != null ? String.valueOf(assessments.Hours_Worked_For_Year_1__c) : null;
        this.hoursWorkedForYear2 = assessments.Hours_Worked_For_Year_2__c != null ? String.valueOf(assessments.Hours_Worked_For_Year_2__c) : null;
        this.hoursWorkedForYear3 = assessments.Hours_Worked_For_Year_3__c != null ? String.valueOf(assessments.Hours_Worked_For_Year_3__c) : null;
        this.recordableInjuriesForYear1 = assessments.Recordable_Injuries_For_Year_1__c != null ? String.valueOf(assessments.Recordable_Injuries_For_Year_1__c) : null;
        this.recordableInjuriesForYear2 = assessments.Recordable_Injuries_For_Year_2__c != null ? String.valueOf(assessments.Recordable_Injuries_For_Year_2__c) : null;
        this.recordableInjuriesForYear3 = assessments.Recordable_Injuries_For_Year_3__c != null ? String.valueOf(assessments.Recordable_Injuries_For_Year_3__c) : null;
        this.lostTimeIncidentRateYear1 = assessments.Lost_Time_Incident_Rate_Year_1__c ;
        this.lostTimeIncidentRateYear2 = assessments.Lost_Time_Incident_Rate_Year_2__c ;
        this.lostTimeIncidentRateYear3 = assessments.Lost_Time_Incident_Rate_Year_3__c ;
        this.recordableIncidentRateYear1 = assessments.Recordable_Incident_Rate_Year_1__c ;
        this.recordableIncidentRateYear2 = assessments.Recordable_Incident_Rate_Year_2__c ;
        this.recordableIncidentRateYear3 = assessments.Recordable_Incident_Rate_Year_3__c ;
        this.sourceOfPhone = assessments.Source_of_Phone__c;
        this.phone = assessments.Phone__c; 
        this.generateAnIssue = assessments.Generates_an_issue_and_assigns_vendor_co__c; 
        this.comments = assessments.Comments__c; 
        this.describeYourAffiliation = assessments.list_who__c; 
        this.correctiveActionFlag = assessments.Vendor_Corrective_Action__c;
        this.notes = assessments.Notes__c;
        this.dateOfInvestigation = assessments.Date_of_Investigation__c;
        this.thirdPartySecurityAudits = assessments.Has_your_company_undergone_any_third_par__c	;
        // this.dataHandlingthirdPartySecurityAudits = assessments.Has_your_company_undergone_any_third_par__c	;
        this.encryptData = assessments.Do_you_encrypt_data_at_rest_and_in_trans__c;
        this.encryptionStandardsUsed = assessments.Describe_encryption_standards_used__c;
        this.enforceMFA = assessments.Do_you_enforce_multi_factor_authenticati__c;
        this.accessControlFramework = assessments.What_access_control_framework_do_you_fo__c	;
        this.dataRetentionPolicy = assessments.What_is_your_data_retention_policy__c;
        this.shareClientData = assessments.Do_you_share_client_data_with_third_part__c;
        this.doesYourCompanyComplyWithTheFollow = assessments.Does_your_company_comply_with_the_follow__c;
        this.supportSSO = assessments.Do_you_support_Single_Sign_On_SSO__c;
        this.accessToSensitive = assessments.How_is_access_to_sensitive_data_monitore__c;
        this.dataStorageLocation = assessments.Where_is_your_data_stored__c;
        this.regularSecurityPatches = assessments.Do_you_implement_regular_security_patche__c;
        this.ddosMitigation = assessments.How_do_you_mitigate_DDoS_attacks_and_una__c;
        this.incidentResponsePlan = assessments.Does_your_company_have_an_incident_res__c;
        this.notifyClientsOfDataBreach = assessments.How_soon_do_you_notify_clients_of_a_dat__c;
        this.lastPenetrationTestReport = assessments.Can_you_provide_your_last_penetration_t__c;
        this.cyberInsuranceCoverage = assessments.Do_you_have_cyber_insurance_coverage__c;
        this.whatTypeOfDataDoesYourServiceHave = assessments.What_types_of_data_does_your_service_ha__c;
        this.haveDataProcessingAgreements = assessments.Do_you_have_Data_Processing_Agreements__c;
        this.thirdPartyVettedForSecurity = assessments.All_third_parties_vetted_for_security__c;
        this.investigationOpen = assessments.Investigation_Opened__c;
        this.investigationClose = assessments.Investigation_Closed__c;
        this.issueCount = issueCount;
        this.dueDiligenceTitle = assessments.Title__c;
        this.businessRegistration = assessments.Business_Registration_Entity_Verificatio__c;
        this.permittingAndRegulatory = assessments.Permitting_and_Regulatory__c;
        this.professionalLicences = assessments.Professional_Liscences__c;
        this.transportation = assessments.Transportation_Verification__c;
        this.ownershipManagement = assessments.Ownership_and_Management_Structure__c;
        this.sanctionsWatchlist = assessments.Sanction_and_Watchlist_Screening__c;
        this.openSourceInquiries = assessments.Open_Source_Inquiries__c;
        this.creditWorthiness = assessments.Credit_Worthiness__c;
        this.financialStatementReview = assessments.Financial_Statement_Review__c;
        this.uncategorized = assessments.UnCategorized__c;
        this.summaryOfInvestigation = assessments.Summary_of_Investigation__c;
        this.status = assessments.Status__c;
        this.jobSites = assessments.Vendor_enter_job_sites__c;
        this.deliverProducts = assessments.Deliver_Products_or_Goods__c;
        this.subscribedToVeriforce = assessments.Are_You_Subscribed_To_Veriforce__c;
        this.enrolledInOpenInvoice = assessments.Are_You_Enrolled_In_Open_Invoice__c;
        this.involvesHighRiskActivities = assessments.Involves_Powered_Trucks_Hot_Work_Heigh__c;
        this.contractorId = assessments.What_Is_Your_Contractor_ID__c;
        this.oiVendorId = assessments.What_Is_Your_OI_Vendor_ID__c;
        this.vendorCorrectiveAction = assessments.Due_Vendor_Corrective_Action__c;
        this.dataProtectionAndAccessControl = assessments.Data_Protection_Access_Control__c;
        this.businessRegistrationDescription = assessments.Business_Registration_Description__c;
        this.creditWorthinessDescription = assessments.Credit_Worthiness_Description__c;
        this.dataProtectionDescription = assessments.Data_Protection_Description__c;
        this.financialStatementDescription = assessments.Financial_Statement_Description__c;
        this.openSourceInquiriesDescription = assessments.Open_Source_Inquiries_Description__c;
        this.ownershipAndManagementDescription = assessments.Ownership_and_Management_Description__c;
        this.permittingAndRegulatoryDescription = assessments.Permitting_and_Regulatory_Description__c;
        this.professionalLicensesDescription = assessments.Professional_Licenses_Description__c;
        this.sanctionsAndWatchlistDescription = assessments.Sanctions_and_Watchlist_Description__c;
        this.transportationDescription = assessments.Transportation_Description__c;
        this.uncategorizedDescription = assessments.Uncategorized_Description__c;
        this.vendorCorrectiveDescription = assessments.Vendor_Corrective_Description__c;
        this.informationAccuracyAcknowledgement = assessments.Information_Accuracy_Acknowledgement__c;
        this.comments = assessments.Comments__c;
    }
}