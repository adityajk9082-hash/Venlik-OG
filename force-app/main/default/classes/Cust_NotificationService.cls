/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_NotificationService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('Cust_NotificationServiceImpl')
          .newInstance();
      }
      return Instance;
    }
    set;
  }

  public static void newVendorRequestNotification(String vendorRequestId) {
    getService().newVendorRequestNotification(vendorRequestId);
  }
  public static void VendorRequestRejectNotification(String vendorRequestId) {
    getService().VendorRequestRejectNotification(vendorRequestId);
  }

  public static void newVendorNotification(String vendorId) {
    getService().newVendorNotification(vendorId);
  }
  
  public static void newVendorRequestNotificationIfNo(String vendorId) {
    getService().newVendorRequestNotificationIfNo(vendorId);
  }

  public static void businessVerificationNotification(String vendorId) {
    getService().businessVerificationNotification(vendorId);
  }

  // public static void conductHealthAndSafetyAssessmentNotification(String vendorId) {
  //   getService().conductHealthAndSafetyAssessmentNotification(vendorId);
  // }

  // public static void conductCyberSecurityAssessmentNotification(String vendorId) {
  //   getService().conductCyberSecurityAssessmentNotification(vendorId);
  // }

    public static void conductComprehensiveDueDiligenceNotification(String vendorId) {
    getService().conductComprehensiveDueDiligenceNotification(vendorId);
  }

  public static void contractNegotiationNotification(String vendorId) {
    getService().contractNegotiationNotification(vendorId);
  }

  public static void insuranceVerificationNotification(String vendorId) {
    getService().insuranceVerificationNotification(vendorId);
  }

  public static void inactivateVendorNotification(String vendorId) {
    getService().inactivateVendorNotification(vendorId);
  }
  public static void reactivatedVendorNotification(String vendorId) {
    getService().reactivatedVendorNotification(vendorId);
  }
  public static void onboardingCompleteNotification(String vendorId) {
    getService().onboardingCompleteNotification(vendorId);
  }
  public static void onboardingCompletedNotification(String vendorId) {
    getService().onboardingCompletedNotification(vendorId);
  }
  public static void inviteToVendorEmail(String vendorId) {
    getService().inviteToVendorEmail(vendorId);
  }
  public static void contractNegotiationAPPermissionNotification(String vendorId) {
    getService().contractNegotiationAPPermissionNotification(vendorId);
  }

   public static void sendHighRiskOnboardingCompletedNotification(String vendorId) {
    getService().sendHighRiskOnboardingCompletedNotification(vendorId);
  }
  public static void bankVerificationRequiredBellNotification(String vendorId) {
    getService().bankVerificationRequiredBellNotification(vendorId);
  } 
  public static void irsVerificationRequiredBellNotification(String vendorId) {
    getService().irsVerificationRequiredBellNotification(vendorId);
  }
  public static void contractRedlineReviewNotification(String vendorId) {
    getService().contractRedlineReviewNotification(vendorId);
  }

  public static void vendorRequestReminderNotification(String vendorRequestId) {
    getService().vendorRequestReminderNotification(vendorRequestId);
  }

  public static void accountVendorRegistrationReminderNotification(String accountId) {
    getService().accountVendorRegistrationReminderNotification(accountId);
  }

  public static EmailMessage accountDueDiligenceReminderNotification(String accountId, String trackerId) {
    return getService().accountDueDiligenceReminderNotification(accountId, trackerId);
  }

  public static EmailMessage accountHealthAndSafetyReminderNotification(String accountId, String trackerId) {
    return getService().accountHealthAndSafetyReminderNotification(accountId, trackerId);
  }

  public static EmailMessage accountCyberSecurityReminderNotification(String accountId, String trackerId) {
    return getService().accountCyberSecurityReminderNotification(accountId, trackerId);
  }

   public static void accountContractNegotiationReminderNotification(String accountId) {
    getService().accountContractNegotiationReminderNotification(accountId);
  }

   public static void vendorRegistrationReminderToVendorNotification(String accountId) {
    getService().vendorRegistrationReminderToVendorNotification(accountId);
  }

  public interface API {
    void newVendorRequestNotification(String vendorRequestId);
    void VendorRequestRejectNotification(String vendorRequestId);
    void newVendorNotification(String vendorId);
    void newVendorRequestNotificationIfNo(String vendorId);
    void businessVerificationNotification(String vendorId);
    //void conductHealthAndSafetyAssessmentNotification(String vendorId);
    //void conductCyberSecurityAssessmentNotification(String vendorId);
    void conductComprehensiveDueDiligenceNotification(String vendorId);
    void contractNegotiationNotification(String vendorId);
    void insuranceVerificationNotification(String vendorId);
    void inviteToVendorEmail(String vendorId);
    void inactivateVendorNotification(String vendorId);
    void bankVerificationRequiredBellNotification(String vendorId);
    void irsVerificationRequiredBellNotification(String vendorId);
    void contractRedlineReviewNotification(String vendorId);
    void reactivatedVendorNotification(String vendorId);
    void onboardingCompleteNotification(String vendorId);
    Notification__c createEmailReminderNotification(String toAddresses, String fromAddress, String emailTemplateName, Boolean saveAsActivity, String whatId, String whoId, DateTime scheduledDate, String status, String type);
    void onboardingCompletedNotification(String vendorId);
    void contractNegotiationAPPermissionNotification(String vendorId);
    void sendHighRiskOnboardingCompletedNotification(String vendorId);
    void vendorRequestReminderNotification(String vendorRequestId);
    void accountVendorRegistrationReminderNotification(String accountId);
    EmailMessage accountDueDiligenceReminderNotification(String accountId, String trackerId);
    EmailMessage accountHealthAndSafetyReminderNotification(String accountId, String trackerId);
    EmailMessage accountCyberSecurityReminderNotification(String accountId, String trackerId);
    void accountContractNegotiationReminderNotification(String accountId);
    void vendorRegistrationReminderToVendorNotification(String accountId);
  }

  private static API getService() {
    return Instance;
  }
}