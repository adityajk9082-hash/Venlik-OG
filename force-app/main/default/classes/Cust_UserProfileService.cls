public with sharing class Cust_UserProfileService {
  public Cust_UserProfileService() {
  }

  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('Cust_UserProfileServiceImpl')
          .newInstance();
      }
      return Instance;
    }
    set;
  }

  public static UserWrapper getUserProfileDetails(String userId) {
    return getService().getUserProfileDetails(userId);
  }

  public static user updateUserProfileInformation(UserWrapper userInformation) {
    return getService().updateUserProfileInformation(userInformation);
  }

  public static List<UserWrapper> saveNewUser(UserWrapper userInformation) {
    return getService().saveNewUser(userInformation);
  }

  public interface API {
    UserWrapper getUserProfileDetails(String userId);
    user updateUserProfileInformation(UserWrapper userInformation);
    List<UserWrapper> saveNewUser(UserWrapper userInformation);
  }



  private static API getService() {
    return Instance;
  }
}
