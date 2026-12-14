/**
 * @description       : Veriforce API Integration Service Implementation
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 10-07-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VeriforceAPIIntegrationServiceImpl implements VeriforceAPIIntegrationService.API {
  public static final String VENDOR_DETAILS_SYNC_URL = '/services/formentera/vendorDetailsSync';
  public static final String ADDRESSES_SYNC_URL = '/services/formentera/addressesSync';
  public static final String CONTACTS_SYNC_URL = '/services/formentera/contactsSync';
  public static final String LOCATIONS_SYNC_URL = '/services/formentera/locationsSync';
  public static final String HEALTH_SAFETY_SYNC_URL = '/services/formentera/trirSync'; // Now handles Health & Safety assessments: TRIR, EMR, SSQ, Fatalities
  public static final String INSURANCES_SYNC_URL = '/services/formentera/insuranceSync';
  public static final String AGREEMENTS_SYNC_URL = '/services/formentera/agreementsSync';
  public static final String INCIDENT_STATISTICS_STATUS_SYNC_URL = '/services/formentera/incidentStatisticsSync';
  public static final String EMPLOYEE_COUNT_SYNC_URL = '/services/formentera/employeeCountSync';
  public static final String OVERALL_RANKING_SYNC_URL = '/services/formentera/overallRankingSync';
  public static final String PRODUCT_SERVICES_SYNC_URL = '/services/formentera/productServicesSync';
  public static final String INSURANCE_DOCUMENTS_SYNC_URL = '/services/formentera/insuranceDocumentsSync';
  public static final String TAX_DOCUMENTS_SYNC_URL = '/services/formentera/taxDocumentsSync';
  public static final String OSHA_LOGS_DOCUMENTS_SYNC_URL = '/services/formentera/oshaLogsDocumentsSync';
  public static final String CONTRACTOR_DATA_SYNC_URL = '/services/formentera/contractorDataSync';


  public string getVeriforceVendorDetails(String formenteraId) {  
    // System.debug('formenteraId---VeriforceAPIIntegrationServiceImpl--: ' + formenteraId);
    // System.debug('Vendor Details Sync URL: ' + VENDOR_DETAILS_SYNC_URL);
    try {
      // Build request body as JSON with formenteraId
      String requestBody = JSON.serialize(new Map<String, Object>{ 'formenteraId' => formenteraId });
      // System.debug('Vendor Details Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(VENDOR_DETAILS_SYNC_URL, requestBody);
      // System.debug('Response from Vendor Details Sync: ' + response);
      
      // Validate response is not null or empty
      if (String.isBlank(response)) {
        // System.debug('WARNING: Vendor details sync returned empty response');
        throw new VeriforceAPIException('Vendor details sync returned empty response');
      }
      
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncVendorDetails: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync vendor details: ' + e.getMessage());
    }
  }
 
  public String syncAddresses(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Addresses Sync URL: ' + ADDRESSES_SYNC_URL);
    try {
      // Build request body as JSON with contractorId
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Addresses Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(ADDRESSES_SYNC_URL, requestBody);
      // System.debug('Response from Addresses Sync: ' + response);
      
      // Validate response is not null or empty
      if (String.isBlank(response)) {
        // System.debug('WARNING: Addresses sync returned empty response');
        throw new VeriforceAPIException('Addresses sync returned empty response');
      }
      
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncAddresses: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync addresses: ' + e.getMessage());
    }
  }

  public String syncContacts(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Contacts Sync URL: ' + CONTACTS_SYNC_URL);
    try {
      // Build request body as JSON with contractorId
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Contacts Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(CONTACTS_SYNC_URL, requestBody);
      // System.debug('Response from Contacts Sync: ' + response);
      
      // Validate response is not null or empty
      if (String.isBlank(response)) {
        // System.debug('WARNING: Contacts sync returned empty response');
        throw new VeriforceAPIException('Contacts sync returned empty response');
      }
      
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncContacts: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync contacts: ' + e.getMessage());
    }
  }

  public String syncLocations(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Locations Sync URL: ' + LOCATIONS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Locations Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(LOCATIONS_SYNC_URL, requestBody);
      // System.debug('Response from Locations Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Locations sync returned empty response');
        throw new VeriforceAPIException('Locations sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncLocations: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync locations: ' + e.getMessage());
    }
  }

  public String syncTaxDocuments(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Tax Documents Sync URL: ' + TAX_DOCUMENTS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Tax Documents Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(TAX_DOCUMENTS_SYNC_URL, requestBody);
      // System.debug('Response from Tax Documents Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Tax Documents sync returned empty response');
        throw new VeriforceAPIException('Tax Documents sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncTaxDocuments: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Tax Documents: ' + e.getMessage());
    }
  }

  public String syncOshaLogsDocuments(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('OSHA Logs Documents Sync URL: ' + OSHA_LOGS_DOCUMENTS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('OSHA Logs Documents Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(OSHA_LOGS_DOCUMENTS_SYNC_URL, requestBody);
      // System.debug('Response from OSHA Logs Documents Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: OSHA Logs Documents sync returned empty response');
        throw new VeriforceAPIException('OSHA Logs Documents sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncOshaLogsDocuments: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync OSHA Logs Documents: ' + e.getMessage());
    }
  }

  public String syncHealthSafety(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Health & Safety Sync URL: ' + HEALTH_SAFETY_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Health & Safety Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(HEALTH_SAFETY_SYNC_URL, requestBody);
      // System.debug('Response from Health & Safety Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Health & Safety sync returned empty response');
        throw new VeriforceAPIException('Health & Safety sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncHealthSafety: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Health & Safety data: ' + e.getMessage());
    }
  }

  public String syncInsurances(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Insurances Sync URL: ' + INSURANCES_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Insurances Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(INSURANCES_SYNC_URL, requestBody);
      // System.debug('Response from Insurances Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Insurances sync returned empty response');
        throw new VeriforceAPIException('Insurances sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncInsurances: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Insurances: ' + e.getMessage());
    }
  }

  public String syncAgreements(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Agreements Sync URL: ' + AGREEMENTS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Agreements Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(AGREEMENTS_SYNC_URL, requestBody);
      // System.debug('Response from Agreements Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Agreements sync returned empty response');
        throw new VeriforceAPIException('Agreements sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncAgreements: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Agreements: ' + e.getMessage());
    }
  }

  public String syncIncidentStatisticsStatus(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Incident Statistics Status Sync URL: ' + INCIDENT_STATISTICS_STATUS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Incident Statistics Status Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(INCIDENT_STATISTICS_STATUS_SYNC_URL, requestBody);
      // System.debug('Response from Incident Statistics Status Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Incident Statistics Status sync returned empty response');
        throw new VeriforceAPIException('Incident Statistics Status sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncIncidentStatisticsStatus: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Incident Statistics Status: ' + e.getMessage());
    }
  }

  public String syncEmployeeCount(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Employee Count Sync URL: ' + EMPLOYEE_COUNT_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Employee Count Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(EMPLOYEE_COUNT_SYNC_URL, requestBody);
      // System.debug('Response from Employee Count Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Employee Count sync returned empty response');
        throw new VeriforceAPIException('Employee Count sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncEmployeeCount: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Employee Count: ' + e.getMessage());
    }
  }

  public String syncOverallRanking(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Overall Ranking Sync URL: ' + OVERALL_RANKING_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Overall Ranking Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(OVERALL_RANKING_SYNC_URL, requestBody);
      // System.debug('Response from Overall Ranking Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Overall Ranking sync returned empty response');
        throw new VeriforceAPIException('Overall Ranking sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncOverallRanking: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Overall Ranking: ' + e.getMessage());
    }
  }

  public String syncProductServices(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Product Services Sync URL: ' + PRODUCT_SERVICES_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Product Services Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(PRODUCT_SERVICES_SYNC_URL, requestBody);
      // System.debug('Response from Product Services Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Product Services sync returned empty response');
        throw new VeriforceAPIException('Product Services sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncProductServices: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Product Services: ' + e.getMessage());
    }
  }

  public String syncInsuranceDocuments(String contractorId) {
    // System.debug('contractorId---VeriforceAPIIntegrationServiceImpl--: ' + contractorId);
    // System.debug('Insurance Documents Sync URL: ' + INSURANCE_DOCUMENTS_SYNC_URL);
    try {
      String requestBody = JSON.serialize(new Map<String, Object>{ 'contractorId' => contractorId });
      // System.debug('Insurance Documents Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(INSURANCE_DOCUMENTS_SYNC_URL, requestBody);
      // System.debug('Response from Insurance Documents Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Insurance Documents sync returned empty response');
        throw new VeriforceAPIException('Insurance Documents sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncInsuranceDocuments: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Insurance Documents: ' + e.getMessage());
    }
  }

  public String syncContractorData() {
    // System.debug('Contractor Data Sync URL: ' + CONTRACTOR_DATA_SYNC_URL);
    try {
      // Lambda doesn't need parameters - it queries Salesforce directly for accounts with Veriforce_Company_ID__c
      String requestBody = '{}';
      // System.debug('Contractor Data Sync Request Body: ' + requestBody);
      String response = AWSAPIService.postAPICall(CONTRACTOR_DATA_SYNC_URL, requestBody);
      // System.debug('Response from Contractor Data Sync: ' + response);
      if (String.isBlank(response)) {
        // System.debug('WARNING: Contractor Data sync returned empty response');
        throw new VeriforceAPIException('Contractor Data sync returned empty response');
      }
      return response;
    } catch (Exception e) {
      // System.debug('Error in syncContractorData: ' + e.getMessage());
      throw new VeriforceAPIException('Failed to sync Contractor Data: ' + e.getMessage());
    }
  }

  public class VeriforceAPIException extends Exception {
    // Custom exception for Veriforce API related errors
  }
}