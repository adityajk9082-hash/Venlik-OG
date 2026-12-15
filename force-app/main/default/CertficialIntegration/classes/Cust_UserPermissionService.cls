/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-02-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_UserPermissionService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_UserPermissionServiceImpl')
          .newInstance();

      return Instance;
    }
    set;
  }

  private static API getService() {
    return Instance;
  }

  public static void updateUserPermission(String userId) {
    getService().updateUserPermission(userId);
  }
  public interface API {
    void updateUserPermission(String userId);
  }
}
