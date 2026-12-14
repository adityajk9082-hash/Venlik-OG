public with sharing class VenlinkProductWrapper {
  // Original properties - keep for backward compatibility
  @AuraEnabled
  public Id VenlinkProductId { get; set; }
  // @AuraEnabled
  // public String Name { get; set; }
  // @AuraEnabled
  // public String Category { get; set; }
  @AuraEnabled
  public String Product { get; set; }

  // New properties for enhanced product management
  @AuraEnabled
  public Id productId { get; set; }
  @AuraEnabled
  public String name { get; set; }
  @AuraEnabled
  public String description { get; set; }
  @AuraEnabled
  public String category { get; set; }
  @AuraEnabled
  public Id categoryId { get; set; } // For Category__c lookup
  @AuraEnabled
  public String categoryName { get; set; } // For Category__c name
  @AuraEnabled
  public String family { get; set; }
  @AuraEnabled
  public String customer { get; set; }
  @AuraEnabled
  public String riskTier { get; set; }
  @AuraEnabled
  public Boolean isActive { get; set; }
  @AuraEnabled
  public Id customerId { get; set; }

  // Default constructor
  public VenlinkProductWrapper() {
    this.isActive = true; // Default to active when creating new products
  }

  // Original constructor - keep for backward compatibility
  public VenlinkProductWrapper(Venlink_Product__c venlinkProduct) {
    // Populate original properties
    this.VenlinkProductId = venlinkProduct.Id;
    // this.Name = venlinkProduct.Name;
    // this.Category = venlinkProduct.Category__c;
    // this.Product = venlinkProduct.Product__c;

    // Populate new properties with enhanced data
    this.productId = venlinkProduct.Id;
    this.name = venlinkProduct.Name;
    // this.description = venlinkProduct.Description__c;
    this.categoryId = venlinkProduct.Category__c;
    if (venlinkProduct.Category__r != null) {
      this.categoryName = venlinkProduct.Category__r.Name;
      this.category = venlinkProduct.Category__r.Name; // For display
    }
    // this.family = venlinkProduct.Family__c;
    this.customerId = venlinkProduct.Customer__c;
    if (venlinkProduct.Customer__r != null) {
      this.customer = venlinkProduct.Customer__r.Name;
    }
    this.riskTier = venlinkProduct.Risk_Tier__c;
    this.isActive = venlinkProduct.Is_Active__c;
  }
}
