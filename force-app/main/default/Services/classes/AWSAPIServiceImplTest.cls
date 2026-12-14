/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-16-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@isTest
public class AWSAPIServiceImplTest {
  @isTest
  static void testPostAPICall() {
    // Set up mock response
    HttpResponse res = new HttpResponse();
    res.setHeader('Content-Type', 'application/json');
    res.setBody('{"status":"success"}');
    res.setStatusCode(200);

    // Set up mock HTTP callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(res));

    // Test postAPICall method
    AWSAPIServiceImpl service = new AWSAPIServiceImpl();
    String response = service.postAPICall('/test', '{"key":"value"}');
    System.assertEquals('{"status":"success"}', response);
  }

  @isTest
  static void testGetAPICall() {
    // Set up mock response
    HttpResponse res = new HttpResponse();
    res.setHeader('Content-Type', 'application/json');
    res.setBody('{"status":"success"}');
    res.setStatusCode(200);

    // Set up mock HTTP callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(res));

    // Test getAPICall method
    AWSAPIServiceImpl service = new AWSAPIServiceImpl();
    String response = service.getAPICall('/test');
    System.assertEquals('{"status":"success"}', response);
  }

  @isTest
  static void testEmitRequestError() {
    // Set up mock response with error
    HttpResponse res = new HttpResponse();
    res.setHeader('Content-Type', 'application/json');
    res.setBody('{"error":"failure"}');
    res.setStatusCode(400);

    // Set up mock HTTP callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(res));

    // Test emitRequest method with error
    AWSAPIServiceImpl service = new AWSAPIServiceImpl();
    try {
      service.postAPICall('/test', '{"key":"value"}');
      System.assert(false, 'Exception should have been thrown');
    } catch (AWSAPIServiceImpl.AwsApiServiceException e) {
      System.assertEquals(
        '{"error":"failure"}',
        e.getMessage()
      );
    }
  }

  private class MockHttpResponseGenerator implements HttpCalloutMock {
    private HttpResponse response;

    public MockHttpResponseGenerator(HttpResponse response) {
      this.response = response;
    }

    public HttpResponse respond(HttpRequest req) {
      return response;
    }
  }
}
