/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class ContractSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('ContractSelector').newInstance();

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
      'Account.Name',
      'Account.Account_Status__c',
      'Agreement_Types__c',
      'Account.CreatedDate',
      'Client_Signed_By__c',
      'Client_Signed_By__r.Name',
      'CompanySignedId',
      'Client_Signed_By__r.Title',
      'Client_Signed_Date__c',
      'CustomerSignedId',
      'CustomerSigned.Name',
      'CustomerSignedDate',
      'CustomerSignedTitle',
      'CompanySignedDate',
      'Account.Client_Account__r.Vendor_Id__c',
      'Vendor_Agreement_Type__c',
      'ContractNumber',
      'Description',
      'EndDate',
      'Owner.FirstName',
      'Owner.LastName',
      'OwnerExpirationNotice',
      'SpecialTerms',
      'StartDate',
      'Status',
      'ContractTerm',
      'Expiration_Due_N_Days__c',
      'Document_URL__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Contract';
  }

  public List<Contract> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids == null || ids.isEmpty()) {
      return new List<Contract>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<Contract> selectByAccountId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contract>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE AccountId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<Contract> selectByAccountIdForApproved(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<Contract>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId IN :p0 AND Status IN(\'Active\')',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public interface API {
    List<Contract> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<Contract> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db);
    List<Contract> selectByAccountIdForApproved(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
  }
}
