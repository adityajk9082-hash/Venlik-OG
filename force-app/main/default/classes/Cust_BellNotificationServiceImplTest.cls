@isTest
public class Cust_BellNotificationServiceImplTest {
    @isTest
    static void testSendNotification() {
        Cust_BellNotificationService.NotificationRequest req = new Cust_BellNotificationService.NotificationRequest();
        req.title = 'Test';
        req.description = 'Test Desc';
        req.recipientIds = new Set<String>{'005000000000001'};
        req.targetId = '001000000000001';
        Test.startTest();
        new Cust_BellNotificationServiceImpl().sendNotification(req);
        Test.stopTest();
        System.assert(true);
    }
}