/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-03-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class PermissionSetSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('PermissionSetSelector').newInstance();

      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{ 'Name' };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'PermissionSet';
  }

  public List<PermissionSet> selectByDeveloperNames(
    Set<String> permissionSetDeveloperNames,
    VenlinkDatabase.API db
  ) {
    if (
      permissionSetDeveloperNames == null ||
      permissionSetDeveloperNames.isEmpty()
    ) {
      return new List<PermissionSet>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Name IN :p0 ',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, permissionSetDeveloperNames);
  }

  public interface API {
    List<PermissionSet> selectByDeveloperNames(
      Set<String> permissionSetDeveloperNames,
      VenlinkDatabase.API db
    );
  }
}
