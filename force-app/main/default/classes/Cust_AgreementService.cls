/**
 * @description       : Service class for Agreement operations
 **/
public with sharing class Cust_AgreementService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_AgreementServiceImpl')
          .newInstance();

      return Instance;
    }
    set;
  }

  public static List<AgreementWrapper> getContractsByVendorId(String vendorId) {
    return getService().getContractsByVendorId(vendorId);
  }

  public static List<IssueWrapper> getIssueByAgreementId(String agreementId) {
    return getService().getIssueByAgreementId(agreementId);
  }

  public static  Map<Id, String> getPrimaryContactNamesByAccountId(String vendorId) {
    return getService().getPrimaryContactNamesByAccountId(vendorId);
 }
 
  public static  Map<Id, String> getActivePrimaryContactEmailsByAccountId(String vendorId) {
    return getService().getActivePrimaryContactEmailsByAccountId(vendorId);
 }

  public static Map<Id, String> getAllContactsForAccountById(String vendorId) {
    return getService().getAllContactsForAccountById(vendorId);
 }

  public static Map<Id, String> getAllActiveContactEmailsByAccountId(String vendorId) {
    return getService().getAllActiveContactEmailsByAccountId(vendorId);
 }

  public static AgreementWrapper saveVendorAgreement(
    AgreementWrapper agreementDetails,
    List<String> files,
    String documentType
  ) {
    return getService().saveVendorAgreement(agreementDetails, files, documentType);
  }

  public static Id deleteVendorAgreement(Id agreementId) {
    return getService().deleteVendorAgreement(agreementId);
  }

  public static AgreementWrapper updateVendorAgreement(
    AgreementWrapper agreementDetails,
    List<String> files,
    String documentType
  ) {
    return getService()
      .updateVendorAgreement(agreementDetails, files, documentType);
  }

  public static AgreementWrapper deactivateVendorAgreement(
    AgreementWrapper agreementDetails
  ) {
    return getService().deactivateVendorAgreement(agreementDetails);
  }

   public static List<VendorDetailWrapper.Folder> getVendorDocumentsByAgreementId(
    Id vendorId , String ContractNumber
  ) {
    return getService().getVendorDocumentsByAgreementId(vendorId , ContractNumber);
  }
   public static List<VendorDetailWrapper.Folder> getAgreementDocumentsByUserSession(
    String userTempFolder
  ) {
    return getService().getAgreementDocumentsByUserSession(userTempFolder);
  }

  public static void moveFile(List<String> sourceKey, string destinationKey) {
    getService().moveFile(sourceKey, destinationKey);
  }

  public static Map<String, Object> getVendorAccountsAndContracts() {
    return getService().getVendorAccountsAndContracts();
  }

  public interface API {
    Map<Id, String> getPrimaryContactNamesByAccountId(String vendorId);
    Map<Id, String> getActivePrimaryContactEmailsByAccountId(String vendorId);
    Map<Id, String> getAllContactsForAccountById(String vendorId);
    Map<Id, String> getAllActiveContactEmailsByAccountId(String vendorId);
    List<AgreementWrapper> getContractsByVendorId(String vendorId);
    AgreementWrapper saveVendorAgreement(
      AgreementWrapper agreementDetails,
      List<String> files,
      String documentType
    );
    AgreementWrapper updateVendorAgreement(
      AgreementWrapper agreementDetails,
      List<String> files,
      String documentType
    );
    AgreementWrapper deactivateVendorAgreement(
      AgreementWrapper agreementDetails
    );
    
    Id deleteVendorAgreement(Id agreementId);
    List<IssueWrapper> getIssueByAgreementId(String agreementId);
    List<VendorDetailWrapper.Folder> getVendorDocumentsByAgreementId(
      Id vendorId , String ContractNumber
    );
    List<VendorDetailWrapper.Folder> getAgreementDocumentsByUserSession(
      String userTempFolder
    );
    void moveFile(List<String> sourceKey, string destinationKey);
    Map<String, Object> getVendorAccountsAndContracts();
  }



  private static API getService() {
    return Instance;
  }
}
