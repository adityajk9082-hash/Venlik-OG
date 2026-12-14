/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-11-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/

public class VendorDetailWrapper {
  @AuraEnabled
  public Id accountId { get; set; }
  @AuraEnabled
  public String accountNumber { get; set; }
  @AuraEnabled
  public String overallAccountCompliance { get; set; }
  @AuraEnabled
  public String certificialRequestId { get; set; }
  @AuraEnabled
  public String policyRequestId { get; set; }
  @AuraEnabled
  public String accountStatus { get; set; }
  @AuraEnabled
  public String applicableOnboardingDocumentsList { get; set; }
  @AuraEnabled
  public List<String> customerPaymentTypeList { get; set; }
  @AuraEnabled
  public String annualRevenue { get; set; }
  @AuraEnabled
  public String CertificateStatus { get; set; }
  @AuraEnabled
  public String clientVendorId { get; set; }
  @AuraEnabled
  public String clientVendorName { get; set; }
  @AuraEnabled
  public String lastRegister { get; set; }
  @AuraEnabled
  public String lastRegisterName { get; set; }
  @AuraEnabled
  public String registrationStatus { get; set; }
  @AuraEnabled
  public String accountType { get; set; }
  @AuraEnabled
  public String bankName { get; set; }
  @AuraEnabled
  public String businessUnits { get; set; }
  @AuraEnabled
  public String legalEntityName { get; set; }
  @AuraEnabled
  public String llcClassification { get; set; }
  @AuraEnabled
  public String name { get; set; }
  @AuraEnabled
  public String nonCompliantReason { get; set; }
  @AuraEnabled
  public String otherTaxClassification { get; set; }
  @AuraEnabled
  public String parentId { get; set; }
  @AuraEnabled
  public String paymentTerm { get; set; }
  @AuraEnabled
  public String paymentType { get; set; }
  @AuraEnabled
  public String phone { get; set; }
  @AuraEnabled
  public String vendorTypeCyber { get; set; }
  @AuraEnabled
  public String vendorTypeDue {get; set; }
  @AuraEnabled
  public String vendorTypeHealth {get;set;}
  @AuraEnabled
  public String routingNumber { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String taxClassification { get; set; }
  @AuraEnabled
  public String taxIdNumber { get; set; }
  @AuraEnabled
  public String taxIdType { get; set; }
  @AuraEnabled
  public String vendorId { get; set; }
  @AuraEnabled
  public String vendorTier { get; set; }
  @AuraEnabled
  public String remitStreet { get; set; }
  @AuraEnabled
  public String remitCity { get; set; }
  @AuraEnabled
  public String remitState { get; set; }
  @AuraEnabled
  public String remitPin { get; set; }
  @AuraEnabled
  public String physicalStreet { get; set; }
  @AuraEnabled
  public String physicalCity { get; set; }
  @AuraEnabled
  public String physicalState { get; set; }
  @AuraEnabled
  public String physicalPin { get; set; }
  @AuraEnabled
  public String country { get; set; }
  @AuraEnabled
  public List<String> vendorLocationNames { get; set; }
  @AuraEnabled
  public List<String> vendorLocationNumbers { get; set; }
  @AuraEnabled
  public List<String> vendorProductCategory { get; set; }
  @AuraEnabled
  public List<String> vendorProductName { get; set; }
  @AuraEnabled
  public String website { get; set; }
  @AuraEnabled
  public String x1099OverrideName { get; set; }
  @AuraEnabled
  public Decimal yearoperation { get; set; }
  @AuraEnabled
  public String parentName { get; set; }
  @AuraEnabled
  public List<Location> locations { get; set; }
  @AuraEnabled
  public List<Product> products { get; set; }
  @AuraEnabled
  public String rejectionReason { get; set; }
  @AuraEnabled
  public Boolean onboardingCompleted { get; set; }
  @AuraEnabled
  public String type { get; set; }
  @AuraEnabled
  public String onboardingNotes { get; set; }
  @AuraEnabled
  public String parentAccountId { get; set; }
  @AuraEnabled
  public String physicalCountry { get; set; }
  @AuraEnabled
  public String remitCountry { get; set; }
  @AuraEnabled
  public String vendorRequestId { get; set; }
  @AuraEnabled
  public String Answer2 { get; set; }
  @AuraEnabled
  public String Answer4 { get; set; }
  @AuraEnabled
  public Boolean x1099Override { get; set; }
  @AuraEnabled
  public String veriforceConnectionStatus { get; set; }
  @AuraEnabled
  public List<String> applicableVendorTypeList { get; set; }
  @AuraEnabled
  public String subcontractors { get; set; }
  @AuraEnabled
  public String clientS3FolderName { get; set; }
  @AuraEnabled
  public String clientAccountID { get; set; }
  @AuraEnabled
  public String subsidiaries { get; set; }
  @AuraEnabled
  public List<String> applicableAgreementTypeList { get; set; }
  @AuraEnabled
  public String vendorType { get; set; }
  @AuraEnabled
  public String remitEmail { get; set; }
  @AuraEnabled
  public String vendorTypeName { get; set; }
  @AuraEnabled
  public String formenteraCompanyTags { get; set; }
  @AuraEnabled
  public String VeriforceContractorID { get; set; }
  @AuraEnabled
  public String clientRelatedVeriforceFormenteraID { get; set; }
  @AuraEnabled
  public String veriforceCompanyId { get; set; }
  @AuraEnabled
  public String incidentStatisticsStatus { get; set; }
  @AuraEnabled
  public String vendorTypeAgreement { get; set; }
  @AuraEnabled
  public Integer numberOfEmployees { get; set; }
  @AuraEnabled
  public Boolean isFavorite { get; set; }
  @AuraEnabled
  public Decimal overallRank { get; set; }
  @AuraEnabled
  public String overallRankingStatus { get; set; }
  @AuraEnabled
  public String iban { get; set; }
  @AuraEnabled
  public String swiftBicCode { get; set; }


  public VendorDetailWrapper() {
  }

  public VendorDetailWrapper(
    Account account,
    List<Vendor_Product__c> products,
    List<Vendor_Location__c> locations,
    Boolean isFavorite
  ) {
    this.accountId = account.Id;
    this.isFavorite = isFavorite;
    this.applicableOnboardingDocumentsList = account.Required_Onboarding_Documents__c;
    this.clientRelatedVeriforceFormenteraID = account.Client_Account__r.Veriforce_Formentera_ID__c;
    this.accountNumber = account.Account_Number__c;
    this.accountStatus = account.Account_Status__c;
    this.customerPaymentTypeList = String.isNotBlank(account.Customer_Payment_Type__c) 
        ? account.Customer_Payment_Type__c.split(';') 
        : new List<String>();
    /*this.overallAccountCompliance = 'Verified';
    if (
      account.Overall_Account_Compliance__c == null ||
      account.Overall_Account_Compliance__c == 'Non-Compliant' ||
      account.Overall_Account_Compliance__c == 'Expired' ||
      account.Overall_Account_Compliance__c == 'Expiring' ||
      account.Overall_Account_Compliance__c == 'Pending Agent Response' ||
      account.Overall_Account_Compliance__c == 'Missing Agent Contact'
    ) {
      this.overallAccountCompliance = 'High Risk';
    }*/
    
    this.overallAccountCompliance = account.Status__c;
    // this.annualRevenue = account.Annual_Revenue__c;
    // this.yearoperation = account.Years_in_Operation__c;
    this.parentName = account.Parent.Name;
    this.clientVendorId = account.Client_Vendor_Code_Number__c;
    this.incidentStatisticsStatus = account.Incident_Statistics_Status__c;
    this.overallRank = account.Overall_Rank__c;
    this.overallRankingStatus = account.Overall_Ranking_Status__c;
    this.numberOfEmployees = account.NumberOfEmployees;
    this.clientVendorName = account.Client_Account__r.Name;
    this.veriforceCompanyId = account.Veriforce_Company_ID__c;
    // this.lastRegisterName = account.Last_Registered_By__r.Name;
    // this.lastRegister = account.Last_Registered_By__c;
    // this.registrationStatus = account.Registration_Status__c;
    // this.accountType = account.Account_Type__c;
    this.bankName = account.Bank_Name__c;
    // this.businessUnits = account.Business_Units__c;
    // this.legalEntityName = account.Legal_Entity_Name__c;
    // this.llcClassification = account.LLC_Classification__c;
    // this.name = account.Name;
    this.nonCompliantReason = account.Non_Compliant_Reason__c;
    // this.otherTaxClassification = account.Other_Tax_Classification__c;
    this.parentId = account.ParentId != null ? account.ParentId + '' : '';
    this.rejectionReason = account.Rejection_Reason__c;
    this.type = account.Type;
    this.onboardingNotes = account.Onboarding_Notes__c;
    this.vendorRequestId = account.Vendor_Request__c;
    this.Answer2 = account.Answer_2__c;
    this.Answer4 = account.Answer_4__c;
    this.vendorTypeAgreement = account.Vendor_Type__r.Does_Vendor_Require_Agreement__c;
    this.vendorTypeHealth = account.Vendor_Type__r.Health_Safety_Verification_Required__c;
    this.vendorTypeDue = account.Vendor_Type__r.Comprehensive_Due_Diligence_Required__c;
    this.vendorTypeCyber = account.Vendor_Type__r.Cyber_Security_Verification_Required__c;
    // this.paymentTerm = account.Payment_Term__c;
    this.paymentType = account.Payment_Type__c;
    this.phone = account.Phone;
    this.formenteraCompanyTags = account.Formentera_Company_Tags__c;
    // this.routingNumber = account.Routing_Number__c;
    this.remitEmail = account.Remit_Email_Address__c;
    this.status = account.Status__c;
    this.veriforceConnectionStatus = account.Veriforce_Connection_Status__c;
    this.VeriforceContractorID = account.Veriforce_Contractor_ID__c;
    // this.taxClassification = account.Tax_Classification__c;
    // this.taxIdNumber = account.Tax_ID_Number__c;
    // this.taxIdType = account.Tax_ID_Type__c;
    // this.vendorId = account.Vendor_ID__c;
    this.vendorTier = account.Vendor_Risk_Tier__c;
    this.website = account.Website;
    this.x1099OverrideName = account.X1099_Override__c;
    this.clientS3FolderName = account.Client_Account__r.S3_Bucket_Folder_Name__c;
    this.clientAccountID = account.Client_Account__c;
    this.parentAccountId = account.ParentId;
    this.x1099Override = account.X1099_Override_Checkbox__c;
    this.subcontractors = account.Subcontractors__c;
    this.subsidiaries = account.Subsidiaries__c;
    this.onboardingCompleted = account.Vendor_Account_Registration_Completed__c;
    this.vendorType = account.Vendor_Type__r?.Id;
    this.vendorTypeName = account.Vendor_Type__r?.Name;
    this.CertificateStatus = account.Overall_Account_Compliance__c;
    // this.certificialRequestId = account.Certificial_Request_Id__c;
    // this.policyRequestId = account.PolicyRequestId__c;
    // popupate remit and physical address
    this.physicalStreet = account.ShippingStreet;
    this.physicalCity = account.ShippingCity;
    this.physicalState = account.ShippingState;
    this.physicalPin = account.ShippingPostalCode;
    this.physicalCountry = account.ShippingCountry;
    this.remitStreet = account.BillingStreet;
    this.remitCity = account.BillingCity;
    this.remitState = account.BillingState;
    this.remitPin = account.BillingPostalCode;
    this.remitCountry = account.BillingCountry;
    this.iban = account.IBAN__c;
    this.swiftBicCode = account.SWIFT_BIC_Code__c;

    this.locations = new List<Location>();
    this.products = new List<Product>();

    if (locations != null) {
      for (Vendor_Location__c location : locations) {
        Location loc = new Location();
        loc.name = location.Location__r.Name;
        loc.LocationId = location.Location__r.Id;
        loc.Id = location.Id;
        loc.locId = location.Name;
        this.locations.add(loc);
      }
    }

    if (products != null) {
      for (Vendor_Product__c product : products) {
        Product p = new Product();
        p.category = product.Product_Category__c;
        p.Id = product.Id;
        p.name = product.Venlink_Product__r.Name;
        p.VenlinkProduct = product.Venlink_Product__c;
        // Use raw Risk Tier value - formatting will be handled in JavaScript
        p.riskTier = product.Venlink_Product__r.Risk_Tier__c;
        this.products.add(p);
      }
    }
  }

  public class Location {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String locId { get; set; }
    @AuraEnabled
    public string LocationId { get; set; }
  }

  public class Product {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String category { get; set; }
    @AuraEnabled
    public String VenlinkProduct { get; set; }
    @AuraEnabled
    public String riskTier { get; set; }
  }

  public class Document {
    @AuraEnabled
    public String documentId { get; set; }
    @AuraEnabled
    public String contentVersionId { get; set; }
    @AuraEnabled
    public String documentName { get; set; }
    @AuraEnabled
    public String documentType { get; set; }
    @AuraEnabled
    public String documentForceUrl { get; set; }
    @AuraEnabled
    public String PathOnClient { get; set; }
    @AuraEnabled
    public Integer contentSize { get; set; }
  }

  @AuraEnabled
  public List<Folder> data;

  public class Folder {
    @AuraEnabled
    public String folderName { get; set; }

    @AuraEnabled
    public List<File> files { get; set; }

    @AuraEnabled
    public String vendorId { get; set; } // Vendor ID at the folder level

    @AuraEnabled
    public String subFolder { get; set; } // Folder ID at the folder level
 
    @AuraEnabled
    public String dueDiligenceSubType { get; set; } // Name of the subfolder

    public Folder() {
      files = new List<File>();
    }


    // Constructor to extract vendorId from the first available file key
    public Folder(String folderName, List<File> files) {
      this.folderName = folderName;
      this.files = files != null ? files : new List<File>();

      // Extract vendorId from the first available file's key
      if (!files.isEmpty() && files[0].keyWrapper != null) {
        this.vendorId = files[0].keyWrapper.vendorId;
      }
    }
  }

  public class File {
    @AuraEnabled
    public String fileName { get; set; }

    @AuraEnabled
    public String key { get; set; }

    @AuraEnabled
    public String documentId { get; set; }

    @AuraEnabled
    public String folderName { get; set; }

    @AuraEnabled
    public String fileSize { get; set; }

    @AuraEnabled
    public String lastModified { get; set; }

    @AuraEnabled
    public String lastModifiedFormatted { get; set; }

    @AuraEnabled
    public String veriforceDocumentUploadDate { get; set; }

    @AuraEnabled
    public Double fileSizeInKB { get; set; }

    @AuraEnabled
    public String fileType { get; set; }

    @AuraEnabled
    public KeyWrapper keyWrapper { get; set; }

      @AuraEnabled
    public String subFolderkey { get; set; }
 
    @AuraEnabled
    public subfolderWrapper subfolderWrapper { get; set; } // Name of the subfolder
 
    @AuraEnabled
    public String dueDiligenceSubType { get; set; } // Name of the subfolder
 
    @AuraEnabled
    public dueDiligenceTypeWrapper dueDiligenceTypeWrapper { get; set; }

    public File() {
      keyWrapper = new KeyWrapper();
    }
  }

  // Wrapper for the key field
  public class KeyWrapper {
    @AuraEnabled
    public String fullKey { get; set; } // Full key path (e.g., "VEN101959/Bank Information/venlink_logo.jpg")

    @AuraEnabled
    public String vendorId { get; set; } // Extracted vendor ID (e.g., "VEN101959")

    public KeyWrapper() {
    }

    public KeyWrapper(String key) {
      this.fullKey = key;
      this.vendorId = extractVendorId(key);
    }

    private String extractVendorId(String key) {
      if (String.isNotBlank(key)) {
        String[] keyParts = key.split('/');
        return (keyParts.size() > 0) ? keyParts[0] : null; // Extract first segment
      }
      return null;
    }
  }

    public class subfolderWrapper {
      @AuraEnabled
      public String fullKey { get; set; } // Full key path (e.g., "VEN101959/Bank Information/venlink_logo.jpg")
  
      @AuraEnabled
      public String vendorId { get; set; } // Extracted vendor ID (e.g., "VEN101959")
  
      public subfolderWrapper() {
      }
  
      public subfolderWrapper(String subFolderkey) {
        this.fullKey = subFolderkey;
        this.vendorId = extractVendorId(subFolderkey);
      }
  
      private String extractVendorId(String subFolderkey) {
        if (String.isNotBlank(subFolderkey)) {
          String[] keyParts = subFolderkey.split('/');
          return (keyParts.size() > 0) ? keyParts[0] : null; // Extract first segment
        }
        return null;
      }
    
    }
  
    public class dueDiligenceTypeWrapper {
      @AuraEnabled
      public String fullKey { get; set; } // Full key path (e.g., "VEN101959/Bank Information/venlink_logo.jpg")
  
      @AuraEnabled
      public String vendorId { get; set; }
  
    public dueDiligenceTypeWrapper() {
    }
  
    public dueDiligenceTypeWrapper(String dueDiligenceType) {
      this.fullKey = dueDiligenceType;
      this.vendorId = extractVendorId(dueDiligenceType);
    }
  
    private String extractVendorId(String dueDiligenceType) {
      if (String.isNotBlank(dueDiligenceType)) {
        String[] keyParts = dueDiligenceType.split('/');
        return (keyParts.size() > 0) ? keyParts[0] : null; // Extract first segment
      }
      return null;
    }
    }
  
    // FilePreviewWrapper.cls
  public class FilePreviewWrapper {
    @AuraEnabled public String fileName;
    @AuraEnabled public String url;
  
    public FilePreviewWrapper(String fileName, String url) {
        this.fileName = fileName;
        this.url = url;
    }
  }
}
