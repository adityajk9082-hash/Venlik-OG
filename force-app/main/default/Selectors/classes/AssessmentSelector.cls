public with sharing class AssessmentSelector implements API{
  public AssessmentSelector() {

  }
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('AssessmentSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{
      'Id',
      'Name',
      'Account__c',
      'Account__r.Name',
      'RecordType.Name',
      'RecordType.DeveloperName',
      'RecordTypeId',
      'Assessment_Completion_Date__c',
      'EMR_Rate__c',
      'Year_you_Started_Recording_Statistics__c',
      'OSHA_300A_Forms_for_Past_3_Years__c',
      'OSHA_300_Logs__c',
      'CreatedDate',
      'NCCI_Workers_Comp_Letter__c',
      'TRIR_Score__c',
      'Fatalities__c',
      'Documented_and_Signed_HSE_Policy__c',
      'Perform_Reviews_to_Make_Improvements__c',
      'Company_been_Prosecuted__c',
      'Risk_Management_Procedure_and_Register__c',
      'Reporting_Monthly_Safety_Statistics__c',
      'Documented_Implemented_Management_System__c',
      'OSHA_Citations_Present__c',
      'Utilize_Contract_Employees_Temp_Agencie__c',
      'Own_Rent_Borrow_or_Lease_Equipment__c',
      'Vendor_provide_professional_service__c',
      'Vendor_have_vehicles_used_for_work__c',
      'Vendor_transport_hazardous_material__c',
      'Vendor_use_any_aircraft_for_work__c',
      'Provide_Software_or_Access_Systems_Data__c',
      'Vendor_use_unmanned_aerial_vehicles__c',
      'Remove_Asbestos__c',
      'Deliver_Products_or_Goods__c',
      'Account__r.Vendor_Request__c',
      'Drilling_Downhole_Underground_Work__c',
      'Additional_Insured_Status__c',
      'Status__c',
      'Waiver_of_Subrogation__c',
      'Deliver_Products_or_Goods__c',
      'Work_With_Hazardous_Material__c',
      'Conflict_of_Interest__c',
      'Phone__c',
      'Summary_of_Investigation__c',
      'Status__c',
      'Source_of_Phone__c',
      'Date_Verified__c',
      'Investigator_Name__c',
      'Vendor_enter_job_sites__c',
      'Generates_an_issue_and_assigns_vendor_co__c',
      'If_yes_please_describe_your_affiliation__c',
      'list_who__c',
      'Comments__c',
      'Vendor_Corrective_Action__c',
      'Notes__c',
      'Date_of_Investigation__c',
      'Has_your_company_undergone_any_third_par__c',
      'Do_you_encrypt_data_at_rest_and_in_trans__c',
      'Describe_encryption_standards_used__c',
      'Do_you_enforce_multi_factor_authenticati__c',
      'What_access_control_framework_do_you_fo__c',
      'What_is_your_data_retention_policy__c',
      'Do_you_share_client_data_with_third_part__c',
      'Does_your_company_comply_with_the_follow__c',
      'Do_you_support_Single_Sign_On_SSO__c',
      'How_is_access_to_sensitive_data_monitore__c',
      'Where_is_your_data_stored__c',
      'Do_you_implement_regular_security_patche__c',
      'How_do_you_mitigate_DDoS_attacks_and_una__c',
      'Does_your_company_have_an_incident_res__c',
      'How_soon_do_you_notify_clients_of_a_dat__c',
      'Can_you_provide_your_last_penetration_t__c',
      'Do_you_have_cyber_insurance_coverage__c',
      'Title__c',
      'Investigation_Closed__c',
      'Investigation_Opened__c',
      'Business_Registration_Entity_Verificatio__c',
      'Permitting_and_Regulatory__c',
      'Professional_Liscences__c',
      'Transportation__c',
      'Ownership_and_Management_Structure__c',
      'What_types_of_data_does_your_service_ha__c',
      'All_third_parties_vetted_for_security__c',
      'Do_you_have_Data_Processing_Agreements__c',
      'Sanction_and_Watchlist_Screening__c',
      'Open_Source_Inquiries__c',
      'Credit_Worthiness__c',
      'Timeline_Tracker__c',
      'Financial_Statement_Review__c',
      'UnCategorized__c',
      'Due_Vendor_Corrective_Action__c',
      'Data_Protection_Access_Control__c',
      'Transportation_Verification__c',
      'Business_Registration_Description__c',
      'Credit_Worthiness_Description__c',
      'Data_Protection_Description__c',
      'Financial_Statement_Description__c',
      'Open_Source_Inquiries_Description__c',
      'Ownership_and_Management_Description__c',
      'Permitting_and_Regulatory_Description__c',
      'Professional_Licenses_Description__c',
      'Sanctions_and_Watchlist_Description__c',
      'Transportation_Description__c',
      'Uncategorized_Description__c',
      'Vendor_Corrective_Description__c',
      'Are_You_Subscribed_To_Veriforce__c',
      'Are_You_Enrolled_In_Open_Invoice__c',
      'What_Is_Your_Contractor_ID__c',
      'What_Is_Your_OI_Vendor_ID__c',
      'Involves_Powered_Trucks_Hot_Work_Heigh__c',
      'Fatalities_Value__c',
      'SSQ_Score__c',
      'SSQ_Score_Status__c',
      'EMR_Range_Status__c',
      'Fatalities_Range_Status__c',
      'TRIR_Range_Status__c',
      'OSHA_Inspection_Last3Years__c',

      'Training_Programs_Type__c',
      'Training_Frequency__c',
      'Training_Provider__c',
      'Training_Documentation_Method__c',
      'Supervisors_Hazard_Knowledge__c',
      'Hazard_Knowledge_Method__c',
      'Operator_Hazard_Procedures__c',
      'Job_Planning_Tool_Type__c',
      'Job_Hazard_Analysis_Performed__c',
      'Planning_Tool_Usage_Scope__c',
      'Crew_Involved_In_Planning__c',
      'Planning_Tool_In_Work_Area__c',
      'Hazard_Analysis_Maintained__c',
      'Safety_Meeting_Frequency__c',
      'Emergency_Hazard_Training_Method__c',
      'Safety_Meeting_Process__c',
      // 'Meeting_Documentation_Method__c',
      // 'Site_Safety_Communication__c',
      'Inspection_Frequency__c',
      'Inspection_Documentation_Method__c',
      'Inspection_Findings_Closure__c',
      'Short_Service_Identified__c',
      'Short_Service_Identification_Method__c',
      'Short_Service_Supervision__c',
      'Use_Subcontractors__c',
      'Subcontractor_Selection_Process__c',
      'Subcontractor_Compliance_Verification__c',
      'Signature_Of_Officer_Principal__c',
      'Signature_Date__c',
      'Print_Name__c',
      'Telephone_Number__c',
      'Signature_Address__c',
      'Signature_Title__c', 
      'Contractor_Name__c',
      'Safety_Statistics_Date__c',
      'EMR_Report_Year_1__c',
      'EMR_Report_Year_2__c', 
      'EMR_Report_Year_3__c',
      'Number_of_Fatalities_Year_1__c',
      'Number_of_Fatalities_Year_2__c',
      'Number_of_Fatalities_Year_3__c',
      'Lost_Restricted_Cases_Year_1__c',
      'Lost_Restricted_Cases_Year_2__c',  
      'Lost_Restricted_Cases_Year_3__c',
      'Lost_Workday_Cases_Year_1__c',
      'Lost_Workday_Cases_Year_2__c',
      'Lost_Workday_Cases_Year_3__c',
      'Number_Of_Lost_Workday_Year_1__c',
      'Number_Of_Lost_Workday_Year_2__c', 
      'Number_Of_Lost_Workday_Year_3__c',
      'Restricted_Workdays_For_Year_1__c',
      'Restricted_Workdays_For_Year_2__c',
      'Restricted_Workdays_For_Year_3__c',
      'Hours_Worked_For_Year_1__c',
      'Hours_Worked_For_Year_2__c', 
      'Hours_Worked_For_Year_3__c',
      'Recordable_Injuries_For_Year_1__c',
      'Recordable_Injuries_For_Year_2__c',
      'Recordable_Injuries_For_Year_3__c',
      'Lost_Time_Incident_Rate_Year_1__c',
      'Lost_Time_Incident_Rate_Year_2__c',
      'Lost_Time_Incident_Rate_Year_3__c',
      'Recordable_Incident_Rate_Year_1__c',
      'Recordable_Incident_Rate_Year_2__c',
      'Recordable_Incident_Rate_Year_3__c',
      'Information_Accuracy_Acknowledgement__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Assessments__c';
  }

  public List<Assessments__c> selectAssessmentByClientId(
    Set<Id> vendoIds,
    VenlinkDatabase.API db
  ) {
    if (vendoIds.isEmpty()) {
      return new List<Assessments__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendoIds });
  }

  public List<Assessments__c> selectByIds(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids.isEmpty()) {
      return new List<Assessments__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0 ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ ids });
  }

  public List<Assessments__c> getByVendorAndActiveAssessmentType(
    Set<Id> vendoIds,
    Set<String> AssessmentType,
    VenlinkDatabase.API db
  ) {
    if (vendoIds.isEmpty()) {
      return new List<Assessments__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Account__c IN :p0 AND RecordType.Name IN :p1' ,
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ vendoIds , AssessmentType });
  }

  public List<Assessments__c> selectByTimelineTrackerIds(Set<Id> trackerIds, VenlinkDatabase.API db) {
    if (trackerIds.isEmpty()) {
      return new List<Assessments__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Timeline_Tracker__c IN :p0 ORDER BY CreatedDate DESC',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ trackerIds });
  }
  public List<Assessments__c> getByVendorWithFixedAssessmentTypes(
    Set<Id> vendorIds,
    VenlinkDatabase.API db
) {
    if (vendorIds == null || vendorIds.isEmpty()) {
        return new List<Assessments__c>();
    }

    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Account__c IN :p0 ' +
        'AND RecordType.DeveloperName IN ' +
        '(\'Health_and_Safety\', \'Cyber_Security\', \'Risk\')',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(
        query,
        new List<Object>{ vendorIds }
    );
}


  public interface API {
    List<Assessments__c> selectByIds(Set<Id> ids, VenlinkDatabase.API db);
    List<Assessments__c> getByVendorWithFixedAssessmentTypes(
      Set<Id> vendorIds,
      VenlinkDatabase.API db
    );
    List<Assessments__c> selectAssessmentByClientId(
      Set<Id> vendoIds,
      VenlinkDatabase.API db
    );
    List<Assessments__c> getByVendorAndActiveAssessmentType(
      Set<Id> vendoIds,
      Set<String> AssessmentType,
      VenlinkDatabase.API db
    );
    List<Assessments__c> selectByTimelineTrackerIds(Set<Id> trackerIds, VenlinkDatabase.API db);
  }
}