/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/
public with sharing class SecondaryAssessmentWrapper {
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String companyBeenProsecuted { get; set; }
  @AuraEnabled
  public String documentedAndSignedHsePolicy { get; set; }
  @AuraEnabled
  public String documentedImplementedManagementSystem { get; set; }
  @AuraEnabled
  public String emrRate { get; set; }
  @AuraEnabled
  public String fatalities { get; set; }
  @AuraEnabled
  public String oshaCitationsPresent { get; set; }
  @AuraEnabled
  public Boolean osha300AFormsForPast3Years { get; set; }
  @AuraEnabled
  public Boolean osha300Logs { get; set; }
  @AuraEnabled
  public Boolean ncciWorkersCompLetter { get; set; }
  @AuraEnabled
  public String performReviewsToMakeImprovements { get; set; }
  @AuraEnabled
  public String recordTypeId { get; set; }
  @AuraEnabled
  public String reportingMonthlySafetyStatistics { get; set; }
  @AuraEnabled
  public String riskManagementProcedureAndRegister { get; set; }
  @AuraEnabled
  public String trirScore { get; set; }
  @AuraEnabled
  public String yearStartedRecordingStatistics { get; set; }

  public SecondaryAssessmentWrapper(Assessments__c assessments) {
    this.accountId = assessments.Account__c;
    this.companyBeenProsecuted = assessments.Company_been_Prosecuted__c;
    this.documentedAndSignedHsePolicy = assessments.Documented_and_Signed_HSE_Policy__c;
    this.documentedImplementedManagementSystem = assessments.Documented_Implemented_Management_System__c;
    this.emrRate = assessments.EMR_Rate__c;
    this.fatalities = assessments.Fatalities__c;
    this.oshaCitationsPresent = assessments.OSHA_Citations_Present__c;
    this.osha300AFormsForPast3Years = assessments.OSHA_300A_Forms_for_Past_3_Years__c;
    this.osha300Logs = assessments.OSHA_300_Logs__c;
    this.ncciWorkersCompLetter = assessments.NCCI_Workers_Comp_Letter__c;
    this.performReviewsToMakeImprovements = assessments.Perform_Reviews_to_Make_Improvements__c;
    this.recordTypeId = assessments.recordTypeId;
    this.reportingMonthlySafetyStatistics = assessments.Reporting_Monthly_Safety_Statistics__c;
    this.riskManagementProcedureAndRegister = assessments.Risk_Management_Procedure_and_Register__c;
    this.trirScore = assessments.TRIR_Score__c;
    this.yearStartedRecordingStatistics = assessments.Year_you_Started_Recording_Statistics__c;
  }
}
