public class VendorTypeWrapper { 
  @AuraEnabled public Id vendorTypeId { get; set; }
  @AuraEnabled public String managerApprovalRequiredforAVLc { get; set; }
  @AuraEnabled public String customerProvidesOnboardingDocs { get; set; }
  @AuraEnabled public String comprehensiveDueDiligenceRequired { get; set; }
  @AuraEnabled public String insuranceVerificationRequired { get; set; }
  @AuraEnabled public String vendorDataEntryinAccountingSystem { get; set; }
  @AuraEnabled public String accountingReviewBeforeOnboard { get; set; }
  @AuraEnabled public String cyberSecurityVerificationRequired { get; set; }
  @AuraEnabled public String agreementRequired { get; set; }
  @AuraEnabled public String bankVerificationRequired { get; set; }
  // @AuraEnabled public String contractType { get; set; }
  @AuraEnabled public String healthSafetyVerificationRequired { get; set; }
  @AuraEnabled public String iRSVerificationRequired { get; set; }
  @AuraEnabled public Boolean bankVerification { get; set; }
  @AuraEnabled public Boolean businessRegistration { get; set; }
  @AuraEnabled public Boolean creditWorthiness { get; set; }
  @AuraEnabled public Boolean cyberSecurity { get; set; }
  @AuraEnabled public Boolean environmentalHealthandSafety { get; set; }
  @AuraEnabled public Boolean financialStatementReview { get; set; }
  @AuraEnabled public Boolean irsVerification { get; set; }
  @AuraEnabled public Boolean isActive { get; set; }
  @AuraEnabled public Boolean ownershipAndManagementStructure { get; set; }
  @AuraEnabled public Boolean permittingAndRegulatory { get; set; }
  @AuraEnabled public Boolean professionalLicences { get; set; }
  @AuraEnabled public Boolean regulatory { get; set; }
  @AuraEnabled public Boolean sanctionsWatchlist { get; set; }
  @AuraEnabled public Boolean transportation { get; set; }
  @AuraEnabled public String name { get; set; }
  @AuraEnabled public String agreementType { get; set; }
  @AuraEnabled public Boolean skipVendorRequestApproval { get; set; }
  @AuraEnabled public List<VendorRequestWrapper> vendorRequests { get; set; }
  @AuraEnabled public Boolean isRequested { get; set; }

  // Default constructor
  public VendorTypeWrapper() {}

  // Constructor with only VendorType (without VendorRequests)
  public VendorTypeWrapper(Vendor_Type__c vendorType) {
    this(vendorType, new List<Vendor_Request__c>());
  }

  // Constructor combining VendorType + related VendorRequests
  public VendorTypeWrapper(Vendor_Type__c vendorType, List<Vendor_Request__c> vendorRequests) {
    this.name = vendorType.Name;
    this.vendorTypeId = vendorType.Id;
    this.agreementRequired = vendorType.Does_Vendor_Require_Agreement__c;
    this.managerApprovalRequiredforAVLc = vendorType.Manager_Approval_Required_for_AVL__c;
    this.customerProvidesOnboardingDocs = vendorType.Customer_Provides_Onboarding_Docs__c;
    this.comprehensiveDueDiligenceRequired = vendorType.Comprehensive_Due_Diligence_Required__c;
    this.insuranceVerificationRequired = vendorType.Insurance_Verification_Required__c;
    this.vendorDataEntryinAccountingSystem = vendorType.Vendor_Data_Entry_in_Accounting_System__c;
    this.accountingReviewBeforeOnboard = vendorType.Accounting_Review_Before_Onboard__c;
    this.bankVerification = vendorType.Bank_Verification__c;
    this.businessRegistration = vendorType.Business_Registration__c;
    this.creditWorthiness = vendorType.Credit_Worthiness__c;
    this.cyberSecurity = vendorType.Cyber_Security__c;
    this.environmentalHealthandSafety = vendorType.Environmental_Health_and_Safety__c;
    this.financialStatementReview = vendorType.Financial_Statement_Review__c;
    this.irsVerification = vendorType.IRS_Verification__c;
    this.isActive = vendorType.Is_Active__c;
    this.isRequested = false;
    this.ownershipAndManagementStructure = vendorType.Ownership_and_Management_Structure__c;
    this.permittingAndRegulatory = vendorType.Permitting_Regulatory__c;
    this.professionalLicences = vendorType.Professional_Licenses__c;
    this.regulatory = vendorType.Regulatory__c;
    this.agreementType = vendorType.Contract_to_be_executed_for_vendor_type__c;
    this.sanctionsWatchlist = vendorType.Sanctions_and_Watchlists__c;
    this.skipVendorRequestApproval = vendorType.Skip_Vendor_Request_Approval__c;
    this.transportation = vendorType.Transportation__c;
    this.cyberSecurityVerificationRequired = vendorType.Cyber_Security_Verification_Required__c;
    this.bankVerificationRequired = vendorType.Bank_Verification_Required__c;
    // this.contractType = vendorType.Contract_Type__c;
    this.healthSafetyVerificationRequired = vendorType.Health_Safety_Verification_Required__c;
    this.iRSVerificationRequired = vendorType.IRS_Verification_Required__c;
    // Map Vendor_Request__c → VendorRequestWrapper
    this.vendorRequests = new List<VendorRequestWrapper>();
    if (vendorRequests != null) {
      for (Vendor_Request__c vr : vendorRequests) {
        this.vendorRequests.add(new VendorRequestWrapper(vr));
      }
    }
  }

  // Inner wrapper class for Vendor_Request__c
  public class VendorRequestWrapper {
    @AuraEnabled public Id vendorRequestId { get; set; }
    @AuraEnabled public String vendorRequestName { get; set; } // optional, if you need name too

    public VendorRequestWrapper(Vendor_Request__c vr) {
      this.vendorRequestId = vr.Id;
      this.vendorRequestName = vr.Name; // optional
    }
  }
}
