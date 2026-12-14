/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-10-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class CertficialAPIIntegrationService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('CertficialAPIIntegrationServiceImpl')
          .newInstance();
      }
      return Instance;
    }
    set;
  }

  private static API getService() {
    return Instance;
  }

  public static void processPolicyDetailsDataAsync(String policyRequestId) {
    getService().processPolicyDetailsDataAsync(policyRequestId);
  }

  public static void processCertificialPolicyValidateAPI(
    List<CertificialDataMappingWrapper> certificalWrapperList,
    String policyRequestId
  ) {
    getService()
      .processCertificialPolicyValidateAPI(
        certificalWrapperList,
        policyRequestId
      );
  }

  public static void processAddAgent(AddAgentWrapper addAgentWrapper) {
    getService().processAddAgent(addAgentWrapper);
  }

  public static void processChangeAgent(ChangeAgentWrapper changeAgentWrapper) {
    getService().processChangeAgent(changeAgentWrapper);
  }

  public static String enrollVendor(CertificialEnrollWrapper enrollWrapper) {
    return getService().enrollVendor(enrollWrapper);
  }

  //get enrollment status
  public static String getEnrollmentStatus(String policyRequestId) {
    return getService().getEnrollmentStatus(policyRequestId);
  }

  public static String cancelPolicy(
    String cancelTrackingReason,
    Integer policyRequestId,
    Integer policyId,
    Integer policyTypeId
  ) {
    return getService()
      .cancelPolicy(
        cancelTrackingReason,
        policyRequestId,
        policyId,
        policyTypeId
      );
  }

  // To override compliance status
  public static String complianceOverride(String requestBody) {
    return getService().complianceOverride(requestBody);
  }

  // To change template
  public static String changeTemplate(String requestBody) {
   return getService().changeTemplate(requestBody);
  }

  // To remove exception
  public static String removeException(String requestBody) {
    return getService().removeException(requestBody);
  }

  // To upload COI
  public static String coiUpload(String requestBody) {
    return getService().coiUpload(requestBody);
  }

  // To add exception
  public static String addException(String requestBody) {
    return getService().addException(requestBody);
  }

  public interface API {
    void processPolicyDetailsDataAsync(String policyRequestId);
    String enrollVendor(CertificialEnrollWrapper enrollWrapper);
    void processCertificialPolicyValidateAPI(
      List<CertificialDataMappingWrapper> certificalWrapperList,
      String policyRequestId
    );

    void processAddAgent(AddAgentWrapper addAgentWrapper);
    void processChangeAgent(ChangeAgentWrapper changeAgentWrapper);
    // coiUpload
    String coiUpload(String requestBody);
    // To get enrollment status
    string getEnrollmentStatus(String policyRequestId);
    // To cancel policy
    String cancelPolicy(
      String cancelTrackingReason,
      Integer policyRequestId,
      Integer policyId,
      Integer policyTypeId
    );
    // To override compliance
    String complianceOverride(String requestBody);

    // To change template
    String changeTemplate(String requestBody);

    // To remove exception
    String removeException(String requestBody);

    // To add exception
    String addException(String requestBody);
  }

  public class AddAgentWrapper {
    public String taxId;
    public String requestorId;
    public List<String> agentEmails = new List<String>();

    public AddAgentWrapper(
      String taxId,
      String requestorId,
      List<String> emails
    ) {
      this.taxId = taxId;
      this.requestorId = requestorId;
      this.agentEmails.addAll(emails);
    }
  }

  public class ChangeAgentWrapper {
    public String taxId;
    public String fromAgentEmail;
    public String toAgentEmail;

    public ChangeAgentWrapper(
      String taxId,
      String fromAgentEmail,
      String toAgentEmail
    ) {
      this.taxId = taxId;
      this.fromAgentEmail = fromAgentEmail;
      this.toAgentEmail = toAgentEmail;
    }
  }
  //wrapper to get enrollment status
  public class EnrollStatusWrapper {
    public String status;
    public Integer code;
    public String message;
    public List<Status> data;
  }
  public class Status {
    public String filename;
    public String insuredUsername;
    public String insuredCompanyName;
    public String policyRequestId;
  }
}
