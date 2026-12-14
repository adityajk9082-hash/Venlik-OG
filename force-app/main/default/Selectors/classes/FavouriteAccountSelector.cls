public with sharing class FavouriteAccountSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('FavouriteAccountSelector').newInstance();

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
      'User__c',
      'CreatedDate',
      'Is_Favourite__c',
      'Unique_ID__c'
    };
    return String.join(new List<String>(fields), ',');
  }

  public String getSObjectName() {
    return 'FavouriteAccount__c';
  }
   public List<FavouriteAccount__c> selectByAccountIdAndUserId(Id accountId, Id userId) {
        String soql = 'SELECT ' + getFieldListString() +
                      ' FROM ' + getSObjectName() +
                      ' WHERE Account__c = :accountId AND User__c = :userId';
        return Database.query(soql);
    }

  public List<FavouriteAccount__c> selectByAccountIdsAndUserId(Set<Id> accountIds, Id userId, VenlinkDatabase.API db) {
    if (accountIds == null || accountIds.isEmpty()) {
      return new List<FavouriteAccount__c>();
    }
    
    String query = String.format(
      'SELECT {0} FROM {1} WHERE Account__c IN :p0 AND User__c = :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    
    return db.selectMultiple(query, new List<Object>{ accountIds, userId });
  }
    public interface API {
        List<FavouriteAccount__c> selectByAccountIdAndUserId(Id accountId, Id userId);
        List<FavouriteAccount__c> selectByAccountIdsAndUserId(Set<Id> accountIds, Id userId, VenlinkDatabase.API db);

    }
}