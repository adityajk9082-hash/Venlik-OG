public class CategoryWrapper {
  @AuraEnabled public Id categoryId { get; set; }
  @AuraEnabled public String name { get; set; }
  @AuraEnabled public String categoryCode { get; set; }

  // Default constructor
  // public CategoryWrapper() {}

  // Constructor with Category__c record
  // public CategoryWrapper(Category__c category) {
    // this.categoryId = category.Id;
    // this.name = category.Name;
    // this.categoryCode = category.Category_Code__c;
  // }
}
