/**
 * @description       : Wrapper class for Insurance__c object
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-21-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class InsuranceWrapper{
  @AuraEnabled
  public String accountName{ get; set; }

  @AuraEnabled
  public String accountStatus{ get; set; }

  @AuraEnabled
  public String city{ get; set; }

  @AuraEnabled
  public String complianceReview{ get; set; }

  @AuraEnabled
  public String countryCode{ get; set; }

  @AuraEnabled
  public Id id{ get; set; }

  @AuraEnabled
  public String name{ get; set; }

  @AuraEnabled
  public String postalCode{ get; set; }

  @AuraEnabled
  public Address billingStreet{ get; set; }

  @AuraEnabled
  public List<InsuranceRequirementWrapper> requirements{ get; set; }

  @AuraEnabled
  public String state{ get; set; }

  @AuraEnabled
  public DateTime createdDate{ get; set; }

  @AuraEnabled
  public String street{ get; set; }

  @AuraEnabled
  public String templateName{ get; set; }

  @AuraEnabled
  public String answer4{ get; set; }

  @AuraEnabled
  public String veriforceInsuranceStatus{ get; set; }

  // Constructor to initialize the fields
  public InsuranceWrapper(Insurance__c insurance, List<Insurance_Requirement__c> requirements){
    this.accountName = insurance.Account__r != null ? insurance.Account__r.Name : null;
    this.billingStreet = insurance.Account__r != null ? insurance.Account__r.BillingAddress : null;
    this.accountStatus = insurance.Account__r != null ? insurance.Account__r.Account_Status__c : null;
    // this.city = insurance.Producer_Address__City__s;
    this.complianceReview = insurance.ComplianceReview__c;
    // this.countryCode = insurance.Producer_Address__CountryCode__s;
    this.id = insurance.Id;
    this.answer4 = insurance.Account__r.Answer_4__c;
    this.name = insurance.Name;
    this.templateName = insurance.Template_Name__c;
    // this.postalCode = insurance.Producer_Address__PostalCode__s;
    this.requirements = new List<InsuranceRequirementWrapper>();
    // this.state = insurance.Producer_Address__StateCode__s;
    // this.street = insurance.Producer_Address__Street__s;
    this.createdDate = insurance.Account__r.CreatedDate;
    this.veriforceInsuranceStatus = insurance.Veriforce_Insurance_Status__c;


    // Initialize requirements list and add each related record as a wrapper
    if (requirements != null && requirements.isEmpty() == false){
      for (Insurance_Requirement__c req : requirements){
        this.requirements.add(new InsuranceRequirementWrapper(req));
      }
    }
  }

}