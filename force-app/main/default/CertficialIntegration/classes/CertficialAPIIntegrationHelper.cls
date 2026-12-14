/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-16-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class CertficialAPIIntegrationHelper {
  // process 1 record at a time
  public static void processCertificialPolicyValidateAPI(
    List<CertificialDataMappingWrapper> certificalWrapperList,
    String policyRequestId
  ) {
    Account vendorRecord = getVendorAccounts(policyRequestId);
    Insurance__c inc = getInsuranceRecordToProcess(vendorRecord.Id);
    processCOIRecords(inc, certificalWrapperList[0], policyRequestId);
    processInsuranceRequirements(
      inc,
      certificalWrapperList[0],
      policyRequestId
    );
    processDocuments(inc, certificalWrapperList[0], policyRequestId);
    updateAccountComplianceSatus(vendorRecord.Id);
  }

  private static Account getVendorAccounts(String policyRequestId) {
    List<Account> vendorAccounts = [
      SELECT Id, Name, PolicyRequestId__c
      FROM Account
      WHERE PolicyRequestId__c = :policyRequestId
    ];
    if (vendorAccounts.isEmpty()) {
      throw new CustomException(
        'No Vendor Record found for ' + policyRequestId
      );
    }
    return vendorAccounts[0];
  }

  private static Insurance__c getInsuranceRecordToProcess(String vendorId) {
    List<Insurance__c> cOIRecords = [
      SELECT Id, Name, Policy_Request_Id__c, Account__c
      FROM Insurance__c
      WHERE Account__c = :vendorId AND Policy_Request_Id__c != NULL
    ];
    if (cOIRecords.isEmpty()) {
      throw new CustomException('Insurance Record Not Found');
    }
    return cOIRecords[0];
  }

  public class CustomException extends Exception {
  }

  public static void processDocuments(
    Insurance__c inc,
    CertificialDataMappingWrapper cOIRecord,
    String policyRequestId
  ) {
    List<Certificate_of_Insurance_Documents__c> documentsToDelete = [
      SELECT Id
      FROM Certificate_of_Insurance_Documents__c
      WHERE Insurance__c = :inc.Id
    ];
    delete documentsToDelete;

    List<Certificate_of_Insurance_Documents__c> documents = new List<Certificate_of_Insurance_Documents__c>();

    if (
      cOIRecord.data == null ||
      cOIRecord.data.shareDocs == null ||
      cOIRecord.data.shareDocs.documents == null
    ) {
      return;
    }

    Set<String> uniqueDocuments = new Set<String>();
    for (
      CertificialDataMappingWrapper.cls_Document clsDocs : cOIRecord.data.shareDocs.documents
    ) {
      if (uniqueDocuments.contains(clsDocs.id + '')) {
        continue;
      }
      uniqueDocuments.add(clsDocs.id + '');

      Certificate_of_Insurance_Documents__c coid = new Certificate_of_Insurance_Documents__c();
      coid.Insurance__c = inc.Id;
      coid.Document_Id__c = clsDocs.id + '';
      coid.Document_Name__c = clsDocs.name;
      coid.Document_Type__c = clsDocs.docType;
      coid.Agent_Name__c = clsDocs.agentName;
      coid.Agency_Name__c = clsDocs.agencyName;
      coid.File_URL__c = clsDocs.file;
      coid.Is_Compliance__c = clsDocs.isCompliance == 1;
      if (coid.File_URL__c != null && coid.File_URL__c.length() > 255) {
        coid.File_URL__c = coid.File_URL__c.subString(0, 254);
      }
      documents.add(coid);
    }
    system.debug('documents------------------' + documents);

    if (documents.isEmpty()) {
      return;
    }

    Database.upsert(
      documents,
      Certificate_of_Insurance_Documents__c.Document_Id__c,
      true
    );
  }

  public static void processCOIRecords(
    Insurance__c insurance,
    CertificialDataMappingWrapper requestBody,
    String policyRequestId
  ) {
    system.debug('requestBody------------------' + requestBody);
    if (requestBody.data == null) {
      return;
    }

    insurance.ComplianceReview__c = requestBody.data.ComplianceReview;
    insurance.Compliance_Status__c = requestBody.data.requestComplianceStatus;
    insurance.Last_Certificial_Sync_On__c = System.now();
    insurance.Last_Certificial_Sync_Error__c = '';
    insurance.Certificial_Sync_Status__c = 'Success';
    insurance.Template_Name__c = requestBody.data.insuranceRequirementTemplateName;
    if (requestBody.data.specialEndorsements != null) {
      processSpecialEndorsements(requestBody.data.specialEndorsements, insurance,
        policyRequestId
      );
    }
    update insurance;
    if(insurance.ComplianceReview__c == 'Complete'){
        TimelineTrackerController.completeTimelineTrackerByCode(insurance.Account__c,TimelineTrackerConstants.COI_COMPLIANCE_REVIEW_COMPLETED);
      }
    
    Account account = getVendorAccounts(policyRequestId);
    String accountId = account.Id;
    system.debug('accountId:-------- ' + accountId);
    List<Account> accounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ accountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
      system.debug('accounts--------:-------- ' + accounts);
    if (!accounts.isEmpty()) {
      Account accountToUpdate = accounts[0];
      accountToUpdate.Template_Name__c = requestBody.data.insuranceRequirementTemplateName;
      system.debug('accountToUpdate--------:-------- ' + accountToUpdate);
      update accountToUpdate;
    }
  }

  /**
   * Delete old records and create new always
   */
  private static void processInsuranceRequirements(
    Insurance__c insurance,
    CertificialDataMappingWrapper requestBody,
    String policyRequestId
  ) {
    // get unique value by policyNumber, insurerNaic, policyType
    List<Insurance_Requirement__c> existingInsuranceRequirements = [
      SELECT
        Id,
        Name,
        RequestPolicyTypeId__c,
        policyNumber__c,
        Certificial_policy_Id__c,
        policyType__c
      FROM Insurance_Requirement__c
      WHERE Certificate_of_Insurance__c = :insurance.Id
    ];
    delete existingInsuranceRequirements;
    system.debug('---1-------insurance--: ' + insurance);

    processActiveInsuranceRequirements(insurance, requestBody, policyRequestId);
    processRemovedInsuranceRequirements(
      insurance,
      requestBody,
      policyRequestId
    );
  }

  private static void processRemovedInsuranceRequirements(
    Insurance__c insurance,
    CertificialDataMappingWrapper requestBody,
    String policyRequestId
  ) {
    if (
      requestBody.data == null ||
      requestBody.data.removedPoliciesData == null
    ) {
      return;
    }

    List<Insurance_Requirement__c> requirementListToUpsert = new List<Insurance_Requirement__c>();
    for (
      CertificialDataMappingWrapper.cls_removedPoliciesData policyData : requestBody.data.removedPoliciesData
    ) {
      Insurance_Requirement__c incRequirement = new Insurance_Requirement__c();
      incRequirement.Certificate_of_Insurance__c = insurance.Id;
      incRequirement.Certificial_policy_Id__c = policyData.policyId;
      incRequirement.verificationStatus__c = 'Removed';
      incRequirement.policyType__c = policyData.policyType;
      incRequirement.policyNumber__c = policyData.policyNumber;

      incRequirement.RecordTypeId = Schema.SObjectType.Insurance_Requirement__c.getRecordTypeInfosByDeveloperName()
        .get('Insurance_Requirement')
        .getRecordTypeId();

      requirementListToUpsert.add(incRequirement);
    }
    insert requirementListToUpsert;
  }

  /**
   * Delete old records and create new always
   */

  private static Boolean isPrimaryInsuranaceAgentPresent = false;
  private static void processActiveInsuranceRequirements(
    Insurance__c insurance,
    CertificialDataMappingWrapper requestBody,
    String policyRequestId
  ) {
    System.debug('processActiveInsuranceRequirements------------------');
    System.debug('insurance------------------' + insurance);
    System.debug('requestBody------------------' + requestBody);
    System.debug('requestBody.data------------------' + requestBody.data);
    System.debug('policyRequestId------------------' + policyRequestId);
    if (requestBody.data == null || requestBody.data.policies_data == null) {
      return;
    }
    system.debug('requestBody------------ ' + requestBody);
    List<Policy_Limit__c> policyLimits = new List<Policy_Limit__c>();
    List<Policy_Limit_Comparison__c> policyLimitsComparisons = new List<Policy_Limit_Comparison__c>();

    // check unique value by PolicyNumber, PolicyTypeId, RequestId
    List<Insurance_Requirement__c> requirementListToUpsert = new List<Insurance_Requirement__c>();
    Map<String, String> agentEmailVsName = new Map<String, String>();
    for (
      CertificialDataMappingWrapper.cls_policies_data policyData : requestBody.data.policies_data
    ) {
      Insurance_Requirement__c incRequirement = new Insurance_Requirement__c();
      incRequirement.Certificial_policy_Id__c = policyData.policyId;

      incRequirement.sharedId__c = policyData.sharedId;
      incRequirement.anyTextSelected__c = policyData.anyTextSelected;

      incRequirement.verificationStatus__c = policyData.verificationStatus;
      incRequirement.CancellationDate__c = CertificialService.getDateValue(
        policyData.cancellationDate
      );
      incRequirement.isCrossCountry__c = policyData.isCrossCountry;
      incRequirement.policyNumber__c = policyData.policyNumber;

      incRequirement.lastVerificationDate__c = CertificialService.getDateValue(
        policyData.lastVerificationDate
      );
      incRequirement.requestId__c = policyData.requestId;
      incRequirement.userId__c = policyData.userId;
      incRequirement.policyTypeId__c = policyData.policyTypeId;
      incRequirement.policyCode__c = policyData.policyCode;
      incRequirement.companyId__c = policyData.companyId;
      incRequirement.insurerId__c = policyData.insurerId;
      incRequirement.insurerName__c = policyData.insurerName;
      incRequirement.insurerNaic__c = policyData.insurerNaic;
      incRequirement.companyRating__c = policyData.companyRating;

      incRequirement.financialSizeCategoryAlpha__c = policyData.financialSizeCategoryAlpha;
      incRequirement.effectiveFrom__c = CertificialService.getDateValue(
        policyData.effectiveFrom
      );
      incRequirement.effectiveTo__c = CertificialService.getDateValue(
        policyData.effectiveTo
      );
      incRequirement.responsible_agency_id__c = policyData.responsible_agency_id;
      incRequirement.policyType__c = policyData.policyType;

      incRequirement.currencyType__c = policyData.currencyType;
      incRequirement.policynotes__c = policyData.policynotes;
      incRequirement.policyLimitCount__c = policyData.policyLimitCount;
      incRequirement.blanketLimitCount__c = policyData.blanketLimitCount;
      incRequirement.locationLimitCount__c = policyData.locationLimitCount;
      incRequirement.AM_Best_Rating__c = policyData.ambestCarrierRating;
      incRequirement.Template_Name__c = policyData.templateName;
      incRequirement.Template_Id__c = policyData.templateId;
      // Agent Information
      if (policyData.agent != null) {
        incRequirement.Agent_Id__c = policyData.agent.agentId;
        incRequirement.Agent_Name__c = policyData.agent.agentName;
        incRequirement.Agent_Email__c = policyData.agent.agentEmail;
        incRequirement.Agent_Phone__c = policyData.agent.agentPhoneNumber;
        incRequirement.Agency_Name__c = policyData.agent.name;
        incRequirement.Agency_Logo__c = policyData.agent.logo;
        isPrimaryInsuranaceAgentPresent = true;
      }
      incRequirement.Certificate_of_Insurance__c = insurance.Id;

      incRequirement.RecordTypeId = Schema.SObjectType.Insurance_Requirement__c.getRecordTypeInfosByDeveloperName()
        .get('Insurance_Requirement')
        .getRecordTypeId();

      if (policyData.iscomplianceissue != null) {
        incRequirement.Policy_Verification_Status__c = policyData.iscomplianceissue.verificationStatus;
        incRequirement.Project_Id__c = policyData.iscomplianceissue.projectId;
        List<CertificialDataMappingWrapper.cls_limitcomparison> policyLimitCompObjs = (List<CertificialDataMappingWrapper.cls_limitcomparison>) policyData.iscomplianceissue.limitcomparison;
        if (policyLimitCompObjs != null && !policyLimitCompObjs.isEmpty()) {
          // policyLimits.addAll(
          //   getPolicyLimits(policyLimitObjects, incRequirement)
          // );
          policyLimitsComparisons.addAll(
            getPolicyLimitComparisons(policyLimitCompObjs, incRequirement)
          );
        }
      }
        List<CertificialDataMappingWrapper.cls_PolicyLimits> policyLimitObjects = (List<CertificialDataMappingWrapper.cls_PolicyLimits>) policyData.limits;
        system.debug('policyLimitObjects------------------' + policyLimitObjects);
        system.debug('policyLimitObjects------12------------' + policyData.limits);
        system.debug('insurance.Account__c------13------------' + insurance.Account__c);
        if (policyLimitObjects != null && !policyLimitObjects.isEmpty()) {
          policyLimits.addAll(
            getPolicyLimits(policyLimitObjects, incRequirement, insurance.Account__c)
          );
        }
      system.debug('incRequirement------------------' + incRequirement);
      processEndorsements(incRequirement, policyData);
      processPolicyCoverage(incRequirement, policyData);

      requirementListToUpsert.add(incRequirement);
      if (policyData.agent != null) {
        if (String.isBlank(policyData.agent.agentName)) {
          agentEmailVsName.put(
            policyData.agent.agentEmail,
            policyData.agent.agentEmail
          );
        } else {
          agentEmailVsName.put( 
            policyData.agent.agentEmail,
            policyData.agent.agentName
          );
        }
      }
    }
    updateStatusOnContact(agentEmailVsName, policyRequestId);
    if (requirementListToUpsert.isEmpty()) {
      return;
    }

    Database.upsert(requirementListToUpsert, true);
    system.debug('--processMissingDocsData--123--incRequirement ' + requirementListToUpsert);
    system.debug('--processMissingDocsData--124--incRequirement ' + requirementListToUpsert.size());
    if( requestBody.data.exceptionHistoryData != null) {
      // Delete existing exception history records for the policy request
      List<Policy_Exception_History__c> existingExceptionHistories = [
        SELECT Id, Insurance_Requirement__c, Request_Id__c
        FROM Policy_Exception_History__c
        WHERE Request_Id__c = :policyRequestId
      ];
      system.debug(
        'existingExceptionHistories------------------' + existingExceptionHistories
      );
      system.debug(
        'existingExceptionHistories size------------------' +
          existingExceptionHistories.size()
      );
      if (!existingExceptionHistories.isEmpty()) {
        //delete existingExceptionHistories;
        Integer batchSize = 9000; 
        List<Policy_Exception_History__c> recordsToDelete = new List<Policy_Exception_History__c>();
        
        for (Policy_Exception_History__c record : existingExceptionHistories) {
          recordsToDelete.add(record);
          
          if (recordsToDelete.size() >= batchSize) {
            delete recordsToDelete;
            recordsToDelete.clear();
          }
        }
        
        if (!recordsToDelete.isEmpty()) {
          delete recordsToDelete;
        }
      }

      for(Insurance_Requirement__c incRequirement : requirementListToUpsert) {
        processExceptionData(
          incRequirement,
          insurance,
          requestBody.data.exceptionHistoryData,
          policyRequestId
        );
      }
      if (requestBody.data.exceptionHistoryData.missingDocsData != null) {
        List<Policy_Exception_History__c> exceptionHistories = new List<Policy_Exception_History__c>();
        processMissingDocsData(
          requestBody.data.exceptionHistoryData,
          insurance,
          exceptionHistories,
          policyRequestId
        );
        if (!exceptionHistories.isEmpty()) {
          Database.upsert(exceptionHistories, true);
        }
      }
    }

    if (!policyLimits.isEmpty()) {
      List<Policy_Limit__c> policyLimitsToUpdate = new List<Policy_Limit__c>();
      Set<String> policyLimitIds = new Set<String>();
      for (Policy_Limit__c pl : policyLimits) {
        if (pl.LimitId__c != null && policyLimitIds.contains(pl.LimitId__c)) {
          continue;
        }
        policyLimitIds.add(pl.LimitId__c);
        pl.Insurance_Requirement__c = pl.Insurance_Requirement__r.Id;
        policyLimitsToUpdate.add(pl);
      }
      Database.upsert(policyLimitsToUpdate, Policy_Limit__c.LimitId__c, true);
    }
    if (!policyLimitsComparisons.isEmpty()) {
      List<Policy_Limit_Comparison__c> policyLimitCompToUpdate = new List<Policy_Limit_Comparison__c>();
      Set<String> policyLimitCompIds = new Set<String>();
      for (Policy_Limit_Comparison__c pl : policyLimitsComparisons) {
        if (pl.Limit_ComparisonId__c != null && policyLimitCompIds.contains(pl.Limit_ComparisonId__c)) {
          continue;
        }
        policyLimitCompIds.add(pl.Limit_ComparisonId__c);
        pl.Insurance_Requirement__c = pl.Insurance_Requirement__r.Id;
        policyLimitCompToUpdate.add(pl);
      }
      Database.upsert(policyLimitCompToUpdate, Policy_Limit_Comparison__c.Limit_ComparisonId__c, true);
    }
  }

  private static List<Policy_Limit__c> getPolicyLimits(
    List<CertificialDataMappingWrapper.cls_PolicyLimits> policyLimitObjects,
    Insurance_Requirement__c insReq,
    String vendorId
  ) {
    List<Policy_Limit__c> policyLimits = new List<Policy_Limit__c>();
    system.debug('policyLimitObjects----------1--------' + policyLimitObjects);
    for (
      CertificialDataMappingWrapper.cls_PolicyLimits plObject : policyLimitObjects
    ) {
      Policy_Limit__c policyLimit = new Policy_Limit__c();
      if (plObject == null) {
        continue;
      } else {
        policyLimit.LimitId__c = vendorId + '-' + String.valueOf(plObject.id);
        policyLimit.Name = String.valueOf(plObject.name);
        policyLimit.limit_code__c = String.valueOf(plObject.limit_code);
        policyLimit.policy_code__c = String.valueOf(plObject.policy_code);
        policyLimit.currencyCode__c = String.valueOf(plObject.currencyCode);
      
        if (plObject.isDeductible != null) {
          policyLimit.isDeductible__c = Boolean.valueOf(plObject.isDeductible);
        }
        policyLimit.value__c = plObject.value;
        policyLimit.Insurance_Requirement__r = insReq;
        policyLimit.Limit_Type_Id__c = plObject.limitTypeId;
      }
      policyLimits.add(policyLimit);
    }
    system.debug('policyLimits----------2--------' + policyLimits);
    return policyLimits;
  }

  private static List<Policy_Limit_Comparison__c> getPolicyLimitComparisons(
    List<CertificialDataMappingWrapper.cls_limitcomparison> policyLimitCompObj,
    Insurance_Requirement__c insReq
  ) {
    List<Policy_Limit_Comparison__c> policyLimitsComparisons = new List<Policy_Limit_Comparison__c>();
    for (
      CertificialDataMappingWrapper.cls_limitcomparison plCompObject : policyLimitCompObj
    ) {
      Policy_Limit_Comparison__c policyLimitComp = new Policy_Limit_Comparison__c();
      if (plCompObject == null) {
        continue;
      } else {
        policyLimitComp.Limit_ComparisonId__c = String.valueOf(plCompObject.id);
        policyLimitComp.Name = String.valueOf(plCompObject.name);
        policyLimitComp.Modified_On__c = getDateTimeValues(
          String.valueOf(plCompObject.modified)
        );
        policyLimitComp.limit_code__c = String.valueOf(plCompObject.limit_code);
        policyLimitComp.policy_code__c = String.valueOf(plCompObject.policy_code);
        policyLimitComp.currencyCode__c = String.valueOf(plCompObject.currencyCode);
        policyLimitComp.PolicyRequestStatus__c = String.valueOf(
          plCompObject.policyRequestStatus
        );
        if (plCompObject.isDeductible != null) {
          policyLimitComp.isDeductible__c = Boolean.valueOf(plCompObject.isDeductible);
        }
        if (plCompObject.isDeductibleAmount != null) {
          policyLimitComp.isDeductibleAmount__c = Boolean.valueOf(
            plCompObject.isDeductibleAmount
          );
        }
        policyLimitComp.value__c = plCompObject.value;
        policyLimitComp.requestId__c = plCompObject.requestId;
        policyLimitComp.Limit_Type_Id__c = plCompObject.limitTypeId;
        policyLimitComp.requestedLimitValue__c = plCompObject.requestedLimitValue;
        policyLimitComp.available_limit_value__c = plCompObject.available_limit_value;
        policyLimitComp.availableDeductibleValue__c = plCompObject.availableDeductibleValue;
        policyLimitComp.requestedDeductibleValue__c = plCompObject.requestedDeductibleValue;
        policyLimitComp.Insurance_Requirement__r = insReq;
        policyLimitComp.Limit_Issue__c = plCompObject.limitIssue == 1;
      }
      policyLimitsComparisons.add(policyLimitComp);
    }

    return policyLimitsComparisons;
  }

  private static void processPolicyCoverage(
    Insurance_Requirement__c incRequirement,
    CertificialDataMappingWrapper.cls_policies_data policyData
  ) {
    incRequirement.Any_Auto__c = false;
    incRequirement.Hired_Autos_Only__c = false;
    incRequirement.Non_Owned_Autos_Only__c = false;
    incRequirement.Owned_Autos_Only__c = false;
    incRequirement.Scheduled_Autos__c = false;
    incRequirement.MCS_90__c = false;
    incRequirement.Claims_Made__c = false;
    incRequirement.Occurrence__c = false;
    incRequirement.Occurrence__c = false;
    incRequirement.Stop_Gap__c = false;
    incRequirement.Location__c = false;
    incRequirement.Policy__c = false;
    incRequirement.Project__c = false;
    incRequirement.Per_Statute__c = false;
    incRequirement.Reefer_Breakdown__c = false;
    incRequirement.Basic__c = false;
    incRequirement.Broad__c = false;
    incRequirement.Special__c = false;
    incRequirement.Named_Specified_Perils__c = false;
    incRequirement.Waiver_of_Subrogration__c = '';
    incRequirement.Other__c = false;
    incRequirement.Other2__c = false;
    incRequirement.Other_Description__c = '';
    incRequirement.Other2_Description__c = '';
    incRequirement.Additional_Policy_Coverage_Symbols__c = '';
    incRequirement.Deductible__c = false;
    incRequirement.All_Risk_Special_Form__c = false;
    if (policyData.coverageType != null && policyData.coverageType.size() > 0) {
      for (
        CertificialDataMappingWrapper.cls_coverageType coverageType : policyData.coverageType
      ) {
        if (
          coverageType.coverageType.equalsIgnoreCase('any_auto') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Any_Auto__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('hired_autos_only') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Hired_Autos_Only__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('non_owned_autos_only') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Non_Owned_Autos_Only__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('owned_autos_only') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Owned_Autos_Only__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('scheduled_autos') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Scheduled_Autos__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('MCS-90') &&
          coverageType.isApplied == true
        ) {
          incRequirement.MCS_90__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('claims_made') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Claims_Made__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('occurrence') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Occurrence__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase(
            'All Risk / Special Form'
          ) && coverageType.isApplied == true
        ) {
          incRequirement.All_Risk_Special_Form__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('stop_gap') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Stop_Gap__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('location') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Location__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('applies_per_policy') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Policy__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('project') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Project__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('per_statute') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Per_Statute__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('reefer_breakdown') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Reefer_Breakdown__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('basic') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Basic__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('broad') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Broad__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('special') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Special__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase(
            'named_specified_perils'
          ) && coverageType.isApplied == true
        ) {
          incRequirement.Named_Specified_Perils__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('applies_per_project') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Project__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('other') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Other__c = true;
          incRequirement.Other_Description__c = coverageType.otherDescription;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('deductible') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Deductible__c = true;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('applies_per_other') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Other__c = true;
          incRequirement.Other_Description__c = coverageType.otherDescription;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('other') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Other__c = true;
          incRequirement.Other_Description__c = coverageType.otherDescription;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('other 2') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Other2__c = true;
          incRequirement.Other2_Description__c = coverageType.otherDescription;
        } else if (
          coverageType.coverageType.equalsIgnoreCase('applies_per_location') &&
          coverageType.isApplied == true
        ) {
          incRequirement.Location__c = true;
        } else if (coverageType.isApplied == true) {
          incRequirement.Additional_Policy_Coverage_Symbols__c +=
            coverageType.coverageType + ',';
        }
      }
    }
  }

  // Method to process exception data
  private static void processExceptionData(
    Insurance_Requirement__c incRequirement,
    Insurance__c insurance,
    CertificialDataMappingWrapper.cls_exceptionHistoryData exceptionHistoryData,
    String policyRequestId
  ) {
    if (exceptionHistoryData == null) {
      return;
    }

    List<Policy_Exception_History__c> exceptionHistories = new List<Policy_Exception_History__c>();
    // if (exceptionHistoryData.missingDocsData != null) {
      // processMissingDocsData(
      //   exceptionHistoryData,
      //   incRequirement,
      //   insurance,
      //   exceptionHistories,
      //   policyRequestId
      // );
    // }
    for (
      CertificialDataMappingWrapper.cls_exceptionResponse response : exceptionHistoryData.exceptionResponse
    ) {
      if (
        response.exceptionData != null &&
        response.exceptionData.coverageData != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processExceptionCoverageData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
      if (
        response.exceptionData != null &&
        response.exceptionData.limits != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processExceptionLimitsData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
      if (
        response.exceptionData != null &&
        response.exceptionData.endorsData != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processEndorsDataExceptionData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
      if (
        response.exceptionData != null &&
        response.exceptionData.docsData != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processDocsDataExceptionData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
      if (
        response.exceptionData != null &&
        response.exceptionData.ratingData != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processRatingDataExceptionData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
      if (
        response.exceptionData != null &&
        response.exceptionData.emptyPolicyData != null &&
        incRequirement.policyType__c == response.policyType
      ) {
        processEmptyPolicyDataExceptionData(
          response,
          incRequirement,
          exceptionHistories,
          policyRequestId
        );
      }
    }
    system.debug('exceptionHistories------------------' + exceptionHistories);
    system.debug('exceptionHistories.size()------------------' + exceptionHistories.size());
    // Insert new exception histories
    if (!exceptionHistories.isEmpty()) {
      Database.upsert(exceptionHistories, true);
    }
  }

  // Method to process coverage data in exception response
  private static void processExceptionCoverageData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    for (
      CertificialDataMappingWrapper.cls_CoverageData coverage : response.exceptionData.coverageData
    ) {
      if (String.valueOf(coverage.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Exception_Id__c = coverage.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Policy_Number__c = String.valueOf(response.policyNumber);
      exceptionHistory.Coverage_Id__c = String.valueOf(coverage.id);
      exceptionHistory.Request_Id__c = String.valueOf(coverage.requestId);
      exceptionHistory.Policy_Id__c = String.valueOf(coverage.policyId);
      exceptionHistory.Policy_Type_Id__c = coverage.policyTypeId;
      exceptionHistory.Coverage_Type_Id__c = String.valueOf(
        coverage.coverageTypeId
      );
      exceptionHistory.Compliance_Name__c = coverage.complianceName;
      exceptionHistory.Created_On__c = coverage.createdOn;
      exceptionHistory.Created_By__c = coverage.createdBy;
      exceptionHistory.Compliance_Type__c = coverage.complianceType;
      exceptionHistory.Expires_Date__c = coverage.expiresDate;
      exceptionHistory.Exception_Comment__c = coverage.exceptionComment;
      exceptionHistory.Is_Active__c = coverage.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }
  // Method to process limits data in exception response
  private static void processExceptionLimitsData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    for (
      CertificialDataMappingWrapper.cls_Limits limitObj : response.exceptionData.limits
    ) {
      if (String.valueOf(limitObj.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Exception_Id__c = limitObj.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Policy_Number__c = String.valueOf(response.policyNumber);
      exceptionHistory.Compliance_Type__c = limitObj.complianceType;
      exceptionHistory.Request_Id__c = String.valueOf(limitObj.requestId);
      exceptionHistory.Policy_Id__c = String.valueOf(limitObj.policyId);
      exceptionHistory.Policy_Type_Id__c = limitObj.policyTypeId;
      exceptionHistory.Limit_Type_Id__c = limitObj.limitTypeId;
      exceptionHistory.Compliance_Name__c = limitObj.complianceName;
      exceptionHistory.Accepted_Limit__c = String.valueOf(
        limitObj.acceptedLimit
      );
      exceptionHistory.Required_Limit__c = String.valueOf(
        limitObj.requiredLimit
      );
      exceptionHistory.Current_Limit__c = String.valueOf(limitObj.currentLimit);
      exceptionHistory.Expires_Date__c = limitObj.expiresDate;
      exceptionHistory.Created_On__c = limitObj.createdOn;
      exceptionHistory.Created_By__c = limitObj.createdBy;
      exceptionHistory.Is_Active__c = limitObj.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }
  // Method to process endorsements data in exception response
  private static void processEndorsDataExceptionData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    for (
      CertificialDataMappingWrapper.cls_EndorsData endorsData : response.exceptionData.endorsData
    ) {
      if (String.valueOf(endorsData.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Exception_Id__c = endorsData.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Request_Id__c = String.valueOf(endorsData.requestId);
      exceptionHistory.Compliance_Name__c = endorsData.complianceName;
      exceptionHistory.Compliance_Type__c = endorsData.complianceType;
      exceptionHistory.Required_Limit__c = String.valueOf(
        endorsData.requiredLimit
      );
      exceptionHistory.Accepted_Limit__c = String.valueOf(
        endorsData.acceptedLimit
      );
      exceptionHistory.Current_Limit__c = String.valueOf(
        endorsData.currentLimit
      );
      exceptionHistory.Expires_Date__c = endorsData.expiresDate;
      exceptionHistory.Exception_Comment__c = endorsData.exceptionComment;
      exceptionHistory.Created_On__c = endorsData.createdOn;
      exceptionHistory.Created_By__c = endorsData.createdBy;
      exceptionHistory.Is_Active__c = endorsData.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }
  // Method to process documents data in exception response
  private static void processDocsDataExceptionData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    for (
      CertificialDataMappingWrapper.cls_DocsData docsData : response.exceptionData.docsData
    ) {
      if (String.valueOf(docsData.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Exception_Id__c = docsData.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Request_Id__c = String.valueOf(docsData.requestId);
      exceptionHistory.Compliance_Name__c = docsData.complianceName;
      exceptionHistory.Compliance_Type__c = docsData.complianceType;
      exceptionHistory.Expires_Date__c = docsData.expiresDate;
      exceptionHistory.Exception_Comment__c = docsData.exceptionComment;
      exceptionHistory.Created_On__c = docsData.createdOn;
      exceptionHistory.Created_By__c = docsData.createdBy;
      exceptionHistory.Is_Active__c = docsData.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }
  // Method to process rating data in exception response
  private static void processRatingDataExceptionData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    for (
      CertificialDataMappingWrapper.cls_ratingData ratingData : response.exceptionData.ratingData
    ) {
      if (String.valueOf(ratingData.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c =incRequirement.Id;
      exceptionHistory.Exception_Id__c = ratingData.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Request_Id__c = String.valueOf(ratingData.requestId);
      exceptionHistory.Compliance_Name__c = ratingData.complianceName;
      exceptionHistory.Compliance_Type__c = ratingData.complianceType;
      exceptionHistory.Expires_Date__c = ratingData.expiresDate;
      exceptionHistory.Exception_Comment__c = ratingData.exceptionComment;
      exceptionHistory.Created_On__c = ratingData.createdOn;
      exceptionHistory.Created_By__c = ratingData.createdBy;
      exceptionHistory.Is_Active__c = ratingData.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }
  // Method to process empty policy data in exception response
  private static void processEmptyPolicyDataExceptionData(
    CertificialDataMappingWrapper.cls_exceptionResponse response,
    Insurance_Requirement__c incRequirement,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    system.debug(
      'response.exceptionData.emptyPolicyData:------ ' +
      response.exceptionData.emptyPolicyData
    );
    if (response.exceptionData.emptyPolicyData == null) {
      return;
    }
    for (
      CertificialDataMappingWrapper.cls_EmptyPolicyData emptyPolicyData : response.exceptionData.emptyPolicyData
    ) {
      if (String.valueOf(emptyPolicyData.requestId) != policyRequestId) {
        continue;
      }
      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Exception_Id__c = emptyPolicyData.id;
      exceptionHistory.Policy_Type__c = response.policyType;
      exceptionHistory.Request_Id__c = String.valueOf(
        emptyPolicyData.requestId
      );
      exceptionHistory.Compliance_Name__c = emptyPolicyData.complianceName;
      exceptionHistory.Compliance_Type__c = emptyPolicyData.complianceType;
      exceptionHistory.Expires_Date__c = emptyPolicyData.expiresDate;
      exceptionHistory.Exception_Comment__c = emptyPolicyData.exceptionComment;
      exceptionHistory.Created_On__c = emptyPolicyData.createdOn;
      exceptionHistory.Created_By__c = emptyPolicyData.createdBy;
      exceptionHistory.Is_Active__c = emptyPolicyData.isActive;
      exceptionHistories.add(exceptionHistory);
    }
    system.debug('exceptionHistories:------ ' + exceptionHistories);
  }
  // Method to process missing documents data in exception response
  private static void processMissingDocsData(
    CertificialDataMappingWrapper.cls_exceptionHistoryData exceptionHistoryData,
    Insurance__c insurance,
    List<Policy_Exception_History__c> exceptionHistories,
    String policyRequestId
  ) {
    if (exceptionHistoryData == null || exceptionHistoryData.missingDocsData == null) {
      return;
    }
    for (
      CertificialDataMappingWrapper.cls_missingDocsData missingDocsData : exceptionHistoryData.missingDocsData
    ) {
      if (String.valueOf(missingDocsData.requestId) != policyRequestId) {
        continue;
      }

      Policy_Exception_History__c exceptionHistory = new Policy_Exception_History__c();
      // exceptionHistory.Insurance_Requirement__c = incRequirement.Id;
      exceptionHistory.Certificate_of_Insurance__c = insurance.Id;
      exceptionHistory.Exception_Id__c = missingDocsData.id;
      exceptionHistory.Request_Id__c = String.valueOf(missingDocsData.requestId);
      exceptionHistory.Compliance_Name__c = missingDocsData.complianceName;
      exceptionHistory.Compliance_Type__c = missingDocsData.complianceType;
      exceptionHistory.Document_Id__c = missingDocsData.documentId;
      exceptionHistory.Created_On__c = missingDocsData.createdOn;
      // exceptionHistory.Modified_On__c = missingDocsData.modifiedOn;
      exceptionHistory.Created_By__c = missingDocsData.createdBy;
      // exceptionHistory.Updated_By__c = missingDocsData.updatedBy;
      exceptionHistory.Expires_Date__c = missingDocsData.expiresDate;
      exceptionHistory.Exception_Comment__c = missingDocsData.exceptionComment;
      exceptionHistory.Is_Active__c = missingDocsData.isActive;
      exceptionHistories.add(exceptionHistory);
    }
  }

  // Method to process additional remarks---- From Exception Response
  // private static void processAdditionalRemarks(
  //   List<CertificialDataMappingWrapper.cls_addadditionalRemarksRes> additionalRemarksResponse,
  //   Insurance__c cOIRecord,
  //   String policyRequestId
  // ) {
  //   // Delete existing additional remarks for the given Certificate of Insurance
  //   List<Additional_Remark__c> existingRemarks = [
  //     SELECT Id
  //     FROM Additional_Remark__c
  //     WHERE Certificate_of_Insurance__c = :cOIRecord.Id
  //   ];
  //   if (!existingRemarks.isEmpty()) {
  //     delete existingRemarks;
  //   }

  //   system.debug('additionalRemarks:------ ' + additionalRemarksResponse);

  //   List<Additional_Remark__c> additionalRemarksList = new List<Additional_Remark__c>();
  //   if (additionalRemarksResponse == null || additionalRemarksResponse.isEmpty()) {
  //     return;
  //   }
  //   for (
  //     CertificialDataMappingWrapper.cls_addadditionalRemarksRes additionalRemark : additionalRemarksResponse ) { 
  //     Additional_Remark__c additionalRemarkObj = new Additional_Remark__c();
  //     additionalRemarkObj.Certificate_of_Insurance__c = String.valueOf(cOIRecord.Id);
  //     additionalRemarkObj.Additional_Remark_Id__c = String.valueOf(additionalRemark.Id);
  //     additionalRemarkObj.Request_Id__c = String.valueOf(additionalRemark.requestId);
  //     additionalRemarkObj.Policy_Id__c = String.valueOf(additionalRemark.policyId);
  //     additionalRemarkObj.Policy_Type_Id__c = String.valueOf(additionalRemark.policyTypeId);
  //     additionalRemarkObj.Document_Id__c = String.valueOf(additionalRemark.documentId);
  //     additionalRemarkObj.Compliance_Name__c = additionalRemark.complianceName;
  //     additionalRemarkObj.Comments__c = additionalRemark.comments;
  //     additionalRemarkObj.Compliance_Type__c = additionalRemark.complianceType;
  //     additionalRemarkObj.Expires_Date__c = additionalRemark.expiresDate;
  //     additionalRemarkObj.Exception_Comment__c = additionalRemark.exceptionComment;
  //     additionalRemarkObj.isReviewAccepted__c = additionalRemark.isReviewAccepted;
  //     additionalRemarkObj.isReviewCase__c = additionalRemark.isReviewCase;
  //     additionalRemarkObj.isActive__c = additionalRemark.isActive;
  //     additionalRemarksList.add(additionalRemarkObj);
  //   }
  //   system.debug('additionalRemarksList:------ ' + additionalRemarksList);
  //   if (!additionalRemarksList.isEmpty()) {
  //     insert additionalRemarksList;
  //   }
  // }

  // Method to process specialEndorsements- (Additional Remarks) from get PolicyData
  private static void processSpecialEndorsements(
    CertificialDataMappingWrapper.cls_specialEndorsements specialEndorsements,
    Insurance__c cOIRecord,
    String policyRequestId
  ) {
    // Delete existing special endorsements for the given Certificate of Insurance
    List<Insurance_Special_Endorsement__c> existingEndorsements = [
        SELECT Id
        FROM Insurance_Special_Endorsement__c
        WHERE Certificate_of_Insurance__c = :cOIRecord.Id
    ];
    if (!existingEndorsements.isEmpty()) {
        delete existingEndorsements;
    }

    system.debug('specialEndorsements:------ ' + specialEndorsements);

    List<Insurance_Special_Endorsement__c> specialEndorsementsList = new List<Insurance_Special_Endorsement__c>();
    if (specialEndorsements == null) {
        return;
    }

    // Process the specialEndorsementDetails
    if (specialEndorsements.specialEndorsementDetails != null) {
        for (CertificialDataMappingWrapper.cls_specialEndorsementDetails detail : specialEndorsements.specialEndorsementDetails) {
            if (detail.specialEndorsementsCompliance != null) {
                for (CertificialDataMappingWrapper.cls_specialEndorsementsCompliance compliance : detail.specialEndorsementsCompliance) {
                    Insurance_Special_Endorsement__c specialEndorsementObj = new Insurance_Special_Endorsement__c();
                    specialEndorsementObj.Certificate_of_Insurance__c = cOIRecord.Id;
                    specialEndorsementObj.Special_Endorsement_Id__c = compliance.id;
                    specialEndorsementObj.Special_Endorsement__c = compliance.specialEndorsement;
                    specialEndorsementObj.Agency_Id__c = detail.agencyId;
                    specialEndorsementObj.Agency_Name__c = detail.agencyName;
                    specialEndorsementObj.Agent_Id__c = detail.agentId;
                    specialEndorsementObj.Agent_Name__c = detail.agentName;
                    specialEndorsementObj.Is_Compliance__c = compliance.isCompliance;
                    specialEndorsementObj.Is_CrossCountry__c = compliance.isCrossCountry;
                    specialEndorsementObj.Is_Require_Review__c = compliance.isRequireReview;
                    specialEndorsementObj.Is_Review_Case__c = compliance.is_review_case;
                    specialEndorsementObj.Sp_Endorsement_Comment__c = compliance.comments;
                    specialEndorsementObj.Old_Comment__c = compliance.old_comments;
                    specialEndorsementsList.add(specialEndorsementObj);
                }
            }
        }
    }

    system.debug('specialEndorsementsList:------ ' + specialEndorsementsList);
    system.debug('Number of special endorsements to insert: ' + specialEndorsementsList.size());

    if (!specialEndorsementsList.isEmpty()) {
        insert specialEndorsementsList;
    }
  }
  
  private static DateTime getDateTimeValues(String datetimeString) {
    //2023-11-06T16:36:58.302534+00:00 => yyyy-MM-dd HH:mm:ss
    if (datetimeString != null) {
      datetimeString = datetimeString.subStringBefore('.');
      datetimeString = datetimeString.replaceAll('T', ' ');
      return DateTime.valueOf(datetimeString);
    }
    return null;
  }

// // New Code
// private static void processEndorsements(
//     Insurance_Requirement__c incRequirement,
//     CertificialDataMappingWrapper.cls_policies_data policyData
// ) {
//     // Only reset Additional_Endorsements field to ensure clean state for comma-separated values
//     incRequirement.Additional_Endorsements__c = '';
 
//     // Step 1: Create Map from endorsement_code → compliance status (only for applied endorsements with compliance data)
//     Map<String, Boolean> endorsementComplianceMap = new Map<String, Boolean>();
//     if (policyData.iscomplianceissue != null && policyData.iscomplianceissue.endorsementcomparision != null) {
//         for (CertificialDataMappingWrapper.cls_endorsementcomparision ec : policyData.iscomplianceissue.endorsementcomparision) {
//             if (ec != null && ec.applied == true && ec.endorsement_code != null) {
//                 Boolean compliant = ec.endorsementIssue == 0;
//                 endorsementComplianceMap.put(String.valueOf(ec.endorsement_code), compliant);
//             }
//         }
//     }
 
//     // Step 2: Process oneTimeEndorsements and map compliance only for those with compliance data
//     if (policyData.oneTimeEndorsements != null) {
//         List<CertificialDataMappingWrapper.cls_oneTimeEndorsements> endorsements =
//             (List<CertificialDataMappingWrapper.cls_oneTimeEndorsements>) policyData.oneTimeEndorsements;
 
//         for (CertificialDataMappingWrapper.cls_oneTimeEndorsements endorsement : endorsements) {
//             if (endorsement == null || !endorsement.applied) continue;
 
//             String endorsementName = endorsement.name;
//             String fileURL = String.isNotBlank(endorsement.attachedDocumentPath) && endorsement.attachedDocumentPath.length() > 255
//                 ? endorsement.attachedDocumentPath.substring(0, 254)
//                 : endorsement.attachedDocumentPath;
 
//             // Check if compliance data exists for this endorsement
//             Boolean hasComplianceData = false;
//             Boolean compliant = false;
//             if (endorsement.endorsement_code != null) {
//                 Boolean complianceValue = endorsementComplianceMap.get(String.valueOf(endorsement.endorsement_code));
//                 if (complianceValue != null) {
//                     hasComplianceData = true;
//                     compliant = complianceValue;
//                 }
//             }
 
//             // Update fields based on known endorsement types - only set compliance if we have compliance data
//             if (endorsementName.equalsIgnoreCase('Additional Insured')) {
//                 incRequirement.Additional_Insured__c = fileURL;
//                 incRequirement.Additional_Insured_Checkbox__c = true;
//                 if (hasComplianceData) {
//                     incRequirement.Additional_Insured_Compliant__c = compliant;
//                 }
//             } else if (endorsementName.equalsIgnoreCase('Non-Contributory')) {
//                 incRequirement.Non_Contributory__c = fileURL;
//                 incRequirement.Non_Contributory_Checkbox__c = true;
//                 if (hasComplianceData) {
//                     incRequirement.Non_Contributory_Compliant__c = compliant;
//                 }
//             } else if (endorsementName.equalsIgnoreCase('Waiver of Subrogation')) {
//                 incRequirement.Waiver_of_Subrogation__c = fileURL;
//                 incRequirement.Waiver_of_Subrogation_Checkbox__c = true;
//                 if (hasComplianceData) {
//                     incRequirement.Waiver_of_Subrogation_Compliant__c = compliant;
//                 }
//             } else if (endorsementName.equalsIgnoreCase('Loss Payee')) {
//                 incRequirement.Loss_Payee__c = fileURL;
//                 incRequirement.Loss_Payee_Checkbox__c = true;
//                 if (hasComplianceData) {
//                     incRequirement.Loss_Payee_Compliant__c = compliant;
//                 }
//             } else {
//                 incRequirement.Additional_Endorsements__c += endorsementName + ',';
//             }
//         }
//     }
// }


  // Old Code
  // private static void processEndorsements(
  //   Insurance_Requirement__c incRequirement,
  //   CertificialDataMappingWrapper.cls_policies_data policyData
  // ) {
  //   incRequirement.Additional_Insured__c = null;
  //   incRequirement.Additional_Insured_Checkbox__c = false;
  //   incRequirement.Non_Contributory__c = null;
  //   incRequirement.Non_Contributory_Checkbox__c = false;
  //   incRequirement.Waiver_of_Subrogation__c = null;
  //   incRequirement.Waiver_of_Subrogation_Checkbox__c = false;
  //   incRequirement.Additional_Endorsements__c = '';
  //   incRequirement.Loss_Payee_Checkbox__c = false;
  //   incRequirement.Loss_Payee__c = null;

  //   if (policyData.oneTimeEndorsements != null) {
  //     List<CertificialDataMappingWrapper.cls_oneTimeEndorsements> endorsements = (List<CertificialDataMappingWrapper.cls_oneTimeEndorsements>) policyData.oneTimeEndorsements;
  //     if (endorsements != null && !endorsements.isEmpty()) {
  //       for (
  //         CertificialDataMappingWrapper.cls_oneTimeEndorsements endorsement : endorsements
  //       ) {
  //         String endorsementName = endorsement.name;
  //         String fileURL = String.isNotBlank(endorsement.attachedDocumentPath) && endorsement.attachedDocumentPath.length() > 255 
  //         ? endorsement.attachedDocumentPath.substring(0, 254) 
  //         : endorsement.attachedDocumentPath;
          
  //         if (
  //           endorsementName.equalsIgnoreCase('Additional Insured') &&
  //           endorsement.applied == true
  //         ) {
  //           incRequirement.Additional_Insured__c = fileURL;
  //           incRequirement.Additional_Insured_Checkbox__c = true;
  //         } else if (
  //           endorsementName.equalsIgnoreCase('Non-Contributory') &&
  //           endorsement.applied == true
  //         ) {
  //           incRequirement.Non_Contributory__c = fileURL;
  //           incRequirement.Non_Contributory_Checkbox__c = true;
  //         } else if (
  //           endorsementName.equalsIgnoreCase('Waiver of Subrogation') &&
  //           endorsement.applied == true
  //         ) {
  //           incRequirement.Waiver_of_Subrogation__c = fileURL;
  //           incRequirement.Waiver_of_Subrogation_Checkbox__c = true;
  //         } else if (
  //           endorsementName.equalsIgnoreCase('Loss Payee') &&
  //           endorsement.applied == true
  //         ) {
  //           incRequirement.Loss_Payee__c = fileURL;
  //           incRequirement.Loss_Payee_Checkbox__c = true;
  //         } else if (endorsement.applied == true) {
  //           incRequirement.Additional_Endorsements__c += endorsementName + ',';
  //         }
  //       }
  //     }
  //   }
  // }

  // New method to process endorsements based on oneTimeEndorsements and endorsementcomparision
  private static void processEndorsements(
    Insurance_Requirement__c incRequirement,
    CertificialDataMappingWrapper.cls_policies_data policyData
  ) {
    // Reset Additional_Endorsements field to ensure clean state for comma-separated values
    // incRequirement.Additional_Endorsements__c = '';

    // Step 1: Process oneTimeEndorsements to set checkbox fields and file URLs
    if (policyData.oneTimeEndorsements != null) {
      List<CertificialDataMappingWrapper.cls_oneTimeEndorsements> endorsements =
        (List<CertificialDataMappingWrapper.cls_oneTimeEndorsements>) policyData.oneTimeEndorsements;

      for (CertificialDataMappingWrapper.cls_oneTimeEndorsements endorsement : endorsements) {
        if (endorsement == null) continue;

        String endorsementName = endorsement.name;
        String fileURL = String.isNotBlank(endorsement.attachedDocumentPath) && endorsement.attachedDocumentPath.length() > 255
          ? endorsement.attachedDocumentPath.substring(0, 254)
          : endorsement.attachedDocumentPath;

        // Set checkbox to true if endorsement exists in JSON, regardless of applied field
        if (endorsementName.equalsIgnoreCase('Additional Insured')) {
          incRequirement.Additional_Insured__c = fileURL;
          incRequirement.Additional_Insured_Checkbox__c = true;
          incRequirement.Additional_Insured_Applied__c = endorsement.applied == true;
        } else if (endorsementName.equalsIgnoreCase('Non-Contributory')) {
          incRequirement.Non_Contributory__c = fileURL;
          incRequirement.Non_Contributory_Checkbox__c = true;
          incRequirement.Non_Contributory_Applied__c = endorsement.applied == true;
        } else if (endorsementName.equalsIgnoreCase('Waiver of Subrogation')) {
          incRequirement.Waiver_of_Subrogation__c = fileURL;
          incRequirement.Waiver_of_Subrogation_Checkbox__c = true;
          incRequirement.Waiver_of_Subrogation_Applied__c = endorsement.applied == true;
        } else if (endorsementName.equalsIgnoreCase('Loss Payee')) {
          incRequirement.Loss_Payee__c = fileURL;
          incRequirement.Loss_Payee_Checkbox__c = true;
          incRequirement.Loss_Payee_Applied__c = endorsement.applied == true;
        } 
      }
    }

    // Step 2: Process compliance status by matching endorsement_code between oneTimeEndorsements and endorsementcomparision
    if (policyData.iscomplianceissue != null && policyData.iscomplianceissue.endorsementcomparision != null && 
        policyData.oneTimeEndorsements != null) {
      
      // Create a map of endorsement_code to compliance status for quick lookup
      Map<String, Boolean> endorsementComplianceMap = new Map<String, Boolean>();
      
      for (CertificialDataMappingWrapper.cls_endorsementcomparision ec : policyData.iscomplianceissue.endorsementcomparision) {
        if (ec != null && ec.endorsement_code != null) {
          Boolean isCompliant = ec.endorsementIssue == 0; // 0 = compliant, 1 = non-compliant
          endorsementComplianceMap.put(String.valueOf(ec.endorsement_code), isCompliant);
        }
      }

      // Process each oneTimeEndorsement and match with endorsementcomparision by endorsement_code
      List<CertificialDataMappingWrapper.cls_oneTimeEndorsements> endorsements =
        (List<CertificialDataMappingWrapper.cls_oneTimeEndorsements>) policyData.oneTimeEndorsements;

      for (CertificialDataMappingWrapper.cls_oneTimeEndorsements endorsement : endorsements) {
        if (endorsement == null || endorsement.endorsement_code == null) continue;

        String endorsementCode = String.valueOf(endorsement.endorsement_code);
        Boolean compliance = endorsementComplianceMap.get(endorsementCode);
        
        if (compliance != null) {
          String endorsementName = endorsement.name;
          
          // Set compliance and non-compliance fields based on matching endorsement_code
          if (endorsementName.equalsIgnoreCase('Additional Insured')) {
            if (compliance) {
              incRequirement.Additional_Insured_Compliant__c = true;
              incRequirement.Additional_Insured_Non_Compliant__c = false;
            } else {
              incRequirement.Additional_Insured_Compliant__c = false;
              incRequirement.Additional_Insured_Non_Compliant__c = true;
            }
          } else if (endorsementName.equalsIgnoreCase('Non-Contributory')) {
            if (compliance) {
              incRequirement.Non_Contributory_Compliant__c = true;
              incRequirement.Non_Contributory_Non_Compliant__c = false;
            } else {
              incRequirement.Non_Contributory_Compliant__c = false;
              incRequirement.Non_Contributory_Non_Compliant__c = true;
            }
          } else if (endorsementName.equalsIgnoreCase('Waiver of Subrogation')) {
            if (compliance) {
              incRequirement.Waiver_of_Subrogation_Compliant__c = true;
              incRequirement.Waiver_of_Subrogation_Non_Compliant__c = false;
            } else {
              incRequirement.Waiver_of_Subrogation_Compliant__c = false;
              incRequirement.Waiver_of_Subrogation_Non_Compliant__c = true;
            }
          } else if (endorsementName.equalsIgnoreCase('Loss Payee')) {
            if (compliance) {
              incRequirement.Loss_Payee_Compliant__c = true;
              incRequirement.Loss_Payee_Non_Compliant__c = false;
            } else {
              incRequirement.Loss_Payee_Compliant__c = false;
              incRequirement.Loss_Payee_Non_Compliant__c = true;
            }
          }
        }
      }
    }
  }

  private static String removeSpecialCharacters(String str) {
    if (str != null) {
      str = str.replaceAll('[^a-zA-Z0-9]', '');
    }
    return str;
  }

  public static void updateStatusOnContact(
      Map<String, String> agentEmailVsName,
      String policyRequestId
  ) {
      // Get the Account Id
      Account acc = [
          SELECT Id
          FROM Account
          WHERE PolicyRequestId__c = :policyRequestId
          LIMIT 1
      ];
      String accountId = acc.Id;

      // Inactivate contacts not in response but active in SF
      List<AccountContactRelation> inActiveContacts = [
          SELECT Id, Contact.Email, IsActive
          FROM AccountContactRelation
          WHERE
              Contact.Email NOT IN :agentEmailVsName.keySet()
              AND Account.Id = :accountId
              AND Contact_Type__c = :Constants.INSURANCE_BROKER
              AND IsActive = TRUE
      ];

      for (AccountContactRelation acr : inActiveContacts) {
          acr.IsActive = false;
      }
      if (!inActiveContacts.isEmpty()) {
          update inActiveContacts;
      }

      // Handle existing active or inactive agents
      List<AccountContactRelation> activeAgentsToProcess = new List<AccountContactRelation>();

      List<AccountContactRelation> contactsList = [
          SELECT Id, Contact.Email, IsActive
          FROM AccountContactRelation
          WHERE
              Contact.Email IN :agentEmailVsName.keySet()
              AND Account.Id = :accountId
              AND Contact_Type__c = :Constants.INSURANCE_BROKER
      ];

      for (AccountContactRelation acr : contactsList) {
          agentEmailVsName.remove(acr.Contact.Email);
          if (!acr.IsActive) {
              acr.IsActive = true;
              activeAgentsToProcess.add(acr);
          }
      }

      // Create new Person Accounts for remaining brokers
      if (!agentEmailVsName.isEmpty()) {
          createPersonAccountsAndRelations(agentEmailVsName, accountId);
      }

      if (!activeAgentsToProcess.isEmpty()) {
          update activeAgentsToProcess;
      }

      // Complete timeline tracker for Insurance Agent Certificial Registration when agents are activated
      if ((!agentEmailVsName.isEmpty() || !activeAgentsToProcess.isEmpty()) && String.isNotBlank(accountId)) {
          TimelineTrackerController.completeTimelineTrackerByCode(accountId, TimelineTrackerConstants.INSURANCE_AGENT_CERTIFICIAL_REGISTRATION);
      }
      
  }

  /**
   * Private method to create Person Accounts for Insurance Brokers and establish AccountContactRelations
   * @param agentEmailVsName Map of agent emails to names
   * @param accountId The Account Id to associate the contacts with
   */
  private static void createPersonAccountsAndRelations(Map<String, String> agentEmailVsName, String accountId) {
      Id personAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
          .get('Insurance_Broker')
          .getRecordTypeId();

      Set<String> remainingEmails = agentEmailVsName.keySet();

      // Check for existing Person Accounts with matching emails
      Map<String, Account> existingPersonAccountsByEmail = new Map<String, Account>(
          [
              SELECT Id, PersonEmail
              FROM Account
              WHERE RecordTypeId = :personAccountRecordTypeId
              AND PersonEmail IN :remainingEmails
          ]
      );

      List<Account> newPersonAccounts = new List<Account>();

      // Create new Person Accounts for emails that don't exist
      for (String agentEmail : agentEmailVsName.keySet()) {
          if (existingPersonAccountsByEmail.containsKey(agentEmail)) {
              continue;
          }

          String fullName = agentEmailVsName.get(agentEmail);
          List<String> nameParts = fullName != null ? fullName.split(' ') : new List<String>();

          String firstName = '';
          String lastName = '';

          if (nameParts.size() == 1) {
              lastName = nameParts[0];
          } else if (nameParts.size() > 1) {
              firstName = nameParts[0];
              lastName = nameParts[nameParts.size() - 1];
          }

          Account personAccount = new Account();
          personAccount.RecordTypeId = personAccountRecordTypeId;
          personAccount.FirstName = firstName;
          personAccount.LastName = lastName;
          personAccount.Active__pc = true;
          personAccount.PersonEmail = agentEmail;

          newPersonAccounts.add(personAccount);
      }

      // Insert new Person Accounts and create AccountContactRelations
      if (!newPersonAccounts.isEmpty()) {
          insert newPersonAccounts;

          Set<Id> newPersonAccountIds = new Map<Id, Account>(newPersonAccounts).keySet();

          List<Account> insertedPersonAccounts = [
              SELECT Id, PersonContactId
              FROM Account
              WHERE Id IN :newPersonAccountIds
          ];

          List<AccountContactRelation> acrListForNew = new List<AccountContactRelation>();

          for (Account pa : insertedPersonAccounts) {
              if (pa.PersonContactId != null) {
                  AccountContactRelation newAcr = new AccountContactRelation();
                  newAcr.AccountId = accountId;
                  newAcr.ContactId = pa.PersonContactId;
                  newAcr.IsActive = true;
                  newAcr.Contact_Type__c = Constants.INSURANCE_BROKER;
                  acrListForNew.add(newAcr);
              }
          }

          if (!acrListForNew.isEmpty()) {
              insert acrListForNew;
          }
      }
  }



  private static void updateAccountComplianceSatus(String vendorId) {
    List<Insurance__c> insurances = [
      SELECT
        Id,
        Account__c,
        Account__r.Overall_Account_Compliance__c,
        ComplianceReview__c,Compliance_Status__c,
        (SELECT Status_To_Display__c, verificationStatus__c FROM Insurance_Requirements__r)
      FROM Insurance__c
      WHERE Account__c = :vendorId AND Policy_Request_Id__c != NULL
    ];

    List<Account> vendorsToUpdate = new List<Account>();
    for (Insurance__c inc : insurances) {
      // Boolean isCanceled = false;
      // Boolean isExpired = false;
      // Boolean isExpering = false;
      // Boolean isNonCompliant = false;
      // Boolean isCompliant = false;
      // Boolean isProcessing = false;
      // for (Insurance_Requirement__c ir : inc.Insurance_Requirements__r) {
      //   if (ir.verificationStatus__c == 'Removed') {
      //     continue;
      //   }
      //   if (ir.Status_To_Display__c == 'Canceled') {
      //     isCanceled = true;
      //   }
      //   if (ir.Status_To_Display__c == 'Expired') {
      //     isExpired = true;
      //   }
      //   if (ir.Status_To_Display__c == 'Processing') {
      //     isProcessing = true;
      //   }
      //   if (ir.Status_To_Display__c == 'Expiring') {
      //     isExpering = true;
      //   }
      //   if (ir.Status_To_Display__c == 'Non-Compliant') {
      //     isNonCompliant = true;
      //   }
      //   if (ir.Status_To_Display__c == 'Compliant') {
      //     isCompliant = true;
      //   }
      // }
      String overallStatus = '';
      // if (isCanceled) {
      //   overallStatus = 'Canceled';
      // } else if (isExpired) {
      //   overallStatus = 'Expired';
      // } else if (isProcessing) {
      //   overallStatus = 'Processing';
      // } else if (isNonCompliant) {
      //   overallStatus = 'Non-Compliant';
      // } else if (isExpering) {
      //   overallStatus = 'Expiring';
      // } else if (isCompliant) {
      //   overallStatus = 'Compliant';
      // }

      if(String.isBlank(overallStatus)) {
      overallStatus = inc.Compliance_Status__c;
      }

      if (
        String.isBlank(overallStatus) &&
        inc.Insurance_Requirements__r.isEmpty() &&
        inc.ComplianceReview__c == 'Pending'
      ) {
        overallStatus = 'Pending';
      }
      vendorsToUpdate.add(
        new Account(
          Id = inc.Account__c,
          Overall_Account_Compliance__c = overallStatus,
          Missing_Agent_Contact__c = !isPrimaryInsuranaceAgentPresent
        )
      );
    }
    update vendorsToUpdate;
  }
}