/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/
public with sharing class COIAssessmentWrapper {
  @AuraEnabled
  public String additionalInsuredStatus { get; set; }
  @AuraEnabled
  public String drillingDownholeUndergroundWork { get; set; }
  @AuraEnabled
  public String ownRentBorrowOrLeaseEquipment { get; set; }
  @AuraEnabled
  public String provideSoftwareOrAccessSystemsData { get; set; }
  @AuraEnabled
  public String removeAsbestos { get; set; }
  @AuraEnabled
  public String utilizeContractEmployeesTempAgencies { get; set; }
  @AuraEnabled
  public String vendorEnterJobSites { get; set; }
  @AuraEnabled
  public String vendorHaveVehiclesUsedForWork { get; set; }
  @AuraEnabled
  public String vendorProvideProfessionalService { get; set; }
  @AuraEnabled
  public String vendorTransportHazardousMaterial { get; set; }
  @AuraEnabled
  public String vendorUseAnyAircraftForWork { get; set; }
  @AuraEnabled
  public String waiverOfSubrogation { get; set; }
  @AuraEnabled
  public String workWithHazardousMaterial { get; set; }

  public COIAssessmentWrapper(Assessments__c assessments) {
    this.additionalInsuredStatus = assessments.Additional_Insured_Status__c;
    this.drillingDownholeUndergroundWork = assessments.Drilling_Downhole_Underground_Work__c;
    this.ownRentBorrowOrLeaseEquipment = assessments.Own_Rent_Borrow_or_Lease_Equipment__c;
    this.provideSoftwareOrAccessSystemsData = assessments.Provide_Software_or_Access_Systems_Data__c;
    this.removeAsbestos = assessments.Remove_Asbestos__c;
    this.utilizeContractEmployeesTempAgencies = assessments.Utilize_Contract_Employees_Temp_Agencie__c;
    this.vendorEnterJobSites = assessments.Vendor_enter_job_sites__c;
    this.vendorHaveVehiclesUsedForWork = assessments.Vendor_have_vehicles_used_for_work__c;
    this.vendorProvideProfessionalService = assessments.Vendor_provide_professional_service__c;
    this.vendorTransportHazardousMaterial = assessments.Vendor_transport_hazardous_material__c;
    this.vendorUseAnyAircraftForWork = assessments.Vendor_use_any_aircraft_for_work__c;
    this.waiverOfSubrogation = assessments.Waiver_of_Subrogation__c;
    this.workWithHazardousMaterial = assessments.Work_With_Hazardous_Material__c;
  }
}
