/**
 * @description       : Service class to integrate with Certificial
 * @Ticket 			 :
 * @author            : Ritesh kumar || May-08-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class CertificialService {
  // Map the value of PolicyType with their developer name of recordType.
  public static Map<String, String> policyTypeVsRecordTypeDeveloperName = new Map<String, String>{
    'Automobile Liability' => 'Automobile_Liability',
    'Commercial General Liability' => 'Commercial_General_Liablity',
    'Workers Compensation and Employers\' Liability' => 'Workers_Compensation_and_Employer_s_Liability'
  };

  //Method to create/Update COI records.
  public static Insurance__c upsertCOIRecord(
    Id existingCOIId,
    String ComplianceReview,
    String requestComplianceStatus
  ) {
    Insurance__c cOIRecord = new Insurance__c();
    cOIRecord.Id = existingCOIId;
    cOIRecord.ComplianceReview__c = ComplianceReview;
    coIRecord.Compliance_Status__c = requestComplianceStatus;
    update cOIRecord;
    return cOIRecord;
  }
  // Get the recordTypeId of Insurance Requirement object based on PolicyType.
  public static Id getInsuranceRequirementRecordTypeId(
    String recordTypeDeveloperName
  ) {
    if (
      policyTypeVsRecordTypeDeveloperName.containsKey(recordTypeDeveloperName)
    ) {
      return Schema.SObjectType.Insurance_Requirement__c.getRecordTypeInfosByDeveloperName()
        .get(policyTypeVsRecordTypeDeveloperName.get(recordTypeDeveloperName))
        .getRecordTypeId();
    }
    return null;
  }

  // get the Insurance Requirement Records Id for COI records.
  public static Map<String, String> getInsuranceRequirementRecordIds(
    String existingCOIId
  ) {
    Map<String, String> requestPolicyTypeIdVsRecordIdMap = new Map<String, String>();
    for (Insurance_Requirement__c ir : [
      SELECT Id, RequestPolicyTypeId__c
      FROM Insurance_Requirement__c
      WHERE Certificate_of_Insurance__c = :existingCOIId
    ]) {
      requestPolicyTypeIdVsRecordIdMap.put(ir.RequestPolicyTypeId__c, ir.Id);
    }
    return requestPolicyTypeIdVsRecordIdMap;
  }

  public static List<Policy_Limit__c> getPolicyLimits(
    List<CertificialDataMappingWrapper.cls_limitcomparison> policyLimitObjects,
    Insurance_Requirement__c insReq
  ) {
    List<Policy_Limit__c> policyLimits = new List<Policy_Limit__c>();
    for (
      CertificialDataMappingWrapper.cls_limitcomparison plObject : policyLimitObjects
    ) {
      Policy_Limit__c policyLimit = new Policy_Limit__c();
      if (plObject == null) {
        continue;
      } else {
        policyLimit.LimitId__c = String.valueOf(plObject.id);
        policyLimit.Name = String.valueOf(plObject.name);
        policyLimit.Modified_On__c = getDateTimeValues(
          String.valueOf(plObject.modified)
        );
        policyLimit.Limit_Code__c = String.valueOf(plObject.limit_code);
        policyLimit.Policy_Code__c = String.valueOf(plObject.policy_code);
        policyLimit.currencyCode__c = String.valueOf(plObject.currencyCode);
        policyLimit.PolicyRequestStatus__c = String.valueOf(
          plObject.policyRequestStatus
        );
        if (plObject.isDeductible != null) {
          policyLimit.isDeductible__c = Boolean.valueOf(plObject.isDeductible);
        }
        if (plObject.isDeductibleAmount != null) {
          policyLimit.isDeductibleAmount__c = Boolean.valueOf(
            plObject.isDeductibleAmount
          );
        }
        policyLimit.value__c = plObject.value;
        policyLimit.requestId__c = plObject.requestId;
        policyLimit.requestedLimitValue__c = plObject.requestedLimitValue;
        policyLimit.available_limit_value__c = plObject.available_limit_value;
        policyLimit.availableDeductibleValue__c = plObject.availableDeductibleValue;
        policyLimit.requestedDeductibleValue__c = plObject.requestedDeductibleValue;
        policyLimit.Insurance_Requirement__r = insReq;
      }
      policyLimits.add(policyLimit);
    }

    return policyLimits;
  }

  // Method to convert string date into apex Date. Expected String format : 2023-01-01
  public static Date getDateValue(String dateString) {
    if (dateString != null) {
      dateString += ' 00:00:00';
      return Date.valueOf(dateString);
    }
    return null;
  }

  // Method to convert string datetime into apex DateTime.
  public static DateTime getDateTimeValues(String datetimeString) {
    //2023-11-06T16:36:58.302534+00:00 => yyyy-MM-dd HH:mm:ss
    if (datetimeString != null) {
      datetimeString = datetimeString.subStringBefore('.');
      datetimeString = datetimeString.replaceAll('T', ' ');
      return DateTime.valueOf(datetimeString);
    }
    return null;
  }
}
