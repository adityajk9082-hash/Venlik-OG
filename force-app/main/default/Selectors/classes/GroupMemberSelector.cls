/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class GroupMemberSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('GroupMemberSelector').newInstance();
      }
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
      'Group.Name',
      'GroupId',
      'UserOrGroupId',
      'Group.DeveloperName'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'GroupMember';
  }

  public List<GroupMember> selectQueueMembersByDeveloperName(
    Set<String> developerNames,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        ' Where Group.Type = \'Queue\' AND Group.DeveloperName = :p0 AND UserOrGroup.IsActive = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, developerNames);
  }

  public List<GroupMember> selectQueueMembersByDeveloperNameANDMemberId(
    Set<String> developerNames,
    Set<Id> memberIds,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        ' Where Group.Type = \'Queue\' AND Group.DeveloperName  IN:p0 AND UserOrGroupId IN:p1 AND UserOrGroup.IsActive = true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(
      query,
      new List<Object>{ developerNames, memberIds }
    );
  }

  public List<GroupMember> getQueuesByUserId(
    Set<Id> userIds,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        ' Where Group.Type = \'Queue\' AND UserOrGroupId = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, userIds);
  }

  public interface API {
    List<GroupMember> selectQueueMembersByDeveloperName(
      Set<String> developerNames,
      VenlinkDatabase.API db
    );
    List<GroupMember> selectQueueMembersByDeveloperNameANDMemberId(
      Set<String> developerNames,
      Set<Id> memberIds,
      VenlinkDatabase.API db
    );
    List<GroupMember> getQueuesByUserId(
      Set<Id> userIds,
      VenlinkDatabase.API db
    );
  }
}
