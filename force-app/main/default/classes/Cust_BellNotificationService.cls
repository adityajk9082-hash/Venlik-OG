/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_BellNotificationService {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('Cust_BellNotificationServiceImpl')
          .newInstance();

      return Instance;
    }
    set;
  }

  public static void sendNotification(NotificationRequest request) {
    getService().sendNotification(request);
  }
  public interface API {
    void sendNotification(NotificationRequest request);
  }

  private static API getService() {
    return Instance;
  }

  public class NotificationRequest {
    public String targetId;
    public String title;
    public String description;
    public Set<String> recipientIds;
    public NotificationRequest() {
    }

    public NotificationRequest(
      String targetId,
      String title,
      String description,
      Set<String> recipientIds
    ) {
      this.targetId = targetId;
      this.title = title;
      this.description = description;
      this.recipientIds = recipientIds;
    }
  }
}
