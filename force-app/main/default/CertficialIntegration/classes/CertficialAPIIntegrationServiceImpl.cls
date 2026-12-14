/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-06-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class CertficialAPIIntegrationServiceImpl implements CertficialAPIIntegrationService.API {
  public static final String GET_POLICY_DETAILS_URL = '/services/certificial/getPolicyDetails?policyRequestId={0}&isAsync=true';
  public static final String ADD_AGENT_URL = '/services/certificial/addAgents';
  public static final String UPDATE_AGENT_URL = '/services/certificial/changeAgents';
  public static final String ENROLL_VENDOR_URL = '/services/certificial/enrollments';
  public static final String GET_ENROLLMENT_STATUS_URL = '/services/certificial/getEnrollmentStatus?policyRequestId={0}';
  public static final String CANCEL_POLICY_URL = '/services/certificial/cancelPolicy';
  public static final String COMPLIENCE_OVERRIDE_URL = '/services/certificial/updateComplianceOverride';
  public static final String CHANGE_TEMPLATE_URL = '/services/certificial/changeTemplate';
  public static final String COI_UPLOAD_URL = '/services/certificial/coiUpload';
  public static final String REMOVE_EXCEPTION = '/services/certificial/removeException';
  public static final String ADD_EXCEPTION_URL = '/services/certificial/createException';

  public String getEnrollmentStatus(String policyRequestId) {
    String url = String.format(
      GET_ENROLLMENT_STATUS_URL,
      new List<String>{ EncodingUtil.urlEncode(policyRequestId, 'UTF-8') }
    );
    String response = AWSAPIService.postAPICall(url, '{}');
    CertficialAPIIntegrationService.EnrollStatusWrapper enrollStatus = (CertficialAPIIntegrationService.EnrollStatusWrapper) JSON.deserialize(
      response,
      CertficialAPIIntegrationService.EnrollStatusWrapper.class
    );
    if (
      enrollStatus != null &&
      enrollStatus.data != null &&
      enrollStatus.data.size() > 0
    ) {
      return enrollStatus.data[0].policyRequestId;
    } else {
      return null;
    }
  }

  public void processPolicyDetailsDataAsync(String policyRequestId) {
    String url = String.format(
      GET_POLICY_DETAILS_URL,
      new List<String>{ EncodingUtil.urlEncode(policyRequestId, 'UTF-8') }
    );
    AWSAPIService.postAPICall(url, '{}');
  }

  public String enrollVendor(CertificialEnrollWrapper enrollWrapper) {
    return AWSAPIService.postAPICall(
      ENROLL_VENDOR_URL,
      JSON.serialize(enrollWrapper)
    );
  }

  public void processCertificialPolicyValidateAPI(
    List<CertificialDataMappingWrapper> certificalWrapperList,
    String policyRequestId
  ) {
    system.debug('CertficialAPIIntegrationServiceImpl---processCertificialPolicyValidateAPI---');
    system.debug('certificalWrapperList---CertficialAPIIntegrationServiceImpl--: ' + certificalWrapperList);
    CertficialAPIIntegrationHelper.processCertificialPolicyValidateAPI(
      certificalWrapperList,
      policyRequestId
    );
  }

  public void processAddAgent(
    CertficialAPIIntegrationService.AddAgentWrapper addAgentWrapper
  ) {
    AWSAPIService.postAPICall(ADD_AGENT_URL, JSON.serialize(addAgentWrapper));
  }
  public void processChangeAgent(
    CertficialAPIIntegrationService.ChangeAgentWrapper changeAgentWrapper
  ) {
    AWSAPIService.postAPICall(
      UPDATE_AGENT_URL,
      JSON.serialize(changeAgentWrapper)
    );
  }

  public String cancelPolicy(
    String cancelTrackingReason,
    Integer policyRequestId,
    Integer policyId,
    Integer policyType
  ) {
    CancelPolicyTracking cancelTrack = new CancelPolicyTracking(
      cancelTrackingReason,
      policyRequestId,
      policyId,
      policyType
    );
    system.debug('cancelTrack----------: ' + cancelTrack);
    String requestBody = JSON.serialize(cancelTrack);
    system.debug('requestBody----------: ' + requestBody);

    String response = AWSAPIService.postAPICall(CANCEL_POLICY_URL, requestBody);
    system.debug('response----------: ' + response);
    Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(
      response
    );
    system.debug('jsonResponse----------: ' + jsonResponse);

    String data = String.valueOf(jsonResponse.get('status'));
    if (Integer.valueOf(jsonResponse.get('code')) != 200) {
      String errorMessage = String.valueOf(jsonResponse.get('error'));
      system.debug('Error in canceling policy: ' + errorMessage);
    }
    return data;
  }

  //To update compliance override
  public String complianceOverride(String requestBody) {
    return AWSAPIService.postAPICall(COMPLIENCE_OVERRIDE_URL, requestBody);
  }

  // To change Template
  public String changeTemplate(String requestBody) {
    return AWSAPIService.postAPICall(CHANGE_TEMPLATE_URL, requestBody);
  }

  // To remove exception
  public String removeException(String requestBody) {
    return AWSAPIService.putAPICall(REMOVE_EXCEPTION, requestBody);
  }

  // To upload COI
  public String coiUpload(String requestBody) {
    return AWSAPIService.postAPICall(COI_UPLOAD_URL, requestBody);
  }

  // To add exception
  public String addException(String requestBody) {
    return AWSAPIService.postAPICall( ADD_EXCEPTION_URL, requestBody);
  }

  public class CancelPolicyTracking {
    public String cancelTrackingReason;
    public Policy policies;
    public Integer policyRequestId;

    public CancelPolicyTracking(
      String cancelTrackingReason,
      Integer policyRequestId,
      Integer policyId,
      Integer policyType
    ) {
      this.cancelTrackingReason = cancelTrackingReason;
      this.policyRequestId = policyRequestId;
      this.policies = new Policy(policyId, policyType);
    }
  }
  public class Policy {
    public Integer policyId;
    public Integer policyType;
    public Policy(Integer policyId, Integer policyType) {
      this.policyId = policyId;
      this.policyType = policyType;
    }
  }
}
