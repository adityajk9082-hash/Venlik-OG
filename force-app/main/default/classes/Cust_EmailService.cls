/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-14-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_EmailService {
  public Cust_EmailService() {
  }

  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('Cust_EmailServiceImpl').newInstance();
      }
      return Instance;
    }
    set;
  }

  public static void accountVendorRegistrationReminderNotification(
    Account account,
    List<User> usersToNotify
  ) {
    getService().accountVendorRegistrationReminderNotification(account, usersToNotify);
  }

  public static void accountContractNegotiationReminderNotification(
    Account account,
    List<User> usersToNotify
  ) {
    getService().accountContractNegotiationReminderNotification(account, usersToNotify);
  }

  public static void vendorRequestReminderNotification(
    Vendor_Request__c vendorRequest,
    List<User> usersToNotify
  ) {
    getService().vendorRequestReminderNotification(vendorRequest, usersToNotify);
  }

  public static void newVendorRequestNotification(
    Vendor_Request__c vendorRequest,
    List<User> usersToNotify
  ) {
    getService().newVendorRequestNotification(vendorRequest, usersToNotify);
  }

  public static void newVendorNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().newVendorNotification(vendor, usersToNotify);
  }

  public static void businessVerificationNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().businessVerificationNotification(vendor, usersToNotify);
  }

  // public static void conductHealthAndSafetyAssessmentNotification(
  //   Account vendor,
  //   List<User> usersToNotify
  // ) {
  //   DueDiligenceEmailHelper.conductHealthAndSafetyAssessmentNotification(vendor, usersToNotify);
  // }

  // public static void conductCyberSecurityAssessmentNotification(
  //   Account vendor,
  //   List<User> usersToNotify
  // ) {
  //   DueDiligenceEmailHelper.conductCyberSecurityAssessmentNotification(vendor, usersToNotify);
  // }

  public static void conductComprehensiveDueDiligenceNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    DueDiligenceEmailHelper.conductComprehensiveDueDiligenceNotification(vendor, usersToNotify);
  }

  public static void contractNegotiationNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().contractNegotiationNotification(vendor, usersToNotify);
  }
  
  public static void contractNegotiationAPPermissionNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().contractNegotiationAPPermissionNotification(vendor, usersToNotify);
  }

  public static void reactivatedVendorNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().reactivatedVendorNotification(vendor, usersToNotify);
  }
  public static List<User> getActiveUsersForGroup(String groupName, String clientId) {
    return getService().getActiveUsersForGroup(groupName, clientId);
  }

  public static void insuranceVerificationNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().insuranceVerificationNotification(vendor, usersToNotify);
  }

  public static void sendVendorPortalOtpEmail(
    String email,
    String code,
    String type
  ) {
    getService().sendVendorPortalOtpEmail(email, code, type);
  }

  public static void sendVendorRegistrationEmail(Id vendorId , String emailtemplateName, String registrationUrl, Case onboardingCase) {
    getService().sendVendorRegistrationEmail(vendorId, emailtemplateName, registrationUrl, onboardingCase);
  }

  public static void sendVendorSetAndResetPasswordEmail(Id vendorId, String emailtemplateName, String registrationUrl, String toAddressEmail) {
    getService().sendVendorSetAndResetPasswordEmail(vendorId, emailtemplateName, registrationUrl, toAddressEmail);
  }

  public static void sendAssessmentQuestionEmail(Id vendorId , String emailtemplateName) {
    getService().sendAssessmentQuestionEmail(vendorId, emailtemplateName);
  }

  public static void onboardingCompleteNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().onboardingCompleteNotification(vendor, usersToNotify);
  }
  public static void contractRedlineReviewNotification(
  Account vendor,
  List<User> usersToNotify,
  List<Map<String, String>> attachmentFiles
) {
  getService().contractRedlineReviewNotification(vendor, usersToNotify, attachmentFiles);
}
  public static void sendInsuranceNotification(
    Account vendor
  ) {
    getService().sendInsuranceNotification(vendor);
  }

  public static void insuranceVerificationConfirmationNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().insuranceVerificationConfirmationNotification(vendor, usersToNotify);
  }

  public static void inactivateVendorNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().inactivateVendorNotification(vendor, usersToNotify);
  }
  public static void onboardingCompletedNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().onboardingCompletedNotification(vendor, usersToNotify);
  }
  public static void exportDataEmailSendToUser( String URL
  ) {
    getService().exportDataEmailSendToUser(URL);
  }

  public static void vendorRequestRejection(
    Vendor_Request__c vendorRequest,
      List<User> usersToNotify
  ) {
    getService().vendorRequestRejection(vendorRequest, usersToNotify);
  }

  public static void accountDueDiligenceReminderNotification(
    Account account,
    List<User> usersToNotify
  ) {
    getService().accountDueDiligenceReminderNotification(account, usersToNotify);
  }

  public static void accountDueDiligenceReminderNotification(
    Account account,
    List<User> usersToNotify,
    String timelineTrackerId
  ) {
    getService().accountDueDiligenceReminderNotification(account, usersToNotify, timelineTrackerId);
  }

  public static void newVendorRequestRejection(
    String vendorId,
    String vendorEmail
  ) {
    getService().newVendorRequestRejection(vendorId, vendorEmail);
  }

  public static void inviteToVendorEmail(
    Account vendor,
    List<User> usersToNotify
  ) {
    System.debug('inviteToVendorEmail: ' + vendor + '### usersToNotify: ' + usersToNotify);
    getService().inviteToVendorEmail(vendor, usersToNotify);
  }

  public static void sendHighRiskOnboardingCompletedNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    getService().sendHighRiskOnboardingCompletedNotification(vendor, usersToNotify);
  }

  public static void jobSitesAssessmentNotification(String assessmentId, String accountId) {
    getService().jobSitesAssessmentNotification(assessmentId, accountId);
  }

  public static void vendorRegistrationReminderToVendorNotification(
    Account account
  ) {
    getService().vendorRegistrationReminderToVendorNotification(account);
  }

  public static void sendIssueCreatedNotificationToRequester(Issue__c issueRecord, Id vendorId) {
    getService().sendIssueCreatedNotificationToRequester(issueRecord, vendorId);
  }

  public static void sendVeriforceRegistrationNotification(
    Account vendor,
    Vendor_Request__c vendorRequest
  ) {
    getService().sendVeriforceRegistrationNotification(vendor, vendorRequest);
  }

  public interface API {
    void newVendorRequestNotification(
      Vendor_Request__c vendorRequest,
      List<User> usersToNotify
    );
    void jobSitesAssessmentNotification(String assessmentId, String accountId);
    void newVendorNotification(Account vendor, List<User> usersToNotify);
    void businessVerificationNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void contractNegotiationNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void insuranceVerificationNotification(
      Account vendor,
      List<User> usersToNotify
    );

    Void sendVendorPortalOtpEmail(
      String email,
      String code,
      String type
    );
    
    void insuranceVerificationConfirmationNotification(
      Account vendor,
      List<User> usersToNotify
    ); 
    void onboardingCompleteNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void contractRedlineReviewNotification(
      Account vendor,
      List<User> usersToNotify,
      List<Map<String, String>> attachmentFiles
    );
    void onboardingCompletedNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void exportDataEmailSendToUser( String URL
    );
    void inactivateVendorNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void reactivatedVendorNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void vendorRequestRejection(
      Vendor_Request__c vendorRequest,
      List<User> usersToNotify
    );
    
    void sendVendorRegistrationEmail(Id vendorId , String emailtemplateName, String registrationUrl, Case onboardingCase);
    void sendVendorSetAndResetPasswordEmail(Id vendorId, String emailtemplateName, String registrationUrl, String toAddressEmail);
    void sendAssessmentQuestionEmail(Id vendorId , String emailtemplateName);
    void newVendorRequestRejection(String vendorId, String vendorEmail);
    void sendInsuranceNotification(
        Account vendor
      );
    void contractNegotiationAPPermissionNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void inviteToVendorEmail(
      Account vendor,
      List<User> usersToNotify
    );
    void sendHighRiskOnboardingCompletedNotification(
      Account vendor,
      List<User> usersToNotify
    );
    void vendorRequestReminderNotification(
      Vendor_Request__c vendorRequest,
      List<User> usersToNotify
    );
    void accountVendorRegistrationReminderNotification(
      Account account,
      List<User> usersToNotify
    );
    void accountDueDiligenceReminderNotification(
      Account account,
      List<User> usersToNotify
    );
    
    void accountDueDiligenceReminderNotification(
      Account account,
      List<User> usersToNotify,
      String timelineTrackerId
    );
    void accountContractNegotiationReminderNotification(
      Account account,
      List<User> usersToNotify
    );
    void vendorRegistrationReminderToVendorNotification(
      Account account
    );
    void sendIssueCreatedNotificationToRequester(Issue__c issueRecord, Id vendorId);
    void sendVeriforceRegistrationNotification(
      Account vendor,
      Vendor_Request__c vendorRequest
    );
      List<User> getActiveUsersForGroup(String groupName, String clientId);
  }

  public static API getService() {
    return Instance;
  }
}
