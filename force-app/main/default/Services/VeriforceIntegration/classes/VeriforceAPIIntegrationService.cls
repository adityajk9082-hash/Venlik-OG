/**
 * @description       : Veriforce API Integration Service
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 10-07-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VeriforceAPIIntegrationService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('VeriforceAPIIntegrationServiceImpl')
          .newInstance();
      }
      return Instance;
    }
    set;
  }

  private static API getService() {
    return Instance;
  }

  public static string getVeriforceVendorDetails(String formenteraId) {
    return getService().getVeriforceVendorDetails(formenteraId);
  }

  public static String syncAddresses(String contractorId) {
    return getService().syncAddresses(contractorId);
  }

  public static String syncContacts(String contractorId) {
    return getService().syncContacts(contractorId);
  }

  public static String syncLocations(String contractorId) {
    return getService().syncLocations(contractorId);
  }

  public static String syncHealthSafety(String contractorId) {
    return getService().syncHealthSafety(contractorId);
  }

  public static String syncTaxDocuments(String contractorId) {
    return getService().syncTaxDocuments(contractorId);
  }

  public static String syncInsurances(String contractorId) {
    return getService().syncInsurances(contractorId);
  }

  public static String syncAgreements(String contractorId) {
    return getService().syncAgreements(contractorId);
  }

  public static String syncIncidentStatisticsStatus(String contractorId) {
    return getService().syncIncidentStatisticsStatus(contractorId);
  }

  public static String syncEmployeeCount(String contractorId) {
    return getService().syncEmployeeCount(contractorId);
  }

  public static String syncOshaLogsDocuments(String contractorId) {
    return getService().syncOshaLogsDocuments(contractorId);
  }

  public static String syncOverallRanking(String contractorId) {
    return getService().syncOverallRanking(contractorId);
  }

  public static String syncProductServices(String contractorId) {
    return getService().syncProductServices(contractorId);
  }

  public static String syncInsuranceDocuments(String contractorId) {
    return getService().syncInsuranceDocuments(contractorId);
  }

  public static String syncContractorData() {
    return getService().syncContractorData();
  }

  public interface API {
    string getVeriforceVendorDetails(String formenteraId);
    String syncAddresses(String contractorId);
    String syncContacts(String contractorId);
    String syncLocations(String contractorId);
    String syncHealthSafety(String contractorId); // Consolidated Health & Safety assessments sync
    String syncIncidentStatisticsStatus(String contractorId); // Separate Incident Statistics sync
    String syncInsurances(String contractorId);
    String syncAgreements(String contractorId);
    String syncOshaLogsDocuments(String contractorId);
    String syncTaxDocuments(String contractorId);
    String syncEmployeeCount(String contractorId);
    String syncOverallRanking(String contractorId);
    String syncProductServices(String contractorId);
    String syncInsuranceDocuments(String contractorId);
    String syncContractorData();
  }
}