/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class GroupSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('GroupSelector').newInstance();
      }
      return Instance;
    }
    set;
  }

  public static API newInstance() {
    return Instance;
  }

  public String getFieldListString() {
    Set<String> fields = new Set<String>{ 'Id', 'Name', 'DeveloperName' };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'Group';
  }

  public List<Group> selectGroupByDeveloperName(
    Set<String> developerNames,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + ' Where DeveloperName = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, developerNames);
  }

  public interface API {
    List<Group> selectGroupByDeveloperName(
      Set<String> developerNames,
      VenlinkDatabase.API db
    );
  }
}
