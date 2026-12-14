/**
 * @description       : Wrapper class for Insurance_Requirement__c object
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/

public class InsuranceRequirementWrapper {
  @AuraEnabled
  public Boolean additionalInsuredCheckbox { get; set; }
  @AuraEnabled
  public String additionalInsuredCheckboxLabel { get; set; }
  @AuraEnabled
  public String amRating { get; set; }
  @AuraEnabled
  public Boolean amcs90 { get; set; }
  @AuraEnabled
  public String amcs90Label { get; set; }
  @AuraEnabled
  public Boolean anyAuto { get; set; }
  @AuraEnabled
  public String anyAutoLabel { get; set; }
  @AuraEnabled
  public Date effectiveDate { get; set; }
  @AuraEnabled
  public String financialSizeCategoryAlpha { get; set; }
  @AuraEnabled
  public Boolean hiredAutosOnly { get; set; }
  @AuraEnabled
  public String hiredAutosOnlyLabel { get; set; }
  @AuraEnabled
  public Id id { get; set; }
  @AuraEnabled
  public String insurerName { get; set; }
  @AuraEnabled
  public String insurerNaic { get; set; }
  @AuraEnabled
  public Datetime lastVerificationDate { get; set; }
  @AuraEnabled
  public Boolean mcs90 { get; set; }
  @AuraEnabled
  public Boolean Location { get; set; }
  @AuraEnabled
  public String locationLabel { get; set; }
  @AuraEnabled
  public Boolean Policy { get; set; }
  @AuraEnabled
  public String policyLabel { get; set; }
  @AuraEnabled
  public Boolean Project { get; set; }
  @AuraEnabled
  public String projectLabel { get; set; }
  @AuraEnabled
  public Boolean nonContributoryCheckbox { get; set; }
  @AuraEnabled
  public String nonContributoryCheckboxLabel { get; set; }
  @AuraEnabled
  public Boolean nonOwnedAutosOnly { get; set; }
  @AuraEnabled
  public String nonOwnedAutosOnlyLabel { get; set; }
  @AuraEnabled
  public Boolean ownedAutosOnly { get; set; }
  @AuraEnabled
  public String ownedAutosOnlyLabel { get; set; }
  @AuraEnabled
  public String policyNumber { get; set; }
  @AuraEnabled
  public String policyType { get; set; }
  @AuraEnabled
  public String policyVerificationStatus { get; set; }
  @AuraEnabled
  public String StatusToDisplay { get; set; }
  @AuraEnabled
  public Boolean scheduledAutos { get; set; }
  @AuraEnabled
  public String scheduledAutosLabel { get; set; }
  @AuraEnabled
  public Boolean waiverOfSubrogationCheckbox { get; set; }
  @AuraEnabled
  public String waiverOfSubrogationCheckboxLabel { get; set; }
  @AuraEnabled
  public Boolean isComponentVisible { get; set; }
  @AuraEnabled
  public String recordType { get; set; }
  @AuraEnabled
  public String agentEmail { get; set; }
  @AuraEnabled
  public String agentName { get; set; }
  @AuraEnabled
  public Decimal agentId { get; set; }
  @AuraEnabled
  public date effectiveTo { get; set; }
  @AuraEnabled
  public date effectiveFrom { get; set; }
  @AuraEnabled
  public Boolean ClaimsMadec  { get; set; }
  @AuraEnabled
  public String ClaimsMadecLabel { get; set; }
  @AuraEnabled
  public Boolean Occurrence { get; set; }
  @AuraEnabled
  public String OccurrenceLabel { get; set; }
  @AuraEnabled
  public Boolean PerStatute { get; set; }
  @AuraEnabled
  public String PerStatuteLabel { get; set; }
  @AuraEnabled
  public Boolean StopGap { get; set; }
  @AuraEnabled
  public String StopGapLabel { get; set; }
  @AuraEnabled
  public Boolean Deductible { get; set; }
  @AuraEnabled
  public String DeductibleLabel { get; set; }
  @AuraEnabled
  public string companyRating { get; set; }
  @AuraEnabled
  public string WaiverOfSubrogation { get; set; }
  @AuraEnabled
  public string NonContributory { get; set; }
  @AuraEnabled
  public string  AdditionalInsured{ get; set; }
  @AuraEnabled
  public string  AgencyName { get; set; }
  @AuraEnabled
  public string  AgentPhone { get; set; }
  @AuraEnabled
  public string  AgencyLogo { get; set; }
  @AuraEnabled
  public boolean LossPayeeCheckbox { get; set; }
  @AuraEnabled
  public string LossPayee { get; set; }
  @AuraEnabled
  public boolean AdditionalInsuredCompliant { get; set; }
  @AuraEnabled
  public boolean NonContributoryCompliant { get; set; }
  @AuraEnabled
  public boolean WaiverOfSubrogationCompliant { get; set; }
  @AuraEnabled
  public boolean LossPayeeCompliant { get; set; }
  @AuraEnabled
  public boolean AdditionalInsuredNonCompliant { get; set; }
  @AuraEnabled
  public boolean NonContributoryNonCompliant { get; set; }
  @AuraEnabled
  public boolean WaiverOfSubrogationNonCompliant { get; set; }
  @AuraEnabled
  public boolean LossPayeeNonCompliant { get; set; }
  @AuraEnabled
  public boolean AdditionalInsuredApplied { get; set; }
  @AuraEnabled
  public boolean NonContributoryApplied { get; set; }
  @AuraEnabled
  public boolean WaiverOfSubrogationApplied { get; set; }
  @AuraEnabled
  public boolean LossPayeeApplied { get; set; }
  @AuraEnabled
  public date expirationDate { get; set; }
  
  // @AuraEnabled
  // public String WaiverofSubrogration { get; set; }
  // @AuraEnabled
  // public Boolean ReeferBreakdown { get; set; }
  // @AuraEnabled
  // public Boolean Basic { get; set; }
  // @AuraEnabled
  // public Boolean Broad { get; set; }
  // @AuraEnabled
  // public Boolean NamedSpecifiedPerils { get; set; }
  // @AuraEnabled
  // public Boolean Other { get; set; }
  // @AuraEnabled
  // public String AdditionalPolicyCoverageSymbols { get; set; }

  // Constructor to initialize fields
  public InsuranceRequirementWrapper(Insurance_Requirement__c requirement) {
    this.additionalInsuredCheckbox = requirement.Additional_Insured_Checkbox__c;
    this.additionalInsuredCheckboxLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Additional_Insured_Checkbox__c.getLabel();
    this.amRating = requirement.AM_Best_Rating__c;
    this.amcs90 = requirement.MCS_90__c;
    this.amcs90Label = Schema.SObjectType.Insurance_Requirement__c.fields.MCS_90__c.getLabel();
    this.anyAuto = requirement.Any_Auto__c;
    this.ClaimsMadec = requirement.Claims_Made__c;
    this.ClaimsMadecLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Claims_Made__c.getLabel();
    this.Occurrence = requirement.Occurrence__c;
    this.OccurrenceLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Occurrence__c.getLabel();
    this.PerStatute = requirement.Per_Statute__c;
    this.PerStatuteLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Per_Statute__c.getLabel();
    this.StopGap = requirement.Stop_Gap__c;
    this.StopGapLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Stop_Gap__c.getLabel();
    this.Deductible = requirement.Deductible__c;
    this.DeductibleLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Deductible__c.getLabel();
    // this.WaiverofSubrogration = requirement.Waiver_of_Subrogation__c;
    // this.ReeferBreakdown = requirement.Reefer_Breakdown__c;
    // this.Basic = requirement.Basic__c;
    // this.Broad = requirement.Broad__c;
    // this.NamedSpecifiedPerils = requirement.Named_Specified_Perils__c;
    // this.Other = requirement.Other__c;
    // this.AdditionalPolicyCoverageSymbols = requirement.Additional_Policy_Coverage_Symbols__c;
    this.anyAutoLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Any_Auto__c.getLabel();
    this.effectiveDate = requirement.Effective_Date__c;
    this.financialSizeCategoryAlpha = requirement.financialSizeCategoryAlpha__c;
    this.hiredAutosOnly = requirement.Hired_Autos_Only__c;
    this.hiredAutosOnlyLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Hired_Autos_Only__c.getLabel();
    this.id = requirement.Id;
    this.insurerName = requirement.insurerName__c;
    this.insurerNaic = requirement.insurerNaic__c;
    this.lastVerificationDate = requirement.lastVerificationDate__c;
    this.mcs90 = requirement.MCS_90__c;
    this.Location = requirement.Location__c;
    this.locationLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Location__c.getLabel();
    this.Policy = requirement.Policy__c;
    this.policyLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Policy__c.getLabel();
    this.Project = requirement.Project__c;
    this.projectLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Project__c.getLabel();
    this.nonContributoryCheckbox = requirement.Non_Contributory_Checkbox__c;
    this.nonContributoryCheckboxLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Non_Contributory_Checkbox__c.getLabel();
    this.nonOwnedAutosOnly = requirement.Non_Owned_Autos_Only__c;
    this.nonOwnedAutosOnlyLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Non_Owned_Autos_Only__c.getLabel();
    this.ownedAutosOnly = requirement.Owned_Autos_Only__c;
    this.ownedAutosOnlyLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Owned_Autos_Only__c.getLabel();
    this.policyNumber = requirement.policyNumber__c;
    this.policyType = requirement.policyType__c;
    this.policyVerificationStatus = requirement.Policy_Verification_Status__c;
    this.StatusToDisplay = requirement.Status_To_Display__c;
    this.scheduledAutos = requirement.Scheduled_Autos__c;
    this.scheduledAutosLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Scheduled_Autos__c.getLabel();
    this.waiverOfSubrogationCheckbox = requirement.Waiver_of_Subrogation_Checkbox__c;
    this.waiverOfSubrogationCheckboxLabel = Schema.SObjectType.Insurance_Requirement__c.fields.Waiver_of_Subrogation_Checkbox__c.getLabel();
    this.isComponentVisible = false;
    this.recordType = requirement.RecordType.Name;
    this.effectiveTo = requirement.effectiveTo__c;
    this.effectiveFrom = requirement.effectiveFrom__c;
    this.agentId = requirement.Agent_Id__c;
    this.agentName = requirement.Agent_Name__c;
    this.agentEmail = requirement.Agent_Email__c;
    this.companyRating = requirement.companyRating__c;
    this.WaiverOfSubrogation = requirement.Waiver_of_Subrogation__c;
    this.AdditionalInsured = requirement.Additional_Insured__c;
    this.NonContributory = requirement.Non_Contributory__c;
    this.AgencyName = requirement.Agency_Name__c;
    this.AgentPhone = requirement.Agent_Phone__c;
    this.AgencyLogo = requirement.Agency_Logo__c;
    this.LossPayeeCheckbox = requirement.Loss_Payee_Checkbox__c;
    this.LossPayee = requirement.Loss_Payee__c;
    this.AdditionalInsuredCompliant = requirement.Additional_Insured_Compliant__c;
    this.NonContributoryCompliant = requirement.Non_Contributory_Compliant__c;
    this.WaiverOfSubrogationCompliant = requirement.Waiver_of_Subrogation_Compliant__c;
    this.LossPayeeCompliant = requirement.Loss_Payee_Compliant__c;
    this.AdditionalInsuredNonCompliant = requirement.Additional_Insured_Non_Compliant__c;
    this.NonContributoryNonCompliant = requirement.Non_Contributory_Non_Compliant__c;
    this.WaiverOfSubrogationNonCompliant = requirement.Waiver_of_Subrogation_Non_Compliant__c;
    this.LossPayeeNonCompliant = requirement.Loss_Payee_Non_Compliant__c;
    this.AdditionalInsuredApplied = requirement.Additional_Insured_Applied__c;
    this.NonContributoryApplied = requirement.Non_Contributory_Applied__c;
    this.WaiverOfSubrogationApplied = requirement.Waiver_of_Subrogation_Applied__c;
    this.LossPayeeApplied = requirement.Loss_Payee_Applied__c;
    this.expirationDate = requirement.Expiration_Date__c;
  }
}
