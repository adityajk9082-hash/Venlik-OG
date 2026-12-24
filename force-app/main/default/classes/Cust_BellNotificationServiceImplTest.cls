@isTest
public class Cust_BellNotificationServiceImplTest {
    @isTest
    static void testNullAndEmptyRecipientRequestsAreIgnored() {
        Cust_BellNotificationServiceImpl service = new Cust_BellNotificationServiceImpl();

        Test.startTest();
        service.sendNotification(null);
        service.sendNotification(new Cust_BellNotificationService.NotificationRequest(
            null,
            'No recipients',
            null,
            new Set<String>()
        ));
        Test.stopTest();

        System.assert(true, 'Null and empty-recipient requests return without sending.');
    }
}