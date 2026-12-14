/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 10-06-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class AWSAPIService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('AWSAPIServiceImpl').newInstance();
      }
      return Instance;
    }
    set;
  }

  private static API getService() {
    return Instance;
  }

  public static String postAPICall(String url, String body) {
    return getService().postAPICall(url, body);
  }

  public static String getAPICall(String url) {
    return getService().getAPICall(url);
  }

  public static String deleteAPICall(String url) {
    return getService().deleteAPICall(url);
  }

  public static String putAPICall(String url, String body) {
    return getService().putAPICall(url, body);
  }

  public interface API {
    String postAPICall(String url, String body);
    String getAPICall(String url);
    String deleteAPICall(String url);
    String putAPICall(String url, String body);
  }
}