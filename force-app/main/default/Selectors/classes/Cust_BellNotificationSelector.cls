public with sharing class Cust_BellNotificationSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_BellNotificationSelector')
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
      'DeveloperName',
      'Notification_Description__c',
      'Notification_Title__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Customer_Portal_Bell_Notification__mdt';
  }

  public List<Customer_Portal_Bell_Notification__mdt> selectByDeveloperName(
    Set<String> developerNames,
    VenlinkDatabase.API db
  ) {
    if (developerNames == null || developerNames.isEmpty()) {
      return new List<Customer_Portal_Bell_Notification__mdt>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE DeveloperName IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, developerNames);
  }

  public interface API {
    List<Customer_Portal_Bell_Notification__mdt> selectByDeveloperName(
      Set<String> developerNames,
      VenlinkDatabase.API db
    );
  }
}
