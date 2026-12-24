@isTest
public class Cust_BellNotificationServiceTest {
    @isTest
    static void testSendNotificationDelegatesRequest() {
        RecordingNotificationService fakeService = new RecordingNotificationService();
        Cust_BellNotificationService.Instance = fakeService;
        Cust_BellNotificationService.NotificationRequest request =
            new Cust_BellNotificationService.NotificationRequest(
                'target-id',
                'Test title',
                'Test body',
                new Set<String>{ 'recipient-id' }
            );

        Test.startTest();
        Cust_BellNotificationService.sendNotification(request);
        Test.stopTest();

        System.assertEquals(request, fakeService.receivedRequest);
        System.assertEquals('target-id', fakeService.receivedRequest.targetId);
        System.assertEquals('Test title', fakeService.receivedRequest.title);
    }

    private class RecordingNotificationService implements Cust_BellNotificationService.API {
        private Cust_BellNotificationService.NotificationRequest receivedRequest;

        public void sendNotification(Cust_BellNotificationService.NotificationRequest request) {
            receivedRequest = request;
        }
    }
}