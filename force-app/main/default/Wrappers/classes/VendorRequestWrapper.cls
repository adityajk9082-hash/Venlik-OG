/**
 * @description       : Vendor Request Wrapper Class
 * @group             :
 * @last modified on  : 11-27-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class VendorRequestWrapper {
  @AuraEnabled
  public String accountId { get; set; }
  @AuraEnabled
  public String accountName { get; set; }
  @AuraEnabled
  public String accountType { get; set; }
  @AuraEnabled
  public String affiliateOrRelatedEmployees { get; set; }
  @AuraEnabled
  public String answer1 { get; set; }
  @AuraEnabled
  public String answer2 { get; set; }
  @AuraEnabled
  public String answer3 { get; set; }
  @AuraEnabled
  public String answer4 { get; set; }
  @AuraEnabled
  public String businessCase { get; set; }
  @AuraEnabled
  public String createdByName { get; set; }
  @AuraEnabled
  public String email { get; set; }
  @AuraEnabled
  public List<File> files { get; set; }
  @AuraEnabled
  public String firstName { get; set; }
  @AuraEnabled
  public List<String> locationNames { get; set; }
  @AuraEnabled
  public String lastName { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String phone { get; set; }
  @AuraEnabled
  public String productCategory { get; set; }
  @AuraEnabled
  public String productId { get; set; }
  @AuraEnabled
  public String question1 { get; set; }
  @AuraEnabled
  public String question2 { get; set; }
  @AuraEnabled
  public String question3 { get; set; }
  @AuraEnabled
  public String question4 { get; set; }
  @AuraEnabled
  public List<Map<String, Object>> selectedCategories { get; set; }
  @AuraEnabled
  public List<Map<String, Object>> selectedLocations { get; set; }
  @AuraEnabled
  public List<Map<String, Object>> selectedVenlinkProducts { get; set; }
  @AuraEnabled
  public String serviceBeingProvided { get; set; }
  @AuraEnabled
  public String title { get; set; }
  @AuraEnabled
  public String vendorAffiliatedOrRelated { get; set; }
  @AuraEnabled
  public List<String> vendorLocationNames { get; set; }
  @AuraEnabled
  public String vendorRequestAccountName { get; set; }
  @AuraEnabled
  public String vendorRequestId { get; set; }
  @AuraEnabled
  public String vendorRequestName { get; set; }
  @AuraEnabled
  public String rejectionReason { get; set; }
  @AuraEnabled
  public String vendorType { get; set; }
  @AuraEnabled
  public String statusLabels { get; set; }
  @AuraEnabled
  public List<Location> locations { get; set; }
  @AuraEnabled
  public List<Product> products { get; set; }
  @AuraEnabled
  public List<Documents> documents { get; set; }
  @AuraEnabled
  public String hasAgreementOnFile { get; set; }
  @AuraEnabled
  public String hasW9PricingDepositSlip { get; set; }

  public VendorRequestWrapper() {
  }

  public VendorRequestWrapper(
    Vendor_Request__c vendorRequest,
    List<Vendor_Request_Service__c> vendorProducts,
    List<Vendor_Request_Location__c> vendorLocations,
    List<ContentDocumentLink> vendorDocuments,
    Map<String, String> statusLabels
  ) {
    this.accountId = vendorRequest.Account__c;
    this.accountName = vendorRequest.Account_Name__c;
    this.affiliateOrRelatedEmployees = vendorRequest.Affiliate_or_Related_Employees__c;
    this.status = vendorRequest.Request_Status__c;
    this.answer1 = vendorRequest.Answer_1__c;
    this.answer2 = vendorRequest.Answer_2__c;
    this.answer3 = vendorRequest.Answer_3__c;
    this.answer4 = vendorRequest.Answer_4__c;
    this.businessCase = vendorRequest.Business_Case__c;
    this.createdByName = vendorRequest.CreatedBy.Name;
    this.email = vendorRequest.Email__c;
    this.firstName = vendorRequest.First_Name__c;
    this.lastName = vendorRequest.Last_Name__c;
    this.phone = vendorRequest.Phone__c;
    this.vendorLocationNames = new List<String>();
    this.locationNames = new List<String>();
    this.locations = new List<Location>();
    this.products = new List<Product>();
    this.documents = new List<Documents>();

    this.question1 = vendorRequest.Question_1__c;
    this.question2 = vendorRequest.Question_2__c;
    this.question3 = vendorRequest.Question_3__c;
    this.question4 = vendorRequest.Question_4__c;
    this.serviceBeingProvided = vendorRequest.Service_Being_Provided__c;
    this.vendorAffiliatedOrRelated = vendorRequest.Vendor_Affiliated_or_Related__c;
    this.vendorRequestAccountName = vendorRequest.Account_Name__c;
    this.vendorRequestId = vendorRequest.Id;
    this.vendorRequestName = vendorRequest.Name;
    this.vendorType = vendorRequest.Vendor_Type_Lkp__r.Name;
    this.title = vendorRequest.Title__c;
    this.answer1 = vendorRequest.Answer_1__c;
    this.answer2 = vendorRequest.Answer_2__c;
    this.answer3 = vendorRequest.Answer_3__c;
    this.answer4 = vendorRequest.Answer_4__c;
    this.rejectionReason = vendorRequest.Rejection_Reason__c;
    this.hasAgreementOnFile = vendorRequest.Answer_3__c;
    this.hasW9PricingDepositSlip = vendorRequest.Has_W9_Pricing_Deposit_Slip__c;
    this.status = statusLabels.get(vendorRequest.Request_Status__c) != null
      ? statusLabels.get(vendorRequest.Request_Status__c)
      : vendorRequest.Request_Status__c;

    if (vendorLocations != null && !vendorLocations.isEmpty()) {
      for (Vendor_Request_Location__c location : vendorLocations) {
        Location loc = new Location();
        loc.name = location.Vendor_Location__r.Name;
        loc.locId = location.Name;
        this.locations.add(loc);
      }
    }

    if (vendorProducts != null && !vendorProducts.isEmpty()) {
      for (Vendor_Request_Service__c product : vendorProducts) {
        Product p = new Product();
        p.category = product.Product_Category__c;
        p.name = product.Venlink_Product__r.Name;
        this.products.add(p);
      }
    }

    if (vendorDocuments != null && !vendorDocuments.isEmpty()) {
      for (ContentDocumentLink documents : vendorDocuments) {
        Documents cDocuments = new Documents();
        cDocuments.Id = documents.Id;
        cDocuments.Title = documents.ContentDocument.Title;
        cDocuments.FileType = documents.ContentDocument.FileType;
        cDocuments.ContentDocumentId = documents.ContentDocumentId;
        this.documents.add(cDocuments);
      }
    }
  }

  public class Location {
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String locId { get; set; }
  }

  public class File {
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String documentId { get; set; }
    @AuraEnabled
    public String contentVersionId { get; set; }
    @AuraEnabled
    public String documentType { get; set; }
  }

  public class Product {
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String category { get; set; }
  }

  public class Documents {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String Title { get; set; }
    @AuraEnabled
    public String documentType { get; set; }
    @AuraEnabled
    public String FileType { get; set; }
    @AuraEnabled
    public String ContentDocumentId { get; set; }
  }

  public class VendorWrapper {
    @AuraEnabled
    public String vendorName { get; set; }
    @AuraEnabled
    public String vendorId { get; set; }
    @AuraEnabled
    public String vendorEmail { get; set; }
    @AuraEnabled
    public Id vendorContactId { get; set; }
  }
}