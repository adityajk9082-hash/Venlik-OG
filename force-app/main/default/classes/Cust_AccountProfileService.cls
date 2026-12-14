public with sharing class Cust_AccountProfileService {
  public Cust_AccountProfileService() {
  }

  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_AccountProfileServiceImpl')
          .newInstance();
      return Instance;
    }
    set;
  }
  public static AccountWrapper getAccountProfileDetails(String AccountId) {
    return getService().getAccountProfileDetails(AccountId);
  }

  public static String updateAccountProfileInformation(
    AccountWrapper accountInformation
  ) {
    return getService().updateAccountProfileInformation(accountInformation);
  }

  public interface API {
    AccountWrapper getAccountProfileDetails(String AccountId);
    String updateAccountProfileInformation(AccountWrapper accountInformation);
  }
  private static API getService() {
    return Instance;
  }
}
