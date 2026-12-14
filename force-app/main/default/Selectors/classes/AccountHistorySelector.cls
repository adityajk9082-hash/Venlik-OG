public with sharing class AccountHistorySelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('AccountHistorySelector').newInstance();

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
      'Field',
      'OldValue',
      'NewValue',
      'CreatedBy.Name',
      'CreatedDate',
      'CreatedBy.FirstName',
      'CreatedBy.LastName',
      'AccountId',
      'toLabel(Field) la'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'AccountHistory';
  }

  private List<String> getFieldSetFields(String fieldSetName) {
    List<String> fieldNames = new List<String>();
    Schema.FieldSet fieldSet = Schema.SObjectType.Account.fieldSets.getMap().get(fieldSetName);
    for (Schema.FieldSetMember f : fieldSet.getFields()) {
      fieldNames.add(f.getFieldPath());
    }
    return fieldNames;
  }

  public List<AccountHistory> getallAccountHistoryVendorId(
    String vendorId,
    VenlinkDatabase.API db
  ) {
    // Debug log for method entry
    System.debug('Entered getallAccountHistoryVendorId method with vendorId: ' + vendorId); 
    // Get the current user ID for reference
    Id currentUserId = UserInfo.getUserId();
    System.debug('Current User ID: ' + currentUserId);
    // Fetch fields from fieldset
    System.debug('Fetching fields from fieldset: CustomerPortalVendorHistoryTracking');
    List<String> fieldSetFields = getFieldSetFields('CustomerPortalVendorHistoryTracking');
    fieldSetFields.add('TextName');
    System.debug('Fetched fields from fieldset: ' + fieldSetFields);
    String fieldSetFieldsString = String.join(fieldSetFields, '\',\'');
    System.debug('aaaaaaaaaaaaaaaaaaaaaa' + fieldSetFieldsString);
    // Debug log before constructing the query
    System.debug('Constructing SOQL query to fetch AccountHistory.');

    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0 AND Field IN (\'' + fieldSetFieldsString + '\')',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    // Debug log for constructed query
    System.debug('Constructed Query: ' + query);

    // Debug log before executing the query
    System.debug('Executing query with vendorId: ' + vendorId);

    // Execute the query
    List<AccountHistory> accountHistory = db.selectMultiple(query, new List<Object>{ vendorId });

    // Debug log for query results
    System.debug('Fetched ' + accountHistory.size() + ' AccountHistory records.');

    // Return the result
    return accountHistory;
  }

  public List<AccountHistory> getAccountHistoryVendorId(
    set<Id> vendorId,
    VenlinkDatabase.API db
  ) {
  
    String query = String.format(
        'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AccountId = :p0',
        new List<String>{ getFieldListString(), getSObjectName() }
    );
    List<AccountHistory> accountHistory = db.selectMultiple(query, new List<Object>{ vendorId });
    return accountHistory;
  }

  public interface API {
    List<AccountHistory> getallAccountHistoryVendorId(
      String vendorId,
      VenlinkDatabase.API db
    );
    List<AccountHistory> getAccountHistoryVendorId(
      set<Id> vendorId,
      VenlinkDatabase.API db
    );
  }
}
