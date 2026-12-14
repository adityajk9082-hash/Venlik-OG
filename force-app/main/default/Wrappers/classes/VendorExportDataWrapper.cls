public with sharing class VendorExportDataWrapper {
  @AuraEnabled
  public String Id { get; set; }
  @AuraEnabled
  public String Name { get; set; }
  @AuraEnabled
  public VendorDetailsWrapper VendorDetails { get; set; }
  @AuraEnabled
  public List<ContractWrapper> Agreements { get; set; }
  @AuraEnabled
  public List<InsuranceWrapper> Insurances { get; set; }
  @AuraEnabled
  public List<IssueWrapper> Issues { get; set; }
  @AuraEnabled
  public List<BaseAssessmentWrapper> Assessments { get; set; }
  @AuraEnabled
  public List<ContactWrapper> Contacts { get; set; }

  public VendorExportDataWrapper(Account account) {
    this.Id = account.Id;
    this.Name = account.Name;
    this.VendorDetails = new VendorDetailsWrapper(account);
    this.Agreements = new List<ContractWrapper>();
    for (Contract con : account.Contracts) {
      this.Agreements.add(new ContractWrapper(con));
    }
    this.Insurances = new List<InsuranceWrapper>();
    for (Insurance__c ins : account.Insurances__r) {
      this.Insurances.add(new InsuranceWrapper(ins));
    }

    this.Issues = new List<IssueWrapper>();
    for (Issue__c issue : account.Issues__r) {
      this.Issues.add(new IssueWrapper(issue));
    }
    this.Assessments = new List<BaseAssessmentWrapper>();
    for (Assessments__c assessment : account.Assessments__r) {
      BaseAssessmentWrapper assessmentWrapper = createAssessmentWrapper(assessment);
      if (assessmentWrapper != null) {
        this.Assessments.add(assessmentWrapper);
      }
    }
    this.Contacts = new List<ContactWrapper>();
    for (AccountContactRelation acr : account.AccountContactRelations) {
      this.Contacts.add(new ContactWrapper(acr));
    }

  }

  // Helper method to create appropriate assessment wrapper based on record type
  private static BaseAssessmentWrapper createAssessmentWrapper(Assessments__c assessment) {
    // You'll need to replace these with actual RecordType IDs from your org
    // For now, using RecordType Developer Names or you can query RecordType to get IDs
    
    if (assessment.RecordTypeId == null) {
      return null;
    }
    
    // Get RecordType developer name (you might want to cache this for performance)
    String recordTypeName = getRecordTypeName(assessment.RecordTypeId);
    
    switch on recordTypeName {
      when 'Risk' {
        return new RiskAssessmentWrapper(assessment);
      }
      when 'Health_Safety', 'Health_and_Safety' {
        return new HealthSafetyAssessmentWrapper(assessment);
      }
      when 'ACH_Authorization' {
        return new ACHAuthorizationAssessmentWrapper(assessment);
      }
      when 'TIN_Verification' {
        return new TINVerificationAssessmentWrapper(assessment);
      }
      when 'Due_Diligence' {
        return new DueDiligenceAssessmentWrapper(assessment);
      }
      when 'Cyber_Security' {
        return new CyberSecurityAssessmentWrapper(assessment);
      }
      when else {
        // Return null for unknown record types to avoid incorrect data
        System.debug('⚠️ Unknown Assessment RecordType: ' + recordTypeName + ' for Assessment ID: ' + assessment.Id);
        return null;
      }
    }
  }
  
  // Helper method to get RecordType developer name from ID
  private static String getRecordTypeName(Id recordTypeId) {
    // Cache RecordType info for performance
    if (recordTypeCache == null) {
      recordTypeCache = new Map<Id, String>();
      for (RecordType rt : [SELECT Id, DeveloperName FROM RecordType WHERE SObjectType = 'Assessments__c']) {
        recordTypeCache.put(rt.Id, rt.DeveloperName);
      }
    }
    return recordTypeCache.get(recordTypeId);
  }
  
  // Static cache for RecordType information
  private static Map<Id, String> recordTypeCache;

  // Helper method to format Address object to string
  private static String formatAddress(System.Address address) {
    if (address == null) {
      return null;
    }
    
    List<String> addressParts = new List<String>();
    
    if (String.isNotBlank(address.getStreet())) {
      addressParts.add(address.getStreet());
    }
    if (String.isNotBlank(address.getCity())) {
      addressParts.add(address.getCity());
    }
    if (String.isNotBlank(address.getState())) {
      addressParts.add(address.getState());
    }
    if (String.isNotBlank(address.getPostalCode())) {
      addressParts.add(address.getPostalCode());
    }
    if (String.isNotBlank(address.getCountry())) {
      addressParts.add(address.getCountry());
    }
    
    return String.join(addressParts, ', ');
  }

  public class ContractWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public Date AgreementDate { get; set; }
    @AuraEnabled
    public Date ExpirationDate { get; set; }
    @AuraEnabled
    public Integer ContractTerm { get; set; }
    @AuraEnabled
    public String VendorAgreementType { get; set; }
    @AuraEnabled
    public String Status { get; set; }
    @AuraEnabled
    public String ContractNumber { get; set; }
    @AuraEnabled
    public String OwnerExpirationNotice { get; set; }
    @AuraEnabled
    public String SpecialTerms { get; set; }
    @AuraEnabled
    public String Description { get; set; }
    @AuraEnabled
    public String VendorSignedByName { get; set; }
    @AuraEnabled
    public Date VendorSignedDate { get; set; }
    @AuraEnabled
    public String VendorSignedTitle { get; set; }
    @AuraEnabled
    public String ClientSignedByName { get; set; }
    @AuraEnabled
    public String ClientSignedByTitle { get; set; }
    @AuraEnabled
    public Date ClientSignedDate { get; set; }

    public ContractWrapper(Contract contract) {
      this.Id = contract.Id;
      this.AgreementDate = contract.StartDate;
      this.ExpirationDate = contract.EndDate;
      this.ContractTerm = contract.ContractTerm;
      this.VendorAgreementType = contract.Vendor_Agreement_Type__c;
      this.Status = contract.Status;
      this.ContractNumber = contract.ContractNumber;
      this.OwnerExpirationNotice = contract.OwnerExpirationNotice;
      this.SpecialTerms = contract.SpecialTerms;
      this.Description = contract.Description;
      this.VendorSignedByName = contract.CustomerSigned?.Name;
      this.VendorSignedDate = contract.CustomerSignedDate;
      this.VendorSignedTitle = contract.CustomerSignedTitle;
      // this.ClientSignedByName = contract.Client_Signed_By__r?.Name;
      // this.ClientSignedByTitle = contract.Client_Signed_By__r?.Title;
      // this.ClientSignedDate = contract.Client_Signed_Date__c;
    }
  }

  public class InsuranceWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String Name { get; set; }
    @AuraEnabled
    public String CertificateStatus { get; set; }
    @AuraEnabled
    public String Address { get; set; }
    @AuraEnabled
    public List<InsuranceRequirementWrapper> InsuranceRequirements { get; set; }

    public InsuranceWrapper(Insurance__c insurance) {
      this.Id = insurance.Id;
      this.Name = insurance.Name;
      this.CertificateStatus = insurance.Account__r.Overall_Account_Compliance__c;
      this.Address = formatAddress(insurance.Account__r.BillingAddress);
      this.InsuranceRequirements = new List<InsuranceRequirementWrapper>();
      for (Insurance_Requirement__c req : insurance.Insurance_Requirements__r) {
        this.InsuranceRequirements.add(new InsuranceRequirementWrapper(req));
      }
    }
  }

  public class InsuranceRequirementWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String Name { get; set; }
    @AuraEnabled
    public String PolicyType { get; set; }
    @AuraEnabled
    public String PolicyNumber { get; set; }
    @AuraEnabled
    public DateTime LastVerificationDate { get; set; }
    @AuraEnabled
    public String StatusToDisplay { get; set; }
    @AuraEnabled
    public String InsurerName { get; set; }
    @AuraEnabled
    public String InsurerNaic { get; set; }
    @AuraEnabled
    public String CurrentAMBestRating { get; set; }
    @AuraEnabled
    public String FinancialSize { get; set; }
    @AuraEnabled
    public String AgencyName { get; set; }
    @AuraEnabled
    public String AgentName { get; set; }
    @AuraEnabled
    public String AgentEmail { get; set; }
    @AuraEnabled
    public String EffectiveDates { get; set; }
    
    // Policy Coverage Symbols
    @AuraEnabled
    public Boolean AnyAuto { get; set; }
    @AuraEnabled
    public Boolean HiredAutosOnly { get; set; }
    @AuraEnabled
    public Boolean NonOwnedAutosOnly { get; set; }
    @AuraEnabled
    public Boolean ClaimsMade { get; set; }
    @AuraEnabled
    public Boolean Occurrence { get; set; }
    @AuraEnabled
    public Boolean PerStatute { get; set; }
    @AuraEnabled
    public Boolean StopGap { get; set; }
    @AuraEnabled
    public Boolean OwnedAutosOnly { get; set; }
    @AuraEnabled
    public Boolean ScheduledAutos { get; set; }
    @AuraEnabled
    public Boolean MCS90 { get; set; }
    
    // Limit Types - Now available through PolicyLimits collection
    // @AuraEnabled
    // public Decimal BodilyInjuryPerPerson { get; set; }
    // @AuraEnabled
    // public Decimal BodilyInjuryPerAccident { get; set; }
    // @AuraEnabled
    // public Boolean PropertyDamage { get; set; }
    // @AuraEnabled
    // public Decimal CollisionDeductible { get; set; }
    // @AuraEnabled
    // public Decimal ComprehensiveDeductible { get; set; }
    // @AuraEnabled
    // public Decimal PIPLimit { get; set; }
    // @AuraEnabled
    // public Decimal UM { get; set; }
    // @AuraEnabled
    // public Decimal UIM { get; set; }
    
    // General Aggregate Limit Applies per
    @AuraEnabled
    public Boolean Location { get; set; }
    @AuraEnabled
    public Boolean Policy { get; set; }
    @AuraEnabled
    public Boolean Project { get; set; }
    
    // Endorsement
    @AuraEnabled
    public Boolean AdditionalInsuredCheckbox { get; set; }
    @AuraEnabled
    public Boolean AdditionalInsuredCompliant { get; set; }
    @AuraEnabled
    public Boolean NonContributoryCheckbox { get; set; }
    @AuraEnabled
    public Boolean NonContributoryCompliant { get; set; }
    @AuraEnabled
    public Boolean WaiverOfSubrogationCheckbox { get; set; }
    @AuraEnabled
    public Boolean WaiverOfSubrogationCompliant { get; set; }
    
    // Policy Limits
    @AuraEnabled
    public List<PolicyLimitWrapper> PolicyLimits { get; set; }
    
    // Policy Exception History
    @AuraEnabled
    public List<PolicyExceptionHistoryWrapper> PolicyExceptionHistory { get; set; }

    public InsuranceRequirementWrapper(Insurance_Requirement__c requirement) {
      this.Id = requirement.Id;
      this.Name = requirement.Name;
      this.PolicyType = requirement.policyType__c;
      this.PolicyNumber = requirement.policyNumber__c;
      this.LastVerificationDate = requirement.lastVerificationDate__c;
      this.StatusToDisplay = requirement.Status_To_Display__c;
      this.InsurerName = requirement.insurerName__c;
      this.InsurerNaic = requirement.insurerNaic__c;
      this.CurrentAMBestRating = requirement.companyRating__c;
      this.FinancialSize = requirement.financialSizeCategoryAlpha__c;
      this.AgencyName = requirement.Agency_Name__c;
      this.AgentName = requirement.Agent_Name__c;
      this.AgentEmail = requirement.Agent_Email__c;
      
      // Format effective dates as "effectiveFrom - effectiveTo"
      String effectiveFromStr = requirement.effectiveFrom__c != null ? requirement.effectiveFrom__c.format() : '';
      String effectiveToStr = requirement.effectiveTo__c != null ? requirement.effectiveTo__c.format() : '';
      this.EffectiveDates = effectiveFromStr + ' - ' + effectiveToStr;
      
      // Policy Coverage Symbols
      this.AnyAuto = requirement.Any_Auto__c;
      this.HiredAutosOnly = requirement.Hired_Autos_Only__c;
      this.NonOwnedAutosOnly = requirement.Non_Owned_Autos_Only__c;
      this.ClaimsMade = requirement.Claims_Made__c;
      this.Occurrence = requirement.Occurrence__c;
      this.PerStatute = requirement.Per_Statute__c;
      this.StopGap = requirement.Stop_Gap__c;
      this.OwnedAutosOnly = requirement.Owned_Autos_Only__c;
      this.ScheduledAutos = requirement.Scheduled_Autos__c;
      this.MCS90 = requirement.MCS_90__c;
      
      // Limit Types
      // this.BodilyInjuryPerPerson = requirement.Bodily_Injury_Per_person__c;
      // this.BodilyInjuryPerAccident = requirement.Bodily_Injury_Per_accident__c;
      // this.PropertyDamage = requirement.Property_Damage__c;
      // this.CollisionDeductible = requirement.Collision_Deductible__c;
      // this.ComprehensiveDeductible = requirement.Comprehensive_Deductible__c;
      // this.PIPLimit = requirement.PIP_Limit__c;
      // this.UM = requirement.UM__c;
      // this.UIM = requirement.UIM__c;
      
      // General Aggregate Limit Applies per
      this.Location = requirement.Location__c;
      this.Policy = requirement.Policy__c;
      this.Project = requirement.Project__c;
      
      // Endorsement
      this.AdditionalInsuredCheckbox = requirement.Additional_Insured_Checkbox__c;
      this.AdditionalInsuredCompliant = requirement.Additional_Insured_Compliant__c;
      this.NonContributoryCheckbox = requirement.Non_Contributory_Checkbox__c;
      this.NonContributoryCompliant = requirement.Non_Contributory_Compliant__c;
      this.WaiverOfSubrogationCheckbox = requirement.Waiver_of_Subrogation_Checkbox__c;
      this.WaiverOfSubrogationCompliant = requirement.Waiver_of_Subrogation_Compliant__c;
      
      // Policy Limits
      this.PolicyLimits = new List<PolicyLimitWrapper>();
      // for (Policy_Limit__c polLim : requirement.Policy_Limits__r) {
      //   this.PolicyLimits.add(new PolicyLimitWrapper(polLim));
      // }
      
      // Policy Exception History
      this.PolicyExceptionHistory = new List<PolicyExceptionHistoryWrapper>();
      // for (Policy_Exception_History__c peh : requirement.Policy_Exceptions__r) {
      //   this.PolicyExceptionHistory.add(new PolicyExceptionHistoryWrapper(peh));
      // }
    }
  }

  public class PolicyLimitWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String LimitType { get; set; }
    @AuraEnabled
    public Decimal Limits { get; set; }
    @AuraEnabled
    public String InsuranceRequirementId { get; set; }
    @AuraEnabled
    public String InsuranceRequirementName { get; set; }
    @AuraEnabled
    public String CertificateOfInsuranceName { get; set; }
    @AuraEnabled
    public String AccountName { get; set; }
    @AuraEnabled
    public String PolicyType { get; set; }

    public PolicyLimitWrapper(Policy_Limit__c policyLimit) {
      // this.Id = policyLimit.Id;
      // this.LimitType = policyLimit.Name;
      // this.Limits = policyLimit.value__c;
      // this.InsuranceRequirementId = policyLimit.Insurance_Requirement__c;
      // this.InsuranceRequirementName = policyLimit.Insurance_Requirement__r.Name;
      // this.CertificateOfInsuranceName = policyLimit.Insurance_Requirement__r.Certificate_of_Insurance__r.Name;
      // this.AccountName = policyLimit.Insurance_Requirement__r.Certificate_of_Insurance__r.Account__r.Name;
      // this.PolicyType = policyLimit.Insurance_Requirement__r.policyType__c;
    }
  }

  public class PolicyExceptionHistoryWrapper {
    @AuraEnabled
    public String ComplianceIssue { get; set; }
    @AuraEnabled
    public String ComplianceName { get; set; }
    @AuraEnabled
    public String RequiredLimit { get; set; }
    @AuraEnabled
    public String CurrentLimit { get; set; }
    @AuraEnabled
    public String AcceptedLimit { get; set; }
    @AuraEnabled
    public String EffectiveThrough { get; set; }
    @AuraEnabled
    public String Notes { get; set; }
    @AuraEnabled
    public String CreatedBy { get; set; }
    @AuraEnabled
    public Date CreatedOn { get; set; }

    public PolicyExceptionHistoryWrapper(Policy_Exception_History__c peh) {
      this.ComplianceIssue = peh.Compliance_Type__c;
      this.ComplianceName = peh.Compliance_Name__c;
      this.RequiredLimit = peh.Required_Limit__c;
      this.CurrentLimit = peh.Current_Limit__c;
      this.AcceptedLimit = peh.Accepted_Limit__c;
      this.EffectiveThrough = peh.Expires_Date__c;
      this.Notes = peh.Exception_Comment__c;
      this.CreatedBy = peh.Created_By__c;
      this.CreatedOn = peh.Created_On__c;
    }
  }

  public class IssueWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String IssueNumber { get; set; }
    @AuraEnabled
    public String IssueCategory { get; set; }
    @AuraEnabled
    public String IssueType { get; set; }
    @AuraEnabled
    public String IssueStatus { get; set; }
    @AuraEnabled
    public Date DateResolved { get; set; }
    @AuraEnabled
    public String ResolvedBy { get; set; }
    @AuraEnabled
    public String CorrectiveActions { get; set; }
    @AuraEnabled
    public String Comments { get; set; }
    @AuraEnabled
    public String Subject { get; set; }
    @AuraEnabled
    public String InsuranceNumber { get; set; }
    @AuraEnabled
    public String AgreementNumber { get; set; }

    public IssueWrapper(Issue__c issue) {
      this.Id = issue.Id;
      this.IssueNumber = issue.Name;
      this.IssueCategory = issue.Issue_Category__c;
      this.IssueType = issue.Issue_Type__c;
      this.IssueStatus = issue.Issue_Status__c;
      this.DateResolved = issue.Date_Resolved__c;
      this.ResolvedBy = issue.Resolved_by__c;
      this.CorrectiveActions = issue.Corrective_Actions__c;
      this.Comments = issue.Comments__c;
      this.Subject = issue.Subject__c;
      this.InsuranceNumber = issue.Insurance__r.Name;
      this.AgreementNumber = issue.Agreement__r.ContractNumber;
    }
  }

  // Base Assessment Wrapper with common fields
  public abstract class BaseAssessmentWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String RecordTypeId { get; set; }
    @AuraEnabled
    public String RecordTypeName { get; set; }
    @AuraEnabled
    public Date DateOfInvestigation { get; set; }
    @AuraEnabled
    public Date AssessmentDate { get; set; }
    @AuraEnabled
    public String InvestigatorName { get; set; }
    @AuraEnabled
    public Date DateVerified { get; set; }
  }

  // Risk Assessment Wrapper
  public class RiskAssessmentWrapper extends BaseAssessmentWrapper {
    @AuraEnabled
    public String VendorEnterJobSites { get; set; }
    @AuraEnabled
    public String VendorProvideProfessionalService { get; set; }
    @AuraEnabled
    public String DeliverProductsOrGoods { get; set; }
    @AuraEnabled
    public String VendorHaveVehiclesUsedForWork { get; set; }
    @AuraEnabled
    public String WorkWithHazardousMaterial { get; set; }
    @AuraEnabled
    public String OwnRentBorrowOrLeaseEquipment { get; set; }
    @AuraEnabled
    public String ProvideSoftwareOrAccessSystemsData { get; set; }
    @AuraEnabled
    public String RemoveAsbestos { get; set; }
    @AuraEnabled
    public String ConflictOfInterest { get; set; }
    @AuraEnabled
    public String DrillingDownholeUndergroundWork { get; set; }
    @AuraEnabled
    public String VendorTransportHazardousMaterial { get; set; }
    @AuraEnabled
    public String UtilizeContractEmployeesTempAgencies { get; set; }
    @AuraEnabled
    public String VendorUseAnyAircraftForWork { get; set; }
    @AuraEnabled
    public String VendorUseUnmannedAerialVehicles { get; set; }
    @AuraEnabled
    public String AdditionalInsuredStatus { get; set; }
    @AuraEnabled
    public String WaiverOfSubrogation { get; set; }
    @AuraEnabled
    public String IfYesPleaseDescribeYourAffiliation { get; set; }

    public RiskAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'Risk';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
      
      this.VendorEnterJobSites = assessment.Vendor_enter_job_sites__c;
      this.VendorProvideProfessionalService = assessment.Vendor_provide_professional_service__c;
      this.DeliverProductsOrGoods = assessment.Deliver_Products_or_Goods__c;
      this.VendorHaveVehiclesUsedForWork = assessment.Vendor_have_vehicles_used_for_work__c;
      this.WorkWithHazardousMaterial = assessment.Work_With_Hazardous_Material__c;
      this.OwnRentBorrowOrLeaseEquipment = assessment.Own_Rent_Borrow_or_Lease_Equipment__c;
      this.ProvideSoftwareOrAccessSystemsData = assessment.Provide_Software_or_Access_Systems_Data__c;
      this.RemoveAsbestos = assessment.Remove_Asbestos__c;
      this.ConflictOfInterest = assessment.Conflict_of_Interest__c;
      this.DrillingDownholeUndergroundWork = assessment.Drilling_Downhole_Underground_Work__c;
      this.VendorTransportHazardousMaterial = assessment.Vendor_transport_hazardous_material__c;
      this.UtilizeContractEmployeesTempAgencies = assessment.Utilize_Contract_Employees_Temp_Agencie__c;
      this.VendorUseAnyAircraftForWork = assessment.Vendor_use_any_aircraft_for_work__c;
      this.VendorUseUnmannedAerialVehicles = assessment.Vendor_use_unmanned_aerial_vehicles__c;
      this.AdditionalInsuredStatus = assessment.Additional_Insured_Status__c;
      this.WaiverOfSubrogation = assessment.Waiver_of_Subrogation__c;
      this.IfYesPleaseDescribeYourAffiliation = assessment.If_yes_please_describe_your_affiliation__c;
    }
  }

  // Health & Safety Assessment Wrapper
  public class HealthSafetyAssessmentWrapper extends BaseAssessmentWrapper {
    @AuraEnabled
    public String AssessmentId { get; set; }
    @AuraEnabled
    public Date AssessmentCompletionDate { get; set; }
    @AuraEnabled
    public String Fatalities { get; set; }
    @AuraEnabled
    public String DocumentedAndSignedHSEPolicy { get; set; }
    @AuraEnabled
    public String PerformReviewsToMakeImprovements { get; set; }
    @AuraEnabled
    public String ReportingMonthlySafetyStatistics { get; set; }
    @AuraEnabled
    public String YearYouStartedRecordingStatistics { get; set; }
    @AuraEnabled
    public Boolean OSHA300Logs { get; set; }
    @AuraEnabled
    public String OSHACitationsPresent { get; set; }
    @AuraEnabled
    public String GeneratesAnIssueAndAssignsVendorCo { get; set; }
    @AuraEnabled
    public String TRIRScore { get; set; }
    @AuraEnabled
    public String EMRRate { get; set; }
    @AuraEnabled
    public String CompanyBeenProsecuted { get; set; }
    @AuraEnabled
    public String RiskManagementProcedureAndRegister { get; set; }
    @AuraEnabled
    public String DocumentedImplementedManagementSystem { get; set; }
    @AuraEnabled
    public Boolean OSHA300AFormsForPast3Years { get; set; }
    @AuraEnabled
    public Boolean NCCIWorkersCompLetter { get; set; }
    @AuraEnabled
    public String Comments { get; set; }

    public HealthSafetyAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'Health & Safety';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
      
      this.AssessmentId = assessment.Name;
      this.AssessmentCompletionDate = assessment.Assessment_Completion_Date__c;
      this.Fatalities = assessment.Fatalities__c;
      this.DocumentedAndSignedHSEPolicy = assessment.Documented_and_Signed_HSE_Policy__c;
      this.PerformReviewsToMakeImprovements = assessment.Perform_Reviews_to_Make_Improvements__c;
      this.ReportingMonthlySafetyStatistics = assessment.Reporting_Monthly_Safety_Statistics__c;
      this.YearYouStartedRecordingStatistics = assessment.Year_you_Started_Recording_Statistics__c;
      this.OSHA300Logs = assessment.OSHA_300_Logs__c;
      this.OSHACitationsPresent = assessment.OSHA_Citations_Present__c;
      this.GeneratesAnIssueAndAssignsVendorCo = assessment.Generates_an_issue_and_assigns_vendor_co__c;
      this.TRIRScore = assessment.TRIR_Score__c;
      this.EMRRate = assessment.EMR_Rate__c;
      this.CompanyBeenProsecuted = assessment.Company_been_Prosecuted__c;
      this.RiskManagementProcedureAndRegister = assessment.Risk_Management_Procedure_and_Register__c;
      this.DocumentedImplementedManagementSystem = assessment.Documented_Implemented_Management_System__c;
      this.OSHA300AFormsForPast3Years = assessment.OSHA_300A_Forms_for_Past_3_Years__c;
      this.NCCIWorkersCompLetter = assessment.NCCI_Workers_Comp_Letter__c;
      this.Comments = assessment.Comments__c;
    }
  }

  // ACH Authorization Assessment Wrapper
  public class ACHAuthorizationAssessmentWrapper extends BaseAssessmentWrapper {
    @AuraEnabled
    public String Phone { get; set; }
    @AuraEnabled
    public String SourceOfPhone { get; set; }

    public ACHAuthorizationAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'ACH Authorization';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
      
      this.Phone = assessment.Phone__c;
      this.SourceOfPhone = assessment.Source_of_Phone__c;
    }
  }

  // TIN Verification Assessment Wrapper
  public class TINVerificationAssessmentWrapper extends BaseAssessmentWrapper {

    public TINVerificationAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'TIN Verification';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
    }
  }

  // Due Diligence Assessment Wrapper
  public class DueDiligenceAssessmentWrapper extends BaseAssessmentWrapper {
    @AuraEnabled
    public String Title { get; set; }
    // @AuraEnabled
    // public String SummaryOfInvestigation { get; set; }
    @AuraEnabled
    public Boolean BusinessRegistrationEntityVerification { get; set; }
    @AuraEnabled
    public Boolean ProfessionalLiscences { get; set; }
    @AuraEnabled
    public Boolean OwnershipAndManagementStructure { get; set; }
    @AuraEnabled
    public Boolean OpenSourceInquiries { get; set; }
    @AuraEnabled
    public Boolean FinancialStatementReview { get; set; }
    @AuraEnabled
    public Boolean DueVendorCorrectiveAction { get; set; }
    @AuraEnabled
    public Date InvestigationOpened { get; set; }
    @AuraEnabled
    public Date InvestigationClosed { get; set; }
    @AuraEnabled
    public Boolean PermittingAndRegulatory { get; set; }
    @AuraEnabled
    public String Transportation { get; set; }
    @AuraEnabled
    public Boolean SanctionAndWatchlistScreening { get; set; }
    @AuraEnabled
    public Boolean CreditWorthiness { get; set; }
    @AuraEnabled
    public Boolean UnCategorized { get; set; }
    @AuraEnabled
    public Boolean DataProtectionAccessControl { get; set; }

    public DueDiligenceAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'Due Diligence';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
      
      this.Title = assessment.Title__c;
      // this.SummaryOfInvestigation = assessment.Summary_of_Investigation__c;
      this.BusinessRegistrationEntityVerification = assessment.Business_Registration_Entity_Verificatio__c;
      this.ProfessionalLiscences = assessment.Professional_Liscences__c;
      this.OwnershipAndManagementStructure = assessment.Ownership_and_Management_Structure__c;
      this.OpenSourceInquiries = assessment.Open_Source_Inquiries__c;
      this.FinancialStatementReview = assessment.Financial_Statement_Review__c;
      this.DueVendorCorrectiveAction = assessment.Due_Vendor_Corrective_Action__c;
      this.InvestigationOpened = assessment.Investigation_Opened__c;
      this.InvestigationClosed = assessment.Investigation_Closed__c;
      this.PermittingAndRegulatory = assessment.Permitting_and_Regulatory__c;
      this.Transportation = assessment.Transportation__c;
      this.SanctionAndWatchlistScreening = assessment.Sanction_and_Watchlist_Screening__c;
      this.CreditWorthiness = assessment.Credit_Worthiness__c;
      this.UnCategorized = assessment.UnCategorized__c;
      this.DataProtectionAccessControl = assessment.Data_Protection_Access_Control__c;
    }
  }

  // Cyber Security Assessment Wrapper
  public class CyberSecurityAssessmentWrapper extends BaseAssessmentWrapper {
    @AuraEnabled
    public String VendorCorrectiveAction { get; set; }
    @AuraEnabled
    public String DoesYourCompanyComplyWithTheFollow { get; set; }
    @AuraEnabled
    public String WhatTypesOfDataDoesYourServiceHa { get; set; }
    @AuraEnabled
    public String DoYouEncryptDataAtRestAndInTrans { get; set; }
    @AuraEnabled
    public String DoYouEnforceMultiFactorAuthentication { get; set; }
    @AuraEnabled
    public String WhatAccessControlFrameworkDoYouFo { get; set; }
    @AuraEnabled
    public String HowSoonDoYouNotifyClientsOfADat { get; set; }
    @AuraEnabled
    public String DoYouHaveCyberInsuranceCoverage { get; set; }
    @AuraEnabled
    public String DoYouShareClientDataWithThirdPart { get; set; }
    @AuraEnabled
    public String WhereIsYourDataStored { get; set; }
    @AuraEnabled
    public String HowDoYouMitigateDDoSAttacksAndUna { get; set; }
    @AuraEnabled
    public String Notes { get; set; }
    @AuraEnabled
    public String HasYourCompanyUndergoneAnyThirdPar { get; set; }
    @AuraEnabled
    public String DescribeEncryptionStandardsUsed { get; set; }
    @AuraEnabled
    public String DoYouSupportSingleSignOnSSO { get; set; }
    @AuraEnabled
    public String HowIsAccessToSensitiveDataMonitore { get; set; }
    @AuraEnabled
    public String DoesYourCompanyHaveAnIncidentRes { get; set; }
    @AuraEnabled
    public String CanYouProvideYourLastPenetrationT { get; set; }
    @AuraEnabled
    public String WhatIsYourDataRetentionPolicy { get; set; }
    @AuraEnabled
    public String AllThirdPartiesVettedForSecurity { get; set; }
    @AuraEnabled
    public String DoYouHaveDataProcessingAgreements { get; set; }
    @AuraEnabled
    public String DoYouImplementRegularSecurityPatche { get; set; }

    public CyberSecurityAssessmentWrapper(Assessments__c assessment) {
      this.Id = assessment.Id;
      this.RecordTypeId = assessment.RecordTypeId;
      this.RecordTypeName = 'Cyber Security';
      this.DateOfInvestigation = assessment.Date_of_Investigation__c;
      this.AssessmentDate = assessment.Assessment_Completion_Date__c;
      this.InvestigatorName = assessment.Investigator_Name__c;
      this.DateVerified = assessment.Date_Verified__c;
      
      this.VendorCorrectiveAction = assessment.Vendor_Corrective_Action__c;
      this.DoesYourCompanyComplyWithTheFollow = assessment.Does_your_company_comply_with_the_follow__c;
      this.WhatTypesOfDataDoesYourServiceHa = assessment.What_types_of_data_does_your_service_ha__c;
      this.DoYouEncryptDataAtRestAndInTrans = assessment.Do_you_encrypt_data_at_rest_and_in_trans__c;
      this.DoYouEnforceMultiFactorAuthentication = assessment.Do_you_enforce_multi_factor_authenticati__c;
      this.WhatAccessControlFrameworkDoYouFo = assessment.What_access_control_framework_do_you_fo__c;
      this.HowSoonDoYouNotifyClientsOfADat = assessment.How_soon_do_you_notify_clients_of_a_dat__c;
      this.DoYouHaveCyberInsuranceCoverage = assessment.Do_you_have_cyber_insurance_coverage__c;
      this.DoYouShareClientDataWithThirdPart = assessment.Do_you_share_client_data_with_third_part__c;
      this.WhereIsYourDataStored = assessment.Where_is_your_data_stored__c;
      this.HowDoYouMitigateDDoSAttacksAndUna = assessment.How_do_you_mitigate_DDoS_attacks_and_una__c;
      this.Notes = assessment.Notes__c;
      this.HasYourCompanyUndergoneAnyThirdPar = assessment.Has_your_company_undergone_any_third_par__c;
      this.DescribeEncryptionStandardsUsed = assessment.Describe_encryption_standards_used__c;
      this.DoYouSupportSingleSignOnSSO = assessment.Do_you_support_Single_Sign_On_SSO__c;
      this.HowIsAccessToSensitiveDataMonitore = assessment.How_is_access_to_sensitive_data_monitore__c;
      this.DoesYourCompanyHaveAnIncidentRes = assessment.Does_your_company_have_an_incident_res__c;
      this.CanYouProvideYourLastPenetrationT = assessment.Can_you_provide_your_last_penetration_t__c;
      this.WhatIsYourDataRetentionPolicy = assessment.What_is_your_data_retention_policy__c;
      this.AllThirdPartiesVettedForSecurity = assessment.All_third_parties_vetted_for_security__c;
      this.DoYouHaveDataProcessingAgreements = assessment.Do_you_have_Data_Processing_Agreements__c;
      this.DoYouImplementRegularSecurityPatche = assessment.Do_you_implement_regular_security_patche__c;
    }
  }

  public class ContactWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String AccountId { get; set; }
    @AuraEnabled
    public String ContactId { get; set; }
    @AuraEnabled
    public String Name { get; set; }
    @AuraEnabled
    public String Email { get; set; }
    @AuraEnabled
    public String Phone { get; set; }
    @AuraEnabled
    public Boolean IsActive { get; set; }
    @AuraEnabled
    public String ContactType { get; set; }
    @AuraEnabled
    public String Title { get; set; }

    public ContactWrapper(AccountContactRelation acr) {
      this.Id = acr.Id;
      this.Name = acr.Contact.Name;
      this.Email = acr.Contact.Email;
      this.Phone = acr.Contact.Phone;
      this.IsActive = acr.IsActive;
      this.ContactType = acr.Contact_Type__c;
      this.Title = acr.Contact.Title;
      this.AccountId = acr.AccountId;
      this.ContactId = acr.ContactId;
    }
  }

  public class VendorProductWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String Name { get; set; }
    @AuraEnabled
    public String Category { get; set; }
    @AuraEnabled
    public String Service { get; set; }

    public VendorProductWrapper(Vendor_Product__c vendorProduct) {
      this.Id = vendorProduct.Id;
      this.Name = vendorProduct.Name;
      this.Category = vendorProduct.Product_Category__c;
      this.Service = vendorProduct.Product__r?.Name;
    }
  }

  public class VendorLocationWrapper {
    @AuraEnabled
    public String Location { get; set; }

    public VendorLocationWrapper(Vendor_Location__c vendorLocation) {
      this.Location = vendorLocation.Location__r?.Name;
    }
  }

  public class VendorDetailsWrapper {
    @AuraEnabled
    public List<VendorProductWrapper> Services { get; set; }
    @AuraEnabled
    public List<VendorLocationWrapper> ServiceLocations { get; set; }
    @AuraEnabled
    public String AccountStatus { get; set; }
    @AuraEnabled
    public String VenlinkStatus { get; set; }
    @AuraEnabled
    public String LegalEntityName { get; set; }
    @AuraEnabled
    public String ParentAccount { get; set; }
    @AuraEnabled
    public String Phone { get; set; }
    @AuraEnabled
    public String Website { get; set; }
    @AuraEnabled
    public String ClientVendorId { get; set; }
    @AuraEnabled
    public String VendorId { get; set; }
    @AuraEnabled
    public String VendorRiskTier { get; set; }
    @AuraEnabled
    public String VendorType { get; set; }
    @AuraEnabled
    public String Subcontractors { get; set; }
    @AuraEnabled
    public String Subsidiaries { get; set; }
    @AuraEnabled
    public String LastRegisteredById { get; set; }
    @AuraEnabled
    public String LastRegisteredByName { get; set; }
    @AuraEnabled
    public String OnboardingNotes { get; set; }
    @AuraEnabled
    public String PhysicalAddress { get; set; }
    @AuraEnabled
    public String RemitAddress { get; set; }
    @AuraEnabled
    public String PaymentType { get; set; }
    @AuraEnabled
    public String PaymentTerm { get; set; }
    @AuraEnabled
    public String BankName { get; set; }
    @AuraEnabled
    public String AccountType { get; set; }
    @AuraEnabled
    public String BankingAccountNumber { get; set; }
    @AuraEnabled
    public String RoutingNumber { get; set; }
    @AuraEnabled
    public String RemitEmailAddress { get; set; }
    @AuraEnabled
    public String TaxIdType { get; set; }
    @AuraEnabled
    public String TaxIdNumber { get; set; }
    @AuraEnabled
    public Boolean Override1099 { get; set; }
    @AuraEnabled
    public String Override1099Name { get; set; }
    @AuraEnabled
    public String TaxClassification { get; set; }
    @AuraEnabled
    public String LLCClassification { get; set; }
    @AuraEnabled
    public String OtherTaxClassification { get; set; }

    public VendorDetailsWrapper(Account account) {
      this.Services = new List<VendorProductWrapper>();
      for (Vendor_Product__c vendorProduct : account.Vendor_Products__r) {
        this.Services.add(new VendorProductWrapper(vendorProduct));
      }
      
      this.ServiceLocations = new List<VendorLocationWrapper>();
      for (Vendor_Location__c vendorLocation : account.Vendor_Locations__r) {
        this.ServiceLocations.add(new VendorLocationWrapper(vendorLocation));
      }
      
      this.AccountStatus = account.Account_Status__c;
      this.VenlinkStatus = account.Status__c;
      // this.LegalEntityName = account.Legal_Entity_Name__c;
      this.ParentAccount = account.Parent?.Name;
      this.Phone = account.Phone;
      this.Website = account.Website;
      this.ClientVendorId = account.Client_Vendor_Code_Number__c;
      // this.VendorId = account.Vendor_ID__c;
      this.VendorRiskTier = account.Vendor_Risk_Tier__c;
      this.VendorType = account.Vendor_Type__r.name;
      this.Subcontractors = account.Subcontractors__c;
      this.Subsidiaries = account.Subsidiaries__c;
      // this.LastRegisteredById = account.Last_Registered_By__c;
      // this.LastRegisteredByName = account.Last_Registered_By__r?.Name;
      this.OnboardingNotes = account.Onboarding_Notes__c;
      this.PhysicalAddress = formatAddress(account.ShippingAddress);
      this.RemitAddress = formatAddress(account.BillingAddress);
      this.PaymentType = account.Payment_Type__c;
      // this.PaymentTerm = account.Payment_Term__c;
      this.BankName = account.Bank_Name__c;
      // this.AccountType = account.Account_Type__c;
      this.BankingAccountNumber = account.Account_Number__c;
      // this.RoutingNumber = account.Routing_Number__c;
      this.RemitEmailAddress = account.Remit_Email_Address__c;
      // this.TaxIdType = account.Tax_ID_Type__c;
      // this.TaxIdNumber = account.Tax_ID_Number__c;
      this.Override1099 = account.X1099_Override_Checkbox__c;
      this.Override1099Name = account.X1099_Override__c;
      // this.TaxClassification = account.Tax_Classification__c;
      // this.LLCClassification = account.LLC_Classification__c;
      // this.OtherTaxClassification = account.Other_Tax_Classification__c;
    }
  }
}