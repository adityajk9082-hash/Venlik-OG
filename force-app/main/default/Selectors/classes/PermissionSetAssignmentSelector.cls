/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-03-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class PermissionSetAssignmentSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('PermissionSetAssignmentSelector')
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
      'PermissionSet.Name',
      'PermissionSetId',
      'AssigneeId'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'PermissionSetAssignment';
  }

  public List<PermissionSetAssignment> selectByUserAndPermissionSetDeveloperNames(
    Set<String> permissionSetDeveloperNames,
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<PermissionSetAssignment>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE PermissionSet.Name IN :p0 AND AssigneeId IN :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(
      query,
      new List<Object>{ permissionSetDeveloperNames, userIds }
    );
  }

  public List<PermissionSetAssignment> getByUserAndPermissionSetByAsigneeId(
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    if (userIds == null || userIds.isEmpty()) {
      return new List<PermissionSetAssignment>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE AssigneeId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(
      query,
      userIds
    );
  }

  public interface API {
    List<PermissionSetAssignment> selectByUserAndPermissionSetDeveloperNames(
      Set<String> permissionSetDeveloperNames,
      Set<Id> userIds,
      VenlinkDatabase.API db
    );
    
    List<PermissionSetAssignment> getByUserAndPermissionSetByAsigneeId(
      Set<Id> userIds,
      VenlinkDatabase.API db
    );
  }
}
