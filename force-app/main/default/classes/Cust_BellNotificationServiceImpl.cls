/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_BellNotificationServiceImpl implements Cust_BellNotificationService.API {
  public void sendNotification(
    Cust_BellNotificationService.NotificationRequest request
  ) {
    if (request == null) {
      return;
    }
    if (request.recipientIds == null || request.recipientIds.isEmpty()) {
      return;
    } 

   if (request.recipientIds.size() > 500) {
    LogWrapper log = new LogWrapper();
    log.logType = 'Error';
    log.errorMessage = 'Recipient limit exceeded for notification. Count: ' + request.recipientIds.size();
    log.module = 'Cust_BellNotificationServiceImpl';
    log.method = 'sendNotification';
    
   String recipientList = String.join(new List<String>(request.recipientIds), ',');
 
    log.parameters = 'TargetId=' + request.targetId + 
                     ', Title=' + request.title +
                     ', Recipients=' + recipientList;  
    log.parameters += ', Description=' + request.description;
    
    LogController.createLog(log);
    return;
}

    CustomNotificationType notificationType = [
      SELECT Id, DeveloperName
      FROM CustomNotificationType
      WHERE DeveloperName = 'Bell_Notification'
    ];

    Messaging.CustomNotification notification = new Messaging.CustomNotification();
    notification.setTitle(request.title);
    if (String.isNotBlank(request.description)) {
      notification.setBody(request.description);
    }
    notification.setNotificationTypeId(notificationType.Id);
    if (request.targetId != null) {
      notification.setTargetId(request.targetId);
    }
    notification.setTargetId(request.targetId);
    notification.send(request.recipientIds);
  }
}
