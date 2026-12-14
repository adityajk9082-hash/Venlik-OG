/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_VendorRequestService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_VendorRequestServiceImpl')
          .newInstance();

      return Instance;
    }
    set;
  }

  public static List<VendorRequestListWrapper> getVendorRequestList(
    String customerId
  ) {
    return getService().getVendorRequestList(customerId);
  }

  public static List<VendorRequestWrapper> getVendorRequestForVendor(
    String vendorId
  ) {
    return getService().getVendorRequestForVendor(vendorId);
  }

  public static List<VendorListWrapper> getVendorRequestListForVendors(
    String customerId
  ) {
    return getService().getVendorRequestListForVendors(customerId);
  }

  public static List<VendorRequestWrapper> getVendorRequestDetails(
    String vendorRequestId
  ) {
    return getService().getVendorRequestDetails(vendorRequestId);
  }

  public static List<VendorRequestWrapper> saveVendorRequest(VendorRequestWrapper vendorRequest) {
    return getService().saveVendorRequest(vendorRequest);
  }

  public static Map<String, Object> deleteContentDocument(
    String contentDocumentId
  ) {
    return getService().deleteContentDocument(contentDocumentId);
  }

  public static List<VendorDetailWrapper.Folder> getVendorRequestDocumentByVendorRequestId(
    String vendorRequestId
  ) {
    return getService().getVendorRequestDocumentByVendorRequestId(vendorRequestId);
  }
  public static List<VendorDetailWrapper.Folder> getVendorRequestDocumentsByUserSession(
    String userTempFolder
  ) {
    return getService().getVendorRequestDocumentsByUserSession(userTempFolder);
  }
  public static List<VendorDetailWrapper.Folder> getVendorRequestAgreementDocumentsByUserSession(
    String userTempFolder
  ) {
    return getService().getVendorRequestAgreementDocumentsByUserSession(userTempFolder);
  }
  public static List<VendorRequestWrapper.VendorWrapper> checkDuplicateVendorName(VendorRequestWrapper vendorRequest) {
    return getService().checkDuplicateVendorName(vendorRequest);
  }

  public interface API {
    List<VendorRequestListWrapper> getVendorRequestList(String customerId);
    List<VendorRequestWrapper> getVendorRequestForVendor(String vendorId);
    List<VendorRequestWrapper> getVendorRequestDetails(String vendorRequestId);
    List<VendorListWrapper> getVendorRequestListForVendors(String customerId);
    List<VendorRequestWrapper> saveVendorRequest(VendorRequestWrapper vendorRequest);
    Map<String, Object> deleteContentDocument(String contentDocumentId);
    List<VendorDetailWrapper.Folder> getVendorRequestDocumentByVendorRequestId(String vendorRequestId);
    List<VendorDetailWrapper.Folder> getVendorRequestDocumentsByUserSession(String userTempFolder);
    List<VendorDetailWrapper.Folder> getVendorRequestAgreementDocumentsByUserSession(String userTempFolder);
    List<VendorRequestWrapper.VendorWrapper> checkDuplicateVendorName(VendorRequestWrapper vendorRequest);
  }

  private static API getService() {
    return Instance;
  }
}
