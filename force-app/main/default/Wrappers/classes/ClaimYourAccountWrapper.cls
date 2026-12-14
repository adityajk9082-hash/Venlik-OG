public with sharing class ClaimYourAccountWrapper {
  public ClaimAccountData vendor_account { get; set; }
  public ParentAccountData parent_account { get; set; }

    public class ClaimAccountData {
        // public String id { get; set; }
        public String account_name { get; set; }
        public String account_status { get; set; }
        public String compliance_status { get; set; }
        public Integer current_step { get; set; }
        public String legal_entity_name { get; set; }
        //public String non_compliant_reason { get; set; }
        public String overall_account_compliance { get; set; }
        public String registration_status { get; set; }
        public String request_status { get; set; }
        public String slug { get; set; }
        public String vendor_account_number { get; set; }
        public String vendor_type { get; set; }
        public String salesforce_account_id { get; set; }
        public String website { get; set; }
        public String vendor_request_id { get; set; }

        public String vendor_user_type { get; set; }
        public String client_user_id { get; set; }
        // public Boolean coi_annual_validation { get; set; }

        public String vendor_user_id { get; set; }
        public String role { get; set; }
        public String parent_vendor_account_id { get; set; }
        public String domain_name { get; set; }
        public String created_at { get; set; }
        public String updated_at { get; set; }
        public List<AddressData> addresses { get; set; }
        public List<ContactData> contacts { get; set; }
        public List<DocumentData> documents { get; set; }
        public PaymentInfoData payment_info { get; set; }
        public TaxInfoData tax_info { get; set; }
        public List<AssessmentData> assessments { get; set; }
        public List<AgreementData> agreements { get; set; }
        public List<InsuranceData> insurances { get; set; }
        public List<ServiceData> services { get; set; }
        public List<LocationData> locations { get; set; }
        public String salesforce_account_status { get; set; }
    }
    public class ParentAccountData {
        public String account_name { get; set; }
        public String website { get; set; }
    }

    public class AddressData {
        // public String id { get; set; }
        public String addressable_type { get; set; }
        public String addressable_id { get; set; }
        public String country { get; set; }
        public String street { get; set; }
        public String city { get; set; }
        public String state { get; set; }
        public String building { get; set; }
        public String zip { get; set; }
        public String address_type { get; set; }
        public String created_at { get; set; }
        public String updated_at { get; set; }
    }

    public class ContactData {
        // public String id { get; set; }
        public Boolean active { get; set; }
        // public String contactable_type { get; set; }
        // public String contactable_id { get; set; }
        public String first_name { get; set; }
        public String last_name { get; set; }
        public String phone { get; set; }
        public String email { get; set; }
        public String title { get; set; }
        public String contact_type { get; set; }
        public String salesforce_contact_id { get; set; }
        public String vendor_user_id { get; set; }
        // public String created_at { get; set; }
        // public String updated_at { get; set; }
    }

    public class DocumentData {
        //public String id { get; set; }
        public String document_type { get; set; }
        public String expiration_date { get; set; }
        public String document_url { get; set; }
        public String file_name { get; set; }
        public Integer file_size { get; set; }
        public String review_status { get; set; }
        public String salesforce_document_id { get; set; }
        public String salesforce_parent_id { get; set; }
    }

    public class PaymentInfoData {
        // public String id { get; set; }
        public String account_type { get; set; }
        public String ach_authorization_form { get; set; }
        public String bank_name { get; set; }
        public String banking_account_number { get; set; }
        public String early_pay_term { get; set; }
        public Decimal early_pay_discount { get; set; }
        public String factored_account_form { get; set; }
        public String oi_supplier_name { get; set; }
        public String payment_type { get; set; }
        public String payment_term { get; set; }
        public String routing_number { get; set; }
    }

    public class TaxInfoData {
        // public String id { get; set; }
        public Boolean irs_verification { get; set; }
        public String irs_verification_form { get; set; }
        public String llc_classification { get; set; }
        public String other_tax_classification { get; set; }
        //public Boolean override { get; set; }
        public String tax_classification { get; set; }
        public String tax_id_number { get; set; }
        public String tax_id_type { get; set; }
        public String w9_file { get; set; }
        public Date  w9_signature_date { get; set; }
        public Boolean w_9 { get; set; }
        public Boolean w_8 { get; set; }
    }

    public class AssessmentData {
        public String assessment_type { get; set; }
        public String completion_date { get; set; }
        public String name { get; set; }
        public String salesforce_assessment_id { get; set; }

        // Rename without __c
        public String vendor_enter_job_sites { get; set; }
        public String vendor_provide_professional_service { get; set; }
        public String vendor_have_vehicles_used_for_work { get; set; }
        public String work_with_hazardous_material { get; set; }
        public String utilize_contract_employees_temp_agencie { get; set; }
        public String own_rent_borrow_or_lease_equipment { get; set; }
        public String provide_software_or_access_systems_data { get; set; }
        public String remove_asbestos { get; set; }
        public String vendor_transport_hazardous_material { get; set; }
        public String vendor_use_any_aircraft_for_work { get; set; }
        public String vendor_use_unmanned_aerial_vehicles { get; set; }
        public String drilling_downhole_underground_work { get; set; }
        public String additional_insured_status { get; set; }
        public String waiver_of_subrogation { get; set; }
        public String conflict_of_interest { get; set; }
        public String list_who { get; set; }
        public String deliver_products_or_goods { get; set; }
        public String subscribedToVeriforce { get; set; }
        public String enrolledInOpenInvoice { get; set; }
        public String oiVendorId { get; set; }
        public String contractorId { get; set; }
        public String involvesPoweredTrucksHotWorkHeigh { get; set;}
    }

    public class AgreementData {
        public String id { get; set; }
        public String status { get; set; }
        //public String vendor_agreement_type__c { get; set; }
        public String special_terms { get; set; }
        public String description { get; set; }
        public Integer contract_term { get; set; }
        public Integer owner_expiration_notice { get; set; }
        public String start_date { get; set; }
        public String end_date { get; set; }
    }

    public class InsuranceData {
        public String id { get; set; }
        public String policy_type { get; set; }
        public String policy_number { get; set; }
        public String last_modified_date { get; set; }
        public String status_to_display { get; set; }
        public String insurer_name { get; set; }
        public String insurer_naic { get; set; }
        public String am_best_rating { get; set; }
        public String financial_size_category_alpha { get; set; }
        public String effective_from { get; set; }
        public String effective_to { get; set; }
        public Boolean any_auto { get; set; }
        public Boolean hired_autos_only { get; set; }
        public Boolean non_owned_autos_only { get; set; }
        public Boolean owned_autos_only { get; set; }
        public Boolean scheduled_autos { get; set; }
        public Boolean mcs_90 { get; set; }
    }

    public class LocationData{
        public String id { get; set; }
        public String name { get; set; }
        public String location_name { get; set; }
        public String location_id { get; set; }
    }

    public class ServiceData {
      public String id { get; set; }
      public String name { get; set; }
      public String product_name { get; set; }
      public String product_category { get; set; }

    }

}