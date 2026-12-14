/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 04-05-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class Cust_VendorService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_VendorServiceImpl').newInstance();

      return Instance;
    }
    set;
  }
  public static List<VendorListWrapper> getAssociatedVendors(
    VendorListRequest request
  ) {
    return getService().getAssociatedVendors(request);
  }

  public static Map<String, Object> getContactbyId(String contactId, ContactWrapper contactWrapper) {
    return getService().getContactbyId(contactId, contactWrapper);
  }

  public static void updateVendorAccountInformation(
    VendorDetailWrapper request
  ) {
    getService().updateVendorAccountInformation(request);
  }

  public static VendorDetailWrapper getVendorDetails(String vendorId) {
    return getService().getVendorDetails(vendorId);
  }

  public static List<VendorDetailWrapper.Document> getVendorDocuments(
    String vendorId
  ) {
    return getService().getVendorDocuments(vendorId);
  }

  public static List<AccountContactRelationWrapper> getContactsByVendorId(String vendorId) {
    return getService().getContactsByVendorId(vendorId);
  }


  public static List<ContactWrapper> checkContactOnParent(ContactWrapper contactWrapper) {
    return getService().checkContactOnParent(contactWrapper);
  }

  public static String saveExistingContact(String contactId , String AccountId , String contactType) {
    return getService().saveExistingContact(contactId, AccountId ,contactType);
  }

  public static String updateExistingContactOnParent(String contactId , ContactWrapper contactWrapper) {
    return getService().updateExistingContactOnParent(contactId, contactWrapper);
  }

  public static List<NotesWrapper> getAssociatedNotesForAccount(Id accountId) {
    System.debug('accountId: ' + accountId);
    return getService().getAssociatedNotesForAccount(accountId);
  }

  public static Map<String, Object> completeAssessment(Id assessmentId) {
    return getService().completeAssessment(assessmentId);
  }

  public static Map<String, Object> getAssessmentDetails(Id assessmentId) {
    return getService().getAssessmentDetails(assessmentId);
  }

  public static Id creatNewNoteForAccount(NotesWrapper note) {
    return getService().creatNewNoteForAccount(note);
  }
  public static Id createNewTaskForAccount(BActionItemsWrapper task) {
    return getService().createNewTaskForAccount(task);
  }
  public static Id createNewTaskForContractNegotiation(BActionItemsWrapper task) {
    return getService().createNewTaskForContractNegotiation(task);
  }
  public static Id createNewTaskForContractNegotiationApproval(BActionItemsWrapper task) {
    return getService().createNewTaskForContractNegotiationApproval(task);
  }
  public static Id saveVendorAccountInformation(
    VendorDetailWrapper vendorDetail
  ) {
    return getService().saveVendorAccountInformation(vendorDetail);
  }
  public static Id rejectVendorRequest(string vendorRequestId, String reason) {
    return getService().rejectVendorRequest(vendorRequestId, reason);
  }

  public static map<String, Object> saveVendorContact(
    ContactWrapper contactWrapper
  ) {
    return getService().saveVendorContact(contactWrapper);
  }

  public static map<String, Object> saveNewVendorContact(
    ContactWrapper contactWrapper
  ) {
    return getService().saveNewVendorContact(contactWrapper);
  }

  public static map<String, Object> showExistingContact(
    ContactWrapper contactWrapper
  ) {
    return getService().showExistingContact(contactWrapper);
  }

  public static Map<String, Object> checkAcrOnSameVendorAccount(
    String email, String accountId
  ) {
    return getService().checkAcrOnSameVendorAccount(email, accountId);
  }

  public static Map<String, Object> saveInsuranceBrokerContact(
    ContactWrapper contactWrapper
  ) {
    return getService().saveInsuranceBrokerContact(contactWrapper);
  }

  public static Map<String, Object> getInsuranceBrokerContactForEdit(
    String contactId,
    String vendorAccountId
  ) {
    return getService().getInsuranceBrokerContactForEdit(contactId, vendorAccountId);
  }

  public static Map<String, Object> getContactByEmail(String email) {
    return getService().getContactByEmail(email);
  }

  public static Id saveVendorProduct(VendorProductWrapper vendorProduct) {
    return getService().saveVendorProduct(vendorProduct);
  }

  public static Id convertVendorRequestToVendor(Id vendorRequestId , Id completedById) {
    return getService().convertVendorRequestToVendor(vendorRequestId , completedById);
  }

  public static void addContactAgentForVendor(
    String vendorId,
    Set<Id> contactIds
  ) {
    getService().addContactAgentForVendor(vendorId, contactIds);
  }

  public static string getRequiredOnboardingDocuments(String vendorId) {
    return getService().getRequiredOnboardingDocuments(vendorId);
  }

  public static void changeContactAgentForVendor(
    String vendorId,
    String newContactId,
    String oldContactId
  ) {
    getService()
      .changeContactAgentForVendor(vendorId, newContactId, oldContactId);
  }

  public static void enrollVendor(String vendorId) {
    getService().enrollVendor(vendorId);
  }

  public string uploadCOI(String vendorId, String fileName, Blob fileBody) {
    return getService().uploadCOI(vendorId, fileName, fileBody);
  }

  public static void deleteVendorDocuments(List<Id> documentIds) {
    getService().deleteVendorDocuments(documentIds);
  }

  public static Id updateVendorOnboardingToApproved(String vendorId) {
    return getService().updateVendorOnboardingToApproved(vendorId);
  }

  public static Id saveProductLocation(VendorLocationWrapper location) {
    return getService().saveProductLocation(location);
  }

  public static Id createPersonAccountForInsuranceBroker(
    String FirstName, String LastName, String Email,String Phone, String Title, String AccountId, Boolean isActive
  ) {
    return getService().createPersonAccountForInsuranceBroker(FirstName, LastName, Email ,Phone, Title, AccountId, isActive);
  }

  public static List<BActionItemsWrapper> getActionItemsByVendorId(
    String vendorId
  ) {
    return getService().getActionItemsByVendorId(vendorId);
  }

  public static Id rejectVendor(String vendorRequestId, String reason) {
    return getService().rejectVendor(vendorRequestId, reason);
  }
  public static List<VendorDetailWrapper.Document> getContentVersionRecord(
    List<Id> contentDocumentIds
  ) {
    return getService().getContentVersionRecord(contentDocumentIds);
  }

  public static Id saveApplicableVendorType(VendorDetailWrapper vendorDetail) {
    return getService().saveApplicableVendorType(vendorDetail);
  }

  public static List<Venlink_Product__c> getAllVenlinkProducts() {
    return getService().getAllVenlinkProducts();
  }
  public static Map<String, Object> getAssociatedLocations(String accountId) {
    return getService().getAssociatedLocations(accountId);
  }

  public static List<IssueWrapper> getIssueByAccountId(String ids) {
    return getService().getIssueByAccountId(ids);
  }

  public static void deleteVendorProducts(List<Id> productIds) {
    getService().deleteVendorProducts(productIds);
  }

  public static void deleteVendorLocations(List<Id> locationIds) {
    getService().deleteVendorLocations(locationIds);
  }

  public static Assessments__c upsertAssessments(AssessmentWrapper wrapper) {
    return getService().upsertAssessments(wrapper);
  }

  public static List<AssessmentWrapper> getAssessmentsRecords(String vendorId) {
    return getService().getAssessmentsRecords(vendorId);
  }

  public static List<Assessments__c> getAssessmentsIncludingParent(String accountId) {
    return getService().getAssessmentsIncludingParent(accountId);
  }

  public static List<Assessments__c> getAssessmentsIncludingParentBulk(Set<Id> accountIds) {
    return getService().getAssessmentsIncludingParentBulk(accountIds);
  }
  public static void deleteVendorDetails(String vendorId) {
    getService().deleteVendorDetails(vendorId);
  }
  public static void inactivateVendor(String vendorId) {
    getService().inactivateVendor(vendorId);
  }
  public static void deleteAssessmentRecord(String recordId, String accountId) {
    getService().deleteAssessmentRecord(recordId, accountId);
  }
  public static void reactivateVendor(String vendorId) {
    getService().reactivateVendor(vendorId);
  }
  public static List<VendorDetailWrapper.Folder> getVendorDocumentsByVendorId(
    Id vendorId
  ) {
    return getService().getVendorDocumentsByVendorId(vendorId);
  }

  public static String getURLToUploadFile(String fileName) {
    return getService().getURLToUploadFile(fileName);
  }

  public static List<IssueWrapper> getIssueByAssessmentId(String assessmentId) {
    return getService().getIssueByAssessmentId(assessmentId);
  }

  //start Methods for S3 file operations
  public static Map<String, String> downloadFileFromS3(String key) {
    return getService().downloadFileFromS3(key);
  }

  public static String getDocumentURLToPriview(String objectKey) {
    return getService().getDocumentURLToPriview(objectKey);
  }

  public static List<VendorDetailWrapper.FilePreviewWrapper> getDocumentURLToPreviewFiles(List<String> FileNames) {
    return getService().getDocumentURLToPreviewFiles(FileNames);
  }

  public static String recreateFolderStructure(String FolderName) {
    return getService().recreateFolderStructure(FolderName);
  }

  public static void deleteFileFromS3(String key) {
    getService().deleteFileFromS3(key);
  }

  public static void deleteLogoFromS3(String key) {
    getService().deleteLogoFromS3(key);
  }

  public static void moveFile(
    List<String> sourceKey,
    String destinationKey
  ) {
    getService().moveFile(sourceKey, destinationKey);
  }
  //end  Methods for S3 file operations

  public static List<String> getCurrentUserAssessmentRequirements(){
    return getService().getCurrentUserAssessmentRequirements();
  }

  public static Map<String, Object> exportDataWithLambda(String clientId, String exportType, String userId) {
    return getService().exportDataWithLambda(clientId, exportType, userId);
  }

  // Product-related methods
  public static List<VenlinkProductWrapper> getProductNames() {
    return getService().getProductNames();
  }

  public static String saveProduct(VenlinkProductWrapper product) {
    return getService().saveProduct(product);
  }
 public static Boolean createOrDeleteFavouriteAccount(Boolean isFavAccount, Id accountId, Id userId) {
    return getService().createOrDeleteFavouriteAccount(isFavAccount, accountId, userId);
}

  public static String updateProductRecord(VenlinkProductWrapper product) {
    return getService().updateProductRecord(product);
  }

  public static Map<String, Object> saveCategory(CategoryWrapper categoryWrapper) {
    return getService().saveCategory(categoryWrapper);
  }

  public interface API {
    Map<String, Object> showExistingContact(ContactWrapper contactWrapper);
    Map<String, Object> getContactbyId(String contactId, ContactWrapper contactWrapper);
    void inactivateVendor(String vendorId);
    void reactivateVendor(String vendorId);
    void deleteVendorDetails(String vendorId);
    Boolean createOrDeleteFavouriteAccount(Boolean isFavAccount, Id accountId, Id userId);
    List<VendorListWrapper> getAssociatedVendors(VendorListRequest request);
    List<String> getCurrentUserAssessmentRequirements();
    void updateVendorAccountInformation(VendorDetailWrapper request);
    VendorDetailWrapper getVendorDetails(String vendorId);
    List<VendorDetailWrapper.Document> getVendorDocuments(String vendorId);
    List<AccountContactRelationWrapper> getContactsByVendorId(String vendorId);
    Id createPersonAccountForInsuranceBroker(String FirstName, String LastName, String Email, String Phone, String Title, String AccountId, Boolean isActive);
    List<ContactWrapper> checkContactOnParent(contactWrapper contactWrapper);
    String saveExistingContact(String contactId , String AccountId , String contactType);
    String updateExistingContactOnParent(String contactId , ContactWrapper contactWrapper);
    map<String, Object> saveVendorContact(ContactWrapper contactWrapper);
    map<String, Object> saveNewVendorContact(ContactWrapper contactWrapper);
    Map<String, Object> saveInsuranceBrokerContact(ContactWrapper contactWrapper);
    Map<String, Object> checkAcrOnSameVendorAccount(String email, String accountId);
    Map<String, Object> getInsuranceBrokerContactForEdit(String contactId, String vendorAccountId);
    Map<String, Object> getContactByEmail(String email);
    Id saveVendorAccountInformation(VendorDetailWrapper vendorDetail);
    Id rejectVendorRequest(Id vendorRequestId, String reason);
    Id rejectVendor(Id vendorRequestId, String reason);
    Id convertVendorRequestToVendor(Id vendorRequestId , Id completedById);
    void addContactAgentForVendor(String vendorId, Set<Id> contactIds);
    void changeContactAgentForVendor(
      String vendorId,
      String newContactId,
      String oldContactId
    );
    void enrollVendor(String vendorId);
    void deleteAssessmentRecord(String recordId, String accountId);
    String uploadCOI(String vendorId, String fileName, Blob fileBody);
    void deleteVendorDocuments(List<Id> documentIds);
    Id updateVendorOnboardingToApproved(String vendorId);
    void deleteVendorProducts(List<Id> productIds);
    void deleteVendorLocations(List<Id> locationIds);
    Id saveVendorProduct(VendorProductWrapper vendorProduct);
    Id saveProductLocation(VendorLocationWrapper location);
    List<VendorDetailWrapper.Document> getContentVersionRecord(
      List<Id> contentDocumentIds
    );
    List<IssueWrapper> getIssueByAssessmentId(String assessmentId);
    List<AssessmentWrapper> getAssessmentsRecords(String vendorId);
    List<Assessments__c> getAssessmentsIncludingParent(String accountId);
    List<Assessments__c> getAssessmentsIncludingParentBulk(Set<Id> accountIds);
    Assessments__c upsertAssessments(AssessmentWrapper wrapper);
    Map<String, Object> completeAssessment(Id assessmentId);
    Map<String, Object> getAssessmentDetails(Id assessmentId);
    List<IssueWrapper> getIssueByAccountId(String ids);
    List<NotesWrapper> getAssociatedNotesForAccount(Id accountId);
    Id creatNewNoteForAccount(NotesWrapper note);
    List<Venlink_Product__c> getAllVenlinkProducts();
    List<BActionItemsWrapper> getActionItemsByVendorId(String vendorId);
    Map<String, Object> getAssociatedLocations(String accountId);
    Id saveApplicableVendorType(VendorDetailWrapper vendorDetail);
    Id createNewTaskForAccount(BActionItemsWrapper task);
    string getRequiredOnboardingDocuments(String vendorId);
    Id createNewTaskForContractNegotiation(BActionItemsWrapper task);
    Id createNewTaskForContractNegotiationApproval(BActionItemsWrapper task);
    //Start Methods for S3 file operations
    List<VendorDetailWrapper.Folder> getVendorDocumentsByVendorId(Id vendorId);
    String getURLToUploadFile(String fileName);
    Map<String, String> downloadFileFromS3(String key);
    String getDocumentURLToPriview(String objectKey);
    List<VendorDetailWrapper.FilePreviewWrapper> getDocumentURLToPreviewFiles(List<String> FileNames);
    String recreateFolderStructure(String FolderName);
    void deleteFileFromS3(String key);
    void deleteLogoFromS3(String key);
    void moveFile(List<String> sourceKey, String destinationKey);
    // End Methods for S3 file operations
    
    // Product-related methods
    List<VenlinkProductWrapper> getProductNames();
    String saveProduct(VenlinkProductWrapper product);
    String updateProductRecord(VenlinkProductWrapper product);
    Map<String, Object> saveCategory(CategoryWrapper categoryWrapper);
    Map<String, Object> exportDataWithLambda(String clientId, String exportType, String userId);
  }

  private static API getService() {
    return Instance;
  }
  public class VendorListRequest {
    public List<String> locations;
    public List<String> services;
    public List<String> vendorTypes;
    public List<String> onboardingStatus;
    public List<String> accountStatus;
    public List<String> venlinkStatus;
    public List<String> vendorRequestStatus;
    public List<String> coiStatus;
    public List<String> contractStatus;
    public List<String> contractExpirationStatus;
    public List<String> insuranceExpirationStatus;
    public String customerId;
    public Boolean showVendorsWithAgreement;
    public Boolean showVendorsWithInsurance;
    public String contactEmail;
    public Boolean isVendorRequest;
  }
}