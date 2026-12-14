/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-23-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class VendorRequestListWrapper {
  @AuraEnabled
  public String vendorRequestId { get; set; }
  @AuraEnabled
  public String vendorName { get; set; }
  @AuraEnabled
  public String name { get; set; }
  @AuraEnabled
  public String primaryContact { get; set; }
  @AuraEnabled
  public String status { get; set; }
  @AuraEnabled
  public String requesterName { get; set; }
  @AuraEnabled
  public String phone { get; set; }
  @AuraEnabled
  public String primaryContactEmail { get; set; }

  public VendorRequestListWrapper(
    Vendor_Request__c vendorRequest,
    Map<String, String> statusLabels
  ) {
    this.name = vendorRequest.Name;
    this.vendorRequestId = vendorRequest.Id;
    this.vendorName = vendorRequest.Account_Name__c;
    this.primaryContact =
      vendorRequest.First_Name__c +
      ' ' +
      vendorRequest.Last_Name__c;
    this.status = statusLabels.get(vendorRequest.Request_Status__c) != null
      ? statusLabels.get(vendorRequest.Request_Status__c)
      : vendorRequest.Request_Status__c;
    this.requesterName = vendorRequest.CreatedBy.Name;
    this.phone = vendorRequest.Phone__c;
    this.primaryContactEmail = vendorRequest.Email__c;
  }
}
