/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class InsuranceRequirementSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('InsuranceRequirementSelector')
          .newInstance();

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
      'policyType__c',
      'policyNumber__c',
      'Certificate_of_Insurance__r.Name',
      'Loss_Payee_Compliant__c',
      'insurerName__c',
      'policyType__c',
      'Policy_Number__c',
      'lastVerificationDate__c',
      'Policy_Verification_Status__c',
      'Status_To_Display__c',
      'insurerNaic__c',
      'AM_Best_Rating__c',
      'financialSizeCategoryAlpha__c',
      'Effective_Date__c',
      'Any_Auto__c',
      'Hired_Autos_Only__c',
      'Non_Owned_Autos_Only__c',
      'Owned_Autos_Only__c',
      'Scheduled_Autos__c',
      'MCS_90__c',
      'Location__c',
      'Policy__c',
      'Project__c',
      'Certificate_of_Insurance__c',
      'Certificate_of_Insurance__r.Account__c',
      'Additional_Insured_Checkbox__c',
      'Waiver_of_Subrogation_Checkbox__c',
      'Non_Contributory_Checkbox__c',
      'Loss_Payee_Checkbox__c',
      'policyNumber__c',
      'Scheduled_Autos__c',
      'RecordType.Name',
      'effectiveTo__c',
      'effectiveFrom__c',
      'Claims_Made__c',
      'Occurrence__c',
      'Per_Statute__c',
      'Stop_Gap__c',
      'Deductible__c',
      'Certificial_policy_Id__c',
      'policyTypeId__c',
      'Certificate_of_Insurance__r.Policy_Request_Id__c',
      'Agent_Email__c',
      'Agent_Id__c',
      'Agent_Name__c',
      'companyRating__c',
      'Waiver_of_Subrogation__c',
      'Non_Contributory__c',
      'Additional_Insured__c',
      'Loss_Payee__c',
      'Agency_Name__c',
      'Agent_Phone__c',
      'Agency_Logo__c',
      'verificationStatus__c',
      'SharedId__c',
      'Project_Id__c',
      'requestId__c',
      'Additional_Insured_Compliant__c',
      'Non_Contributory_Compliant__c',
      'Waiver_of_Subrogation_Compliant__c',
      'Loss_Payee_Compliant__c',
      'Additional_Insured_Non_Compliant__c',
      'Non_Contributory_Non_Compliant__c',
      'Waiver_of_Subrogation_Non_Compliant__c',
      'Loss_Payee_Non_Compliant__c',
      'Additional_Insured_Applied__c',
      'Non_Contributory_Applied__c',
      'Waiver_of_Subrogation_Applied__c',
      'Loss_Payee_Applied__c',
      'Expiration_Date__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Insurance_Requirement__c';
  }

  public List<Insurance_Requirement__c> selectById(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<Insurance_Requirement__c>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Insurance_Requirement__c> selectByVendorId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Insurance_Requirement__c>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Certificate_of_Insurance__r.Account__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Insurance_Requirement__c> selectByCertificateOfInsuranceId(
    Set<Id> certificateIds,
    VenlinkDatabase.API db
  ) {
    if (certificateIds == null || certificateIds.isEmpty()) {
      return new List<Insurance_Requirement__c>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE Certificate_of_Insurance__c IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, certificateIds);
  }

  public interface API {
    List<Insurance_Requirement__c> selectById(
      Set<Id> ids,
      VenlinkDatabase.API db
    );
    List<Insurance_Requirement__c> selectByVendorId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<Insurance_Requirement__c> selectByCertificateOfInsuranceId(
      Set<Id> certificateIds,
      VenlinkDatabase.API db
    );
  }
}
