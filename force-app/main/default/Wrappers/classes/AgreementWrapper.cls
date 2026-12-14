/**
 * @description       : Wrapper class to hold contract details
 **/
public with sharing class AgreementWrapper {
  // Fields to store contract details
  @AuraEnabled
  public String id { get; set; }
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String accountName { get; set; }
  @AuraEnabled
  public String accountStatus { get; set; }
  @AuraEnabled
  public String agreementType { get; set; }
  @AuraEnabled
  public String customerSignedName { get; set; }
  @AuraEnabled
  public String customerSignedTitle { get; set; }
  @AuraEnabled
  public Date customerSignedDate { get; set; }
  @AuraEnabled
  public String contractNumber { get; set; }
  @AuraEnabled
  public String vendorSignedName { get; set; }
  @AuraEnabled
  public Date vendorSignedDate { get; set; }
  @AuraEnabled
  public String vendorSignedTitle { get; set; }
  @AuraEnabled
  public String description { get; set; }
  @AuraEnabled
  public Date endDate { get; set; }
  @AuraEnabled
  public DateTime createdDate { get; set; }
  @AuraEnabled
  public String ownerName { get; set; }
  @AuraEnabled
  public String ownerExpirationNotice { get; set; }
  @AuraEnabled
  public String specialTerms { get; set; }
  @AuraEnabled
  public Date startDate { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String agreementStatus { get; set; }
  @AuraEnabled
  public String clientSignedBy { get; set; }
  @AuraEnabled
  public String vendorSignedBy { get; set; }
  @AuraEnabled
  public String agreementId { get; set; }
  @AuraEnabled
  public Integer contractTerm { get; set; }
  @AuraEnabled
  public Integer issueCount { get; set; }
  @AuraEnabled
  public String documentUrl { get; set; }

  public AgreementWrapper() {
  }

  // Constructor to initialize the wrapper with contract details
  public AgreementWrapper(
    Contract contractRecord,
    Map<String, String> statusLabelMap,
    Integer issueCount
  ) {
    this.agreementId = contractRecord.Id;
    this.id = contractRecord.AccountId;
    this.accountId = contractRecord.AccountId;
    this.accountName = contractRecord.Account.Name;
    this.accountStatus = contractRecord.Account.Account_Status__c;
    this.agreementType = contractRecord.Vendor_Agreement_Type__c;
    // this.customerSignedName = contractRecord.Client_Signed_By__r.Name;
    // this.customerSignedTitle = contractRecord.Client_Signed_By__r.Title;
    // this.customerSignedDate = contractRecord.Client_Signed_Date__c;
    this.contractNumber = contractRecord.ContractNumber;
    this.vendorSignedName = contractRecord.CustomerSigned.Name;
    this.vendorSignedDate = contractRecord.CustomerSignedDate;
    this.vendorSignedTitle = contractRecord.CustomerSignedTitle;
    // this.clientSignedBy = contractRecord.Client_Signed_By__c;
    this.vendorSignedBy = contractRecord.CustomerSignedId;
    this.description = contractRecord.Description;
    this.endDate = contractRecord.EndDate;
    this.issueCount = issueCount;
    this.ownerName =
      contractRecord.Owner.FirstName +
      ' ' +
      contractRecord.Owner.LastName;
    this.ownerExpirationNotice = contractRecord.OwnerExpirationNotice;
    this.specialTerms = contractRecord.SpecialTerms;
    this.startDate = contractRecord.StartDate;
    this.agreementStatus = contractRecord.Status;
    this.status = (statusLabelMap != null &&
      statusLabelMap.containsKey(contractRecord.Status))
      ? statusLabelMap.get(contractRecord.Status)
      : contractRecord.Status;
    //this.status = contractRecord.Status;
    this.contractTerm = contractRecord.ContractTerm;
    this.createdDate = contractRecord.Account.CreatedDate;
    this.documentUrl = contractRecord.Document_URL__c;
  }
}
