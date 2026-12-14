/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-26-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class LocationSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('LocationSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{ 'Id', 'Name' ,
            'LocationType',
            'Description',
            'ParentLocation__c',
            'CreatedById',
            'Client_Account__c',
            'CreatedDate',
            'Is_Active__c'};
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  // public String getSObjectName() {
  //   return 'Location';
  // }

  public String getSObjectNames() {
    return 'Location';
  }
  
    public List<Schema.Location> selectById(Set<Id> ids, VenlinkDatabase.API db) {
        if (ids == null || ids.isEmpty()) {
            return new List<Schema.Location>();
        }
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Id IN :p0',
            new List<String>{ getFieldListString(), getSObjectNames() }
        );
        return db.selectMultiple(query, ids);
    }

    public List<Schema.Location> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db) {
        if (accIds == null || accIds.isEmpty()) {
            return new List<Schema.Location>();
        }
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Account__c IN :p0',
            new List<String>{ getFieldListString(), getSObjectNames() }
        );
        return db.selectMultiple(query, accIds);
    }

    public List<Schema.Location> selectAll(VenlinkDatabase.API db) {
        String query = String.format(
            'SELECT {0} FROM {1}',
            new List<String>{ getFieldListString(), getSObjectNames() }
        );
        return db.selectMultiple(query, new Map<String, Object>());
    }
     public List<Schema.Location> selectByClientAccount(Set<Id> accountIds, VenlinkDatabase.API db) {
        if (accountIds == null || accountIds.isEmpty()) {
            return new List<Schema.Location>();
        }
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Client_Account__c IN :p0',
            new List<String>{ getFieldListString(), getSObjectNames() }
        );
        return db.selectMultiple(query, accountIds);
    }

    public List<Schema.Location> selectByName(String locationName, VenlinkDatabase.API db) {
        if (String.isBlank(locationName)) {
            return new List<Schema.Location>();
        }
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Name = :p0 LIMIT 1',
            new List<String>{ getFieldListString(), getSObjectNames() }
        );
        return db.selectMultiple(query, new List<Object>{ locationName });
    }
  /*public List<Location> getAssociatedLocation(VenlinkDatabase.API db, Set<String> accountId) {
    if (accountId.isEmpty()) {
      return new List<Location>();
    }
    String query = String.format(
            'SELECT {0} FROM {1}' + 'WHERE Client_Account__c IN :p0',
            new List<String>{ getFieldListString(), getSObjectName() }
        );
        return db.selectMultiple(query, new List<Object>{ accountId });
    }*/

  public interface API {

        List<Schema.Location> selectById(Set<Id> ids, VenlinkDatabase.API db);
        List<Schema.Location> selectByAccountId(Set<Id> accIds, VenlinkDatabase.API db);
        List<Schema.Location> selectAll(VenlinkDatabase.API db);
        List<Schema.Location> selectByClientAccount(Set<Id> accountIds, VenlinkDatabase.API db);
        List<Schema.Location> selectByName(String locationName, VenlinkDatabase.API db);

    
    //List<Location> getAssociatedLocation(VenlinkDatabase.API db,Set<String> accountId);
  }
}