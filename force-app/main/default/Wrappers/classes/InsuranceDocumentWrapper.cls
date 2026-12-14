public with sharing class InsuranceDocumentWrapper {
  @AuraEnabled
  public Id accountId { get; set; }
  @AuraEnabled
  public String documentType { get; set; }
  @AuraEnabled
  public String documentName { get; set; }
  @AuraEnabled
  public String docUrl { get; set; }
  @AuraEnabled
  public String updatedDocumentType { get; set; }
  @AuraEnabled
  public Boolean isCompliance {get;set;}
  @AuraEnabled
  public String documentId {get;set;}
  @AuraEnabled
  public String policyRequestId {get;set;}

    public InsuranceDocumentWrapper(Certificate_of_Insurance_Documents__c document) {
      // this.accountId = document.Insurance__r.Account__c;
      // this.documentType = document.Document_Type__c;
      // this.documentName = document.Document_Name__c;
      // this.docUrl = document.File_URL__c;
      // this.isCompliance = document.Is_Compliance__c;
      this.documentId = document.Document_Id__c;
      // this.policyRequestId= document.Insurance__r.Account__r.PolicyRequestId__c;

      if (this.documentType == 'S') {
        this.updatedDocumentType = 'COI';
      }else if(this.documentType == 'M'){
        this.updatedDocumentType = 'History';
      }else if(this.documentType == 'A'){
        this.updatedDocumentType = 'Additional';
      }else if(this.documentType == 'Other'){
        this.updatedDocumentType = 'Other';
      }
      
    }

}