/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/
public with sharing class PrimaryAssessmentWrapper {
  @AuraEnabled
  public String Id { get; set; }
  @AuraEnabled
  public String Name { get; set; }
  @AuraEnabled
  public String assessmentsType { get; set; }
  @AuraEnabled
  public Date completionDate { get; set; }

  public PrimaryAssessmentWrapper(Assessments__c assessments) {
    this.Id = assessments.Id;
    this.Name = assessments.Name;
    this.assessmentsType = assessments.recordType.Name;
    this.completionDate = assessments.Assessment_Completion_Date__c;
  }
}
