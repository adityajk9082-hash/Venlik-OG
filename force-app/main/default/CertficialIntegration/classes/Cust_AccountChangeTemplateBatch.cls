// Apex class to handle batch processing for changing templates in Certificial integration
global class Cust_AccountChangeTemplateBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful {

  // Lists to store CSV rows
  List<String> successRows = new List<String>{'AccountId,Status,Message'};
  List<String> errorRows = new List<String>{'AccountId,Status,Message'};
  List<String> reportRows = new List<String>{
    'AccountName,AccountId,TaxId,CertificialRequestId,CurrentTemplateName,NewTemplateName,PolicyRequestId,Vendor_transport_hazardous_material__c,Drilling_Downhole_Underground_Work__c,Utilize_Contract_Employees_Temp_Agencie__c,Vendor_provide_professional_service__c,Own_Rent_Borrow_or_Lease_Equipment__c,Vendor_use_any_aircraft_for_work__c,Vendor_use_unmanned_aerial_vehicles__c,Provide_Software_or_Access_Systems_Data__c,Remove_Asbestos__c,AdditionalPolicyTypes'
  };

  String clientAccountId;
  String accountId;

  global Cust_AccountChangeTemplateBatch(String clientAccountId, String accountId) {
      this.clientAccountId = clientAccountId;
      this.accountId = accountId;
  }

  global Database.QueryLocator start(Database.BatchableContext bc) {
      system.debug('Batch started processing for client account:----------- ' + clientAccountId + ' and account: ' + accountId);
      if (String.isNotBlank(accountId)) {
          return Database.getQueryLocator([
              SELECT Id, Name, Certificial_Request_Id__c, PolicyRequestId__c, Template_Name__c, Tax_ID_Number__c
              FROM Account
              WHERE Id = :accountId
              AND PolicyRequestId__c != null
          ]);
      } else {
          return Database.getQueryLocator([
              SELECT Id, Name, Certificial_Request_Id__c, PolicyRequestId__c, Template_Name__c, Tax_ID_Number__c
              FROM Account
              WHERE PolicyRequestId__c != null
              AND Client_Account__c = :clientAccountId
          ]);
      }
  }

  global void execute(Database.BatchableContext bc, List<Account> scope) {
      system.debug('-----Cust_AccountChangeTemplateBatch execute method called.');
      if (scope == null || scope.isEmpty()) {
          System.debug('No accounts found for processing.');
          return;
      }
      if (scope.size() > 1) {
          System.debug('Warning: More than one account found in scope. Only the first will be processed.');
      }
      Account acc = scope[0];
      String accountName = '';
      String jsonRequestBody = '';
      String accountId = acc.Id;
      String taxId = '';
      String certificialRequestId = '';
      String currentTemplateName = '';
      String newTemplateName = '';
      String policyRequestId = '';
      String vendorTransportHazardousMaterial = '';
      String drillingDownholeUndergroundWork = '';
      String utilizeContractEmployeesTempAgencie = '';
      String vendorProvideProfessionalService = '';
      String ownRentBorrowOrLeaseEquipment = '';
      String vendorUseAnyAircraftForWork = '';
      String vendorUseUnmannedAerialVehicles = '';
      String provideSoftwareOrAccessSystemsData = '';
      String removeAsbestos = '';
      String additionalPolicyTypesStr = '';
      Assessments__c riskAssessment;
      try {                
          if ( String.isNotBlank(accountId) || acc != null) {
              accountName = acc.Name;
              currentTemplateName = acc.Template_Name__c;
              taxId = acc.Tax_ID_Number__c;
              certificialRequestId = acc.Certificial_Request_Id__c;
              policyRequestId = acc.PolicyRequestId__c;
          }
          system.debug('----Processing account: ' + accountName + ' with ID: ' + accountId);
          if (String.isBlank(currentTemplateName)) {
              errorRows.add(accountId + ',Error,Current template name is blank');
          }
          // Use a helper class to get the new template name for the account
          Certificial_Enrollment_Template_Config__c certiTemplate = Cust_VendorEnrollHelper.getTemplateNameForVendorEnroll(accountId);
          newTemplateName = certiTemplate != null ? certiTemplate.Template_Name__c : '';
          system.debug('----New template name for account ' + accountName + ': ' + newTemplateName);
          if (String.isBlank(newTemplateName)) {
              errorRows.add(accountId + ',Error,New template name is blank');
          }
          // Get vendor assessment information
          VendorAssessmentResult vendorAssessment = getVendorAssessmentInfoByAccountId(accountId, certiTemplate);
          system.debug('----Vendor assessment retrieved for account ' + accountName + ': ' + JSON.serialize(vendorAssessment));

          // Assign values from vendorAssessment to local variables
          vendorTransportHazardousMaterial = vendorAssessment.vendorTransportHazardousMaterial;
          drillingDownholeUndergroundWork = vendorAssessment.drillingDownholeUndergroundWork;
          utilizeContractEmployeesTempAgencie = vendorAssessment.utilizeContractEmployeesTempAgencie;
          vendorProvideProfessionalService = vendorAssessment.vendorProvideProfessionalService;
          ownRentBorrowOrLeaseEquipment = vendorAssessment.ownRentBorrowOrLeaseEquipment;
          vendorUseAnyAircraftForWork = vendorAssessment.vendorUseAnyAircraftForWork;
          vendorUseUnmannedAerialVehicles = vendorAssessment.vendorUseUnmannedAerialVehicles;
          provideSoftwareOrAccessSystemsData = vendorAssessment.provideSoftwareOrAccessSystemsData;
          removeAsbestos = vendorAssessment.removeAsbestos;
          additionalPolicyTypesStr = vendorAssessment.additionalPolicyTypesStr;

        // Add row to reportRows
        reportRows.add(String.join(new List<String>{
            accountName,
            accountId,
            taxId,
            certificialRequestId,
            currentTemplateName,
            newTemplateName,
            policyRequestId,
            vendorTransportHazardousMaterial,
            drillingDownholeUndergroundWork,
            utilizeContractEmployeesTempAgencie,
            vendorProvideProfessionalService,
            ownRentBorrowOrLeaseEquipment,
            vendorUseAnyAircraftForWork,
            vendorUseUnmannedAerialVehicles,
            provideSoftwareOrAccessSystemsData,
            removeAsbestos,
            additionalPolicyTypesStr
        }, ','));
        successRows.add(accountId + ',Success, ');
      } catch (Exception e) {
          errorRows.add(acc.Id + ',Error,' + e.getMessage());
      }
  }

  global void finish(Database.BatchableContext bc) {
      System.debug('Cust_AccountChangeTemplateBatch finished processing.');
      String successCsv = String.join(successRows, '\n');
      String errorCsv = String.join(errorRows, '\n');
      System.debug('Success CSV:\n' + successCsv);
      System.debug('Error CSV:\n' + errorCsv);

      // Create ContentVersion records for success and error CSVs
      if (errorRows.size() > 1) {
          ContentVersion cv = new ContentVersion();
          cv.Title = 'ChangeTemplateBatch_Error_Report';
          cv.PathOnClient = 'ChangeTemplateBatch_Error_Report.csv';
          cv.VersionData = Blob.valueOf(errorCsv);
          insert cv;
      }
      if (successRows.size() > 1) {
          ContentVersion cv = new ContentVersion();
          cv.Title = 'ChangeTemplateBatch_Success_Report';
          cv.PathOnClient = 'ChangeTemplateBatch_Success_Report.csv';
          cv.VersionData = Blob.valueOf(successCsv);
          insert cv;
      }
      String reportCsv = String.join(reportRows, '\n');
      ContentVersion reportCv = new ContentVersion();
      reportCv.Title = 'ChangeTemplateBatch_Detail_Report';
      reportCv.PathOnClient = 'ChangeTemplateBatch_Detail_Report.csv';
      reportCv.VersionData = Blob.valueOf(reportCsv);
      insert reportCv;
  }

  public class VendorAssessmentResult {
    public String vendorTransportHazardousMaterial;
    public String drillingDownholeUndergroundWork;
    public String utilizeContractEmployeesTempAgencie;
    public String vendorProvideProfessionalService;
    public String ownRentBorrowOrLeaseEquipment;
    public String vendorUseAnyAircraftForWork;
    public String vendorUseUnmannedAerialVehicles;
    public String provideSoftwareOrAccessSystemsData;
    public String removeAsbestos;
    public String additionalPolicyTypesStr;
}

public static VendorAssessmentResult getVendorAssessmentInfoByAccountId(String accountId, Certificial_Enrollment_Template_Config__c certiTemplate) {
    VendorAssessmentResult result = new VendorAssessmentResult();
    system.debug('----Retrieving vendor assessment info for account ID: ' + accountId);

    // Get contracts
    List<Contract> contracts = ContractSelector.newInstance()
        .selectByAccountIdForApproved(
            new Set<Id>{ accountId },
            VenlinkDatabase.getWithoutSharingInstance()
        );
    if (contracts.isEmpty()) {
        system.debug('----No contracts found for account ID: ' + accountId);
        return result;
    }
    system.debug('----Contracts found for account ID: ' + accountId + ', count: ' + contracts.size());

    String agreementType = contracts[0].Vendor_Agreement_Type__c;
    String clientId = contracts[0].Account.Client_Account__c;

    // Get template configs
    List<Certificial_Enrollment_Template_Config__c> certificalConfigs = [
        SELECT
            Template_Name__c,
            Aggrement_Type__c,
            Sequence__c,
            Drilling_Downhole_Underground_Work__c,
            Transport_Hazardous_Materials__c,
            Utilize_Contract_Employees_Temp_Agencie__c,
            Assessment_Type__c,
            Allowed_Additional_Policy_Types__c,
            Is_Default__c	
        FROM Certificial_Enrollment_Template_Config__c
        WHERE
            Client__c = :clientId
            AND Aggrement_Type__c = :agreementType
            AND Is_Active__c = :true
    ];
    if (certificalConfigs.isEmpty()) {
        system.debug('----No Certificial configs found for account ID: ' + accountId);
        return result;
    }

    Set<String> uniqueAssessmentTypes = new Set<String>();
    uniqueAssessmentTypes.add('Risk');
    for (Certificial_Enrollment_Template_Config__c config : certificalConfigs) {
        if (config.Assessment_Type__c != null) {
            uniqueAssessmentTypes.add(config.Assessment_Type__c);
        }
    }

    List<Assessments__c> assessments = AssessmentSelector.newInstance()
        .getByVendorAndActiveAssessmentType(
            new Set<Id>{ accountId },
            uniqueAssessmentTypes,
            VenlinkDatabase.getWithoutSharingInstance()
        );

    Assessments__c riskAssessment;
    if (!assessments.isEmpty()) {
        for (Assessments__c assessment : assessments) {
            if (assessment.RecordType.Name == 'Risk') {
                riskAssessment = assessment;
            }
        }
        result.vendorTransportHazardousMaterial = String.valueOf(assessments[0].Vendor_transport_hazardous_material__c);
        result.drillingDownholeUndergroundWork = String.valueOf(assessments[0].Drilling_Downhole_Underground_Work__c);
        result.utilizeContractEmployeesTempAgencie = String.valueOf(assessments[0].Utilize_Contract_Employees_Temp_Agencie__c);
        result.vendorProvideProfessionalService = String.valueOf(assessments[0].Vendor_provide_professional_service__c);
        result.ownRentBorrowOrLeaseEquipment = String.valueOf(assessments[0].Own_Rent_Borrow_or_Lease_Equipment__c);
        result.vendorUseAnyAircraftForWork = String.valueOf(assessments[0].Vendor_use_any_aircraft_for_work__c);
        result.vendorUseUnmannedAerialVehicles = String.valueOf(assessments[0].Vendor_use_unmanned_aerial_vehicles__c);
        result.provideSoftwareOrAccessSystemsData = String.valueOf(assessments[0].Provide_Software_or_Access_Systems_Data__c);
        result.removeAsbestos = String.valueOf(assessments[0].Remove_Asbestos__c);
    }

    // Policy mapping
    List<Certificial_Policy_Requirement_Mapping__mdt> policyReMapping = [
        SELECT Policy_Code__c, Policy_Name__c
        FROM Certificial_Policy_Requirement_Mapping__mdt
    ];
    Map<String, String> policyNameMap = new Map<String, String>();
    for (Certificial_Policy_Requirement_Mapping__mdt p : policyReMapping) {
        policyNameMap.put(p.Policy_Name__c, p.Policy_Code__c);
    }
    system.debug('----Policy mapping retrieved: ' + JSON.serialize(policyNameMap));

    List<String> additionalPolicyTypes = new List<String>();
    if (riskAssessment != null && certiTemplate != null && certiTemplate.Allowed_Additional_Policy_Types__c != null) {
        Set<String> allowedPolicyTypes = new Set<String>(certiTemplate.Allowed_Additional_Policy_Types__c.split(';'));
        if (riskAssessment.Vendor_provide_professional_service__c == 'Yes' && allowedPolicyTypes.contains('Professional Liability')) {
            additionalPolicyTypes.add('Professional Liability');
        }
        if (riskAssessment.Own_Rent_Borrow_or_Lease_Equipment__c == 'Yes' && allowedPolicyTypes.contains('Contractors Equipment Liability')) {
            additionalPolicyTypes.add('Contractors Equipment Liability');
        }
        if (riskAssessment.Vendor_use_any_aircraft_for_work__c == 'Yes' && allowedPolicyTypes.contains('Aircraft Liability')) {
            additionalPolicyTypes.add('Aircraft Liability');
        }
        if (riskAssessment.Vendor_use_unmanned_aerial_vehicles__c == 'Yes' && allowedPolicyTypes.contains('UAV/Drone Liability')) {
            additionalPolicyTypes.add('UAV/Drone Liability');
        }
        if (riskAssessment.Provide_Software_or_Access_Systems_Data__c == 'Yes' && allowedPolicyTypes.contains('Cyber')) {
            additionalPolicyTypes.add('Cyber');
        }
        if (riskAssessment.Remove_Asbestos__c == 'Yes' && allowedPolicyTypes.contains('Asbestos Liability')) {
            additionalPolicyTypes.add('Asbestos Liability');
        }
        if (riskAssessment.Drilling_Downhole_Underground_Work__c == 'Yes' && allowedPolicyTypes.contains('Pollution Liability')) {
            additionalPolicyTypes.add('Pollution Liability');
        }
    }
    result.additionalPolicyTypesStr = additionalPolicyTypes.isEmpty() ? '' : String.join(additionalPolicyTypes, ';');
    system.debug('----Additional policy types for account ID ' + accountId + ': ' + result.additionalPolicyTypesStr);
    system.debug('----Vendor assessment result for account ID ' + accountId + ': ' + JSON.serialize(result));
    return result;
  }
}