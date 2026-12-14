/**
 * @description       :
 * @author            : Sudhanshu Dhere
 * @group             :
 * @last modified on  : 03-15-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public inherited sharing class Constants {
  public static final String GEO = 'GEO';
  public static final String GEO_NON_SHARING = 'GEO - Non Sharing';
  public static final String FSP = 'FSP';
  public static final String FSP_NON_SHARING = 'FSP - Non Sharing';
  public static final String CLIENT_ACCOUNT_RT = 'Client_Account';
  public static final String VENDOR_OG_ACCOUNT_RT = 'Vendor_OG_Account';
  public static final String INTERNAL_USERS = 'InternalUsers';
  public static final String ALL_USERS = 'AllUsers';
  public static final String ACCOUNT_ICON_NAME = 'standard:account';
  public static final String CONTACT_ICON_NAME = 'standard:contact';
  public static final String CONTRACT_ICON_NAME = 'standard:contract';
  public static final String INSURANCE_ICON_NAME = 'standard:insurance';
  public static final String PRODUCT_ICON_NAME = 'standard:product';
  public static final String NOTES_ICON_NAME = 'standard:note';
  public static final String EMAIL_ICON_NAME = 'standard:email';
  public static final String LOCATION_ICON_NAME = 'standard:location';
  public static final String ACCOUNT = 'Account';
  public static final String CONTACT = 'Contact';
  public static final String CONTRACT = 'Contract';
  public static final String INSURANCE = 'Insurance';
  public static final String PRODUCT = 'Product/Service';
  public static final String NOTE = 'Note';
  public static final String EMAIL = 'Email';
  public static final String LOCATION = 'Location';
  public static final String VENDOR_CLIENT_PROFILE = 'Venlink - Client Profile';
  public static final String INSURANCE_BROKER = 'Insurance Broker';
  public static final String INSURANCEID_PREFIX = 'a0F';
  public static final String INSURANCE_REQUIREMENTID_PREFIX = 'a0O';
  public static final String COMPLIANT = 'Compliant';
  public static final String NON_COMPLIANT = 'Non-Compliant';
  public static final String COMPLIANCE_ISSUE = 'Compliance Issue';
  public static final String APPROVED = 'Active';
  //Account RecordType Developer Name
  public static final String ACCOUNT_RECORDTYPE_CLIENT_ACCOUNT = 'Client Account';
  public static final String ACCOUNT_RECORDTYPE_CLIENT_ACCOUNT_API_NAME = 'Client_Account';
  public static final String ACCOUNT_RECORDTYPE_VENDOR_SOLAR_ACCOUNT = 'Vendor - Solar Account';
  public static final String ACCOUNT_RECORDTYPE_VENDOR_VENDOR = 'Vendor';
  //Account Object
  public static final String NON_COMPLIANT_CONTRACT_EXPIRED = 'Non-Compliant – Contract Expired';
  public static final String NON_COMPLIANT_INSURANCE_EXPIRED = 'Non-Compliant – Insurance Expired';
  public static final String NON_COMPLIANT_CONTRACT_INSURANCE_EXPIRED = 'Non-Compliant – Contract & Insurance Expired';
  public static final String NON_COMPLIANT_ONBOARDING_IN_PROGRESS = 'Non-Compliant – Onboarding in Progress';
  //Account Registration_status__c picklist value
  public static final String ACCOUNT_STATUS_VENDOR_REGISTRACTION = 'Vendor Registration';
  //public static final String ACCOUNT_STATUS_BUSINESS_VERIFICATION = 'Business Verification';
  public static final String ACCOUNT_STATUS_DUE_DILIGENCE = 'Due Diligence';
  public static final String ACCOUNT_STATUS_CONTRACT_NEGOTIATION = 'Contract Negotiation';
  public static final String ACCOUNT_STATUS_INSURANCE_VERIFICATION = 'Insurance Verification';
  public static final String ACCOUNT_STATUS_ONBOARDING_COMPLETE = 'Onboarding Complete';
  public static final String ACCOUNT_STATUS_ONBOARDING_CANCELED = 'Onboarding Canceled';
  //Account Account_Status__c picklist value
  public static final String ACCOUNT_STATUS_ACTIVE = 'Active'; // label = Active
  public static final String ACCOUNT_STATUS_ONBOARDING_IN_PROCESS = 'Onboarding In Process';
  public static final String ACCOUNT_STATUS_APPROVED = 'Active'; // label = Active
  public static final String ACCOUNT_STATUS_UNAPPROVED = 'Unapproved'; // label = Unapproved
  //Generic Status value.
  public static final String STATUS_APPROVED = 'Approved';
  public static final String STATUS_SUBMITTED = 'Submitted';
  public static final String STATUS_CANCELLED = 'Cancelled';
  //Permission Set Name
  public static final Set<String> PERMISSIONSETNAMES = new Set<String>{
    'Requestor',
    'Request Approver',
    'Security',
    'Legal',
    'Insurance',
    'Accounting',
    'Operations'
  };
  public static final String PERMISSION_SET_NAME_REQUESTER = 'Requestor';
  //Profile Name
  public static final String PROFILE_NAME_CLIENT_USER = 'Client User';
  public static final String PROFILE_NAME_VENLINK_ADMIN = 'Venlink Admin';
  public static final String PROFILE_NAME_VENLINK_CLIENT_PROFILE = 'Venlink - Client Profile';
  //Certificial EndPoints
  public static final String certificialBaseURL;
  public static final String certificialDifferentialURL;
  public static final String overrideCompliantURL;
  public static final String addAgentURL;
  public static final String changeAgentURL;
  //Emails
  public static final List<String> bccEmails = new List<String>{
    'lori@kartandco.com',
    'support@venlink.com'
  };
  //Action Items Stage Mapping
  public static final Map<String, List<String>> ACTION_ITEMS_STAGE_MAPPING = new Map<String, List<String>>{
    'New Vendor Request' => new List<String>{
      'New vendor Request-Approve or Reject Vendor Onboarding Request',
      'New vendor Request - Approve or Reject New Vendor Request'
    },
    'Vendor Registration' => new List<String>{
      'Vendor Registration -Review & Complete Vendor Vendor Account Profile',
      'Vendor Registration - Review Tax Verification Issues',
      'Vendor Registration - Review Bank Authorization Issues',
      'Vendor Registration Help - Missing Primary Contact Details',
      'Vendor Registration -Vendor Registration Help - Missing Secondary Insurance Agent Contact Details',
      'Vendor Registration -Vendor Registration Help - Failure to Register',
      'Vendor Registration Help - Missing Onboarding Documents (e.g. W9, Pricing, Deposit Slip)',
      'Vendor Registration -Conduct IRS Tax Verification',
      'Vendor Registration -Submitted for Vendor Approval'
    },
    'Due Diligence' => new List<String>{
      'Review Health and Safety Issues',
      'Review Health and Safety Assessment',
      'Due Diligence - Review Due Diligence Issues',
      // 'Due Diligence-Conduct Comprehensive Due Diligence Assessment',
      'Due Diligence-Review Comprehensive Due Diligence Assessment',
      'Due Diligence-Vendor Onboarding Help - Health and Safety Corrective Action',
      'Due Diligence-Submitted for Vendor Business Approval',
      'Review Cyber Security Issues'
    },
    'Contract Negotiation' => new List<String>{
      'Accept or Overide Agreement Issues',
      'Contract Negotiation - Contract Redline Review Request',
      'Contract Negotiation -Submitted for Vendor Contract negotitation Approval',
      'Contract Negotiation - Renew Expired Agreement',
      'Contract Negotiation - Create, Facilitate, and/or Upload Agreement'
    },
    'Insurance Verification' => new List<String>{
      'Insurance Verification-Request, Verify, and Approve Insurance Coverage',
      'Insurance Verification-Review Non-compliant Certificate of Insurance(COI)',
      'Insurance Verification-Insurance Waiver Request',
      'Insurance Verification-Insurance Verification Help - Missing Primary Insurance Agent Contact Details',
      'Insurance Verification-Insurance Verification Help - Missing Secondary Insurance Agent Contact Details',
      'Insurance Verification-Insurance Verification Help - Failure to Evidence Insurance',
      'Insurance Verification-Review Expired Certificate of Insurance (COI)',
      'Insurance Verification-Submitted for Vendor Insurance Verification Approval',
      'Insurance Verification - Upload Required Certificate of Insurance (COI)',
      'Insurance Verification - Provide Primary Insurance Agent Contact Details',
      'Insurance Verification - Provide Secondary Insurance Agent Contact Details'
    },
    'Final Review & Approval' => new List<String>{
      'Onboarding Complete-Conduct Final Review and Approve or Reject Vendor Account Profile',
      'Onboarding Complete-Submitted for Vendor onboarding complete Approval',
      'Onboarding Complete-Completed Account Profile'
    },
    'Account Management' => new List<String>{
      'Account Management-Review and Approve Account Changes',
      // 'Account Management-Conduct IRS and Bank Verification Assessments (if tax or bank updates)'
      'Account Management-Account Management-Conduct IRS Tax Verification Assessment',
      'Account Management-Account Management-Conduct Bank Verification Assessment'
    },
    'Email to Case' => new List<String>{
      'Enter in Client Vendor ID'
    }
  };
  //Vendor Enrollment Details
  // public static final String requestorId;
  // public static final Boolean isEvidenceRequest;
  // public static final String instructionText;
  // public static final String projectName;

  static {
    certificialBaseURL = [
      SELECT EndPointURL__c
      FROM Authentication_Setting__mdt
      WHERE DeveloperName = 'Certificial_Base_URL'
      LIMIT 1
    ]
    .EndPointURL__c;
    certificialDifferentialURL = [
      SELECT EndPointURL__c
      FROM Authentication_Setting__mdt
      WHERE DeveloperName = 'Certificial_Differential'
      LIMIT 1
    ]
    .EndPointURL__c;
    overrideCompliantURL = [
      SELECT EndPointURL__c
      FROM Authentication_Setting__mdt
      WHERE DeveloperName = 'Override_Compliant_URL'
      LIMIT 1
    ]
    .EndPointURL__c;
    changeAgentURL = [
      SELECT EndPointURL__c
      FROM Authentication_Setting__mdt
      WHERE DeveloperName = 'Change_Agent_URL'
      LIMIT 1
    ]
    .EndPointURL__c;
    addAgentURL = [
      SELECT EndPointURL__c
      FROM Authentication_Setting__mdt
      WHERE DeveloperName = 'Add_Agent_URL'
      LIMIT 1
    ]
    .EndPointURL__c;
  }
  //Vendor Enrollment Details
  public static final String requestorId;
  public static final Boolean isEvidenceRequest;
  public static final String instructionText;
  public static final String projectName;

  static {
    requestorId = [
      SELECT Value__c
      FROM Settings__mdt
      WHERE MasterLabel = 'requestorId'
      LIMIT 1
    ]
    .Value__c;
    isEvidenceRequest = Boolean.valueOf(
      [
        SELECT Value__c
        FROM Settings__mdt
        WHERE MasterLabel = 'isEvidenceRequest'
        LIMIT 1
      ]
      .Value__c
    );
    instructionText = [
      SELECT Value__c
      FROM Settings__mdt
      WHERE MasterLabel = 'instructionText'
      LIMIT 1
    ]
    .Value__c;
    projectName = [
      SELECT Value__c
      FROM Settings__mdt
      WHERE MasterLabel = 'projectName'
      LIMIT 1
    ]
    .Value__c;
  }
}
