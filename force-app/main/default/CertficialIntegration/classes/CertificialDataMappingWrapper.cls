/**
 * @description       :CertificialDataMappingWrapper to map the certificial response in to this wapper class.
 * @Ticket 			 :
 * @author            : Ritesh kumar || April-08-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class CertificialDataMappingWrapper {
  public String status;
  public Integer code;
  public cls_data data;
  public class cls_data {
    public cls_policies_data[] policies_data;
    public cls_removedPoliciesData[] removedPoliciesData;
    public String projectName;
    public String insuranceRequirementTemplateName;
    public String ComplianceReview;
    public String requestComplianceStatus;
    public cls_shareDocs shareDocs;
    public cls_addadditionalRemarksRes [] addadditionalRemarksRes;
    public cls_specialEndorsements specialEndorsements;
    public cls_exceptionHistoryData exceptionHistoryData;
    public cls_exceptionResponse[] exceptionResponse;//TODO: this is not needed, kept to resolve branch conflict, remove later. This is now under cls_exceptionHistoryData
  }
  // To map the special endorsements response- Additional Remarks(Description of operations)
  public class cls_specialEndorsements {
      public Integer isCompliance;
      public Integer isRequireReview;
      public cls_specialEndorsementDetails[] specialEndorsementDetails;
    }

    public class cls_specialEndorsementDetails {
      public Integer agentId;
      public Integer agencyId;
      public String agentName;
      public String agencyName;
      public cls_specialEndorsementsCompliance[] specialEndorsementsCompliance;
    }

    public class cls_specialEndorsementsCompliance {
      public Integer id;
      public String comments;
      public Integer isCompliance;
      public String old_comments;
      public Boolean isCrossCountry;
      public Integer is_review_case;
      public Integer isRequireReview;
      public Integer spEndorsementId;
      public String specialEndorsement;
      public Integer specialendorsement_code;
    }
  // Add Additional Remarks Response
  public class cls_addadditionalRemarksRes {
    public Integer id;
    public Integer requestId;
    public Integer policyId;
    public Integer policyTypeId;
    public Integer documentId;
    public String complianceName;
    public String comments;
    public Date createdOn;
    public Date modifiedOn;
    public String createdBy;
    public String updatedBy;
    public String complianceType;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isReviewAccepted;
    public Boolean isReviewCase;
    public Boolean isActive;
  }
  // Exception History Response
  public class cls_exceptionHistoryData {
    public cls_exceptionResponse[] exceptionResponse;
    public cls_missingDocsData[] missingDocsData;
    public cls_additionalRemarks[] additionalRemarks;
    public cls_shareCoiReview[] shareCoiReview;
  }
  // Exception Response
  public class cls_exceptionResponse {
    public String policyNumber;
    public String policyType;
    public cls_ExceptionData exceptionData;
    public cls_reviewedData[] reviewedData;
  }
  public class cls_ExceptionData {
    public cls_Limits[] limits;
    public cls_Deductibles[] deductibles;
    public cls_LimitsOtherDetails[] limitsOtherDetails;
    public cls_coverageData[] coverageData;
    public cls_EndorsData[] endorsData;
    public cls_DocsData[] docsData;
    public cls_RatingData[] ratingData;
    public cls_EmptyPolicyData[] emptyPolicyData;
    public string exclusionData;
    public string endorsementRequirementConfigurationData;
  }
  // Exception Response - reviewedData
  public class cls_reviewedData {
  }
  // Exception Response - limits
  public class cls_Limits {
    public Integer id;
    public Integer requestId;
    public Integer policyId;
    public Integer policyTypeId;
    public Integer limitTypeId;
    public String complianceName;
    public Integer acceptedLimit;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Date createdOn;
    public Date modifiedOn;
    public String createdBy;
    public String updatedBy;
    public String complianceType;
    public String expiresDate;
    public Integer otherAcceptedLimit;
    public Integer otherRequiredLimit;
    public String exceptionComment;
    public Boolean isActive;
  }
  // Exception Response - coverageData
  public class cls_CoverageData {
    public Integer id;
    public Integer requestId;
    public Integer policyId;
    public Integer policyTypeId;
    public Integer coverageTypeId;
    public String complianceName;
    public Date createdOn;
    public Date modifiedOn;
    public String createdBy;
    public String updatedBy;
    public String complianceType;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
  }
  // Exception Response - Deductibles
  public class cls_Deductibles {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
  // Exception Response - LimitsOtherDetails
  public class cls_LimitsOtherDetails {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
  // Exception Response - EndorsData
  public class cls_EndorsData {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
  // Exception Response - DocsData
  public class cls_DocsData {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
  // Exception Response - RatingData
  public class cls_RatingData {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
  // Exception Response - EmptyPolicyData
  public class cls_EmptyPolicyData {
    public Integer id;
    public Integer requestId;
    public String complianceType;
    public String complianceName;
    public Integer requiredLimit;
    public Integer currentLimit;
    public Integer acceptedLimit;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isActive;
    public String createdBy;
    public Date createdOn;
  }
   // Exception Response - MissingDocsData
  public class cls_missingDocsData {
    public Integer id;
    public Integer requestId;
    public Integer policyId;
    public Integer policyTypeId;
    public Integer documentId;
    public String complianceName;
    public Date createdOn;
    public Date modifiedOn;
    public String createdBy;
    public String updatedBy;
    public String complianceType;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isReviewAccepted;
    public Boolean isReviewCase;
    public Boolean isActive;
  }
  // Exception Response - AdditionalRemarks
  public class cls_additionalRemarks {
    public Integer id;
    public Integer requestId;
    public Integer policyId;
    public Integer policyTypeId;
    public Integer documentId;
    public String complianceName;
    public String comments;
    public String createdOn;
    public String modifiedOn;
    public String createdBy;
    public String updatedBy;
    public String complianceType;
    public String expiresDate;
    public String exceptionComment;
    public Boolean isReviewAccepted;
    public Boolean isReviewCase;
    public Boolean isActive;
  }
  // Exception Response - shareCoiReview
  public class cls_shareCoiReview {
  }

  public class cls_removedPoliciesData {
    public Integer policyId;
    public String policyType;
    public String policyNumber;
    public String policyCode;
    public String dateRemoved;
  }
  public class cls_policies_data {
    public Integer policyId;
    public Integer sharedId;
    public boolean anyWorkerIncluded;
    public String anyTextSelected;
    public String verificationStatus;
    public String cancellationDate;
    public boolean isCrossCountry;
    public String policyNumber;
    public String lastVerificationDate;
    public String requestId;
    public String userId;
    public Integer policyTypeId;
    public String policyCode;
    public String companyId;
    public String insurerId;
    public String insurerName;
    public String insurerNaic;
    public String companyRating;
    public String financialSizeCategoryAlpha;
    public String effectiveFrom;
    public String effectiveTo;
    public Integer responsible_agency_id;
    public String policyType;
    public String currencyType;
    public String policynotes;
    public cls_iscomplianceissue iscomplianceissue;
    public cls_agent agent;
    public cls_oneTimeEndorsements[] endorsements;
    public cls_oneTimeEndorsements[] oneTimeEndorsements;
    public cls_PolicyLimits[] limits;
    public Integer policyLimitCount;
    public Integer blanketLimitCount;
    public Integer locationLimitCount;
    public Cls_coverageType[] coverageType;
    public cls_latestPolicyDoc latestPolicyDoc;
    public String ambestCarrierRating;
    public String templateId;
    public String templateName;
  }

  public class cls_latestPolicyDoc {
    public Integer attachedDocumentId; //935145,
    public String attachedDocumentPath; //"document/info%40bbsolarmaintenance.com/policyshare/COI-04-29-2024-ACORD25-AGYB.pdf",
    public String uploadedDate; //"2024-04-29T17:14:22.395+00:00",
    public String fileURL; //"https://prod-certificial-documents.s3-us-west-2.amazonaws.com/document/info%40bbsolarmaintenance.com/policyshare/COI-04-29-2024-ACORD25-AGYB.pdf"
  }

  public class cls_Document {
    public Integer id { get; set; }
    public String file { get; set; }
    public String name { get; set; }
    public Integer agentId { get; set; }
    public String docType { get; set; }
    public Integer agencyId { get; set; }
    public String agentName { get; set; }
    public String agencyName { get; set; }
    public String agentEmail { get; set; }
    public Integer isCompliance { get; set; }
    public Datetime uploadedDate { get; set; }
    public Datetime certificateDate { get; set; }
    public Integer isRequireReview { get; set; }
  }

  public class cls_shareDocs {
    public List<cls_Document> documents { get; set; }
  }

  public class cls_iscomplianceissue {
    public Integer id;
    public Integer policyId;
    public Integer insuredCompanyId;
    public Integer requestorCompanyId;
    public Integer projectId;
    public Integer shareId;
    public String policyNumber;
    public Integer policyTypeId;
    public String policy_code;
    public String policyTypeName;
    public String requestedBy;
    public String companyName;
    public Integer policyRequestId;
    public boolean isLimitComplianceIssue;
    public boolean limitissue;
    public boolean deductibleissue;
    public boolean missinglimitissue;
    public String expiresOn;
    public String modified;
    public String verificationStatus;
    public Integer isComplianceIssue;
    public Integer isRequireReview;
    public cls_limitcomparison[] limitcomparison;
    public cls_endorsementcomparision[] endorsementcomparision;
    public Integer regionId;
    public String regionName;
  }

  public class cls_limitcomparison {
    public Integer id;
    public String name;
    public String limit_1;
    public boolean other;
    public Decimal value;
    public String parent;
    public String groupId;
    public boolean haschild;
    public String modified;
    public String uiConfig;
    public Integer countryId;
    public Integer requestId;
    public Integer limitIssue;
    public String limit_code;
    public String refAgentId;
    public Integer limitTypeId;
    public String policy_code;
    public String currencyCode;
    public boolean isDeductible;
    public Integer policyTypeId;
    public String groupRelation;
    public Integer limitSequence;
    public String missingLimits;
    public String currencySymbol;
    public String defaultChecked;
    public Integer deductibleIssue;
    public String iso2CountryCode;
    public String iso3CountryCode;
    public Integer limitCategoryId;
    public String requestCreatedOn;
    public Integer missingLimitIssue;
    public String requestModifiedOn;
    public String requestedUiConfig;
    public boolean isDeductibleAmount;
    public String limitcategory_code;
    public boolean policyLimitDisplay;
    public String policyRequestStatus;
    public String request_modified_on;
    public Integer requestedLimitValue;
    public Decimal available_limit_value;
    public Decimal availableDeductibleValue;
    public Integer requestedDeductibleValue;
  }

//  newly added wrapper class for endorsement comparison
public class cls_endorsementcomparision {
    public Integer id;
    public String name;
    public Boolean applied;
    public Integer requestId;
    public Boolean reviewCase;
    public String requestStatus;
    public Integer endorsementIssue;
    public Integer endorsement_code;
    public String requesModifiedOn;
    public String requestCreatedOn;
    public Integer endorsementTypeId;
    public Integer endorsementLevelIssue;
    public String notesExceptionHandling;
    public Integer isDocumentRequiresReview;
    public Integer isDocumentComplianceIssue;
    public Boolean includeEndorsementDocument;
    public Boolean missingEndorsementDocument;
    public Integer requestedEndorsementTypeId;
    public String endorsementRequirementCompliance;
    public String endorsementRequirementConfiguration;
    public Boolean isEndorsementRequirementComplianceIssue;
}


  // To map the Policy Limits response from policyDetails
  public class cls_PolicyLimits{
    public Integer id;
    public Decimal value;
    public Integer limitTypeId;
    public Decimal percentage;
    public String limit_code;
    public String name;
    public Integer policyTypeId;
    public String policy_code;
    public Decimal limitValue;
    public String uiConfig;
    public Decimal deductible;
    public String defaultChecked;
    public Integer countryId;
    public String groupId;
    public String groupRelation;
    public Boolean isDeductible;
    public Integer limitSequence;
    public Integer limitCategoryId;
    public String limitcategory_code;
    public String parent;
    public Boolean haschild;
    public String currencyCode;
    public String currencySymbol;
    public String iso2CountryCode;
    public String iso3CountryCode;
    public Boolean includedLimit;
  }

  public class cls_oneTimeEndorsements {
    public Decimal id;
    public Integer endorsementId;
    public Integer endorsement_code;
    public String endorsementText;
    public String additional_info;
    public boolean applied;
    public String name;
    public Decimal attachedDocumentId;
    public String attachedDocumentName;
    public String attachedDocumentPath;
    public boolean isOneTime;
  }

  public class cls_agent {
    public Integer id;
    public String name;
    public String street;
    public String city;
    public Integer state;
    public String postalCode;
    public Integer primary_contact_id;
    public String primaryContact;
    public Integer agentId;
    public String agentName;
    public String agentEmail;
    public String agentPhoneNumber;
    public String logo;
  }

  public class cls_policiesCovered {
    public Integer coveredPolicyId;
    public String coveredPolicyNumber;
    public Boolean isActive;
    public String coveredPolicyType;
  }

  public class Cls_coverageType {
    public String coverageType;
    public Boolean isApplied;
    public String otherDescription;
  }

  public CertificialDataMappingWrapper parse(String json) {
    system.debug('json: ' + json);
    return (CertificialDataMappingWrapper) System.JSON.deserialize(
      json,
      CertificialDataMappingWrapper.class
    );
  }
}
