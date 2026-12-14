/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-16-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@isTest
public class AWSAPIServiceTest {
  // Mock implementation of the API interface
  private class MockAPI implements AWSAPIService.API {
    public String postAPICall(String url, String body) {
      // Mock implementation
      return 'Mock postAPICall response';
    }

    public String getAPICall(String url) {
      // Mock implementation
      return 'Mock getAPICall response';
    }

    public String deleteAPICall(String url) {
      // Mock implementation
      return 'Mock deleteAPICall response';
    }

    public String putAPICall(String url, String body) {
      // Mock implementation
      return 'Mock putAPICall response';
    }
  }

  @testSetup
  static void setup() {
    // Setup test data if needed
  }

  @isTest
  static void testPostAPICall() {
    // Set the mock implementation
    AWSAPIService.Instance = new MockAPI();

    // Call the method to test
    Test.startTest();
    String result = AWSAPIService.postAPICall(
      'http://example.com/api',
      '{"key":"value"}'
    );
    Test.stopTest();

    // Verify the result
    System.assertEquals(
      'Mock postAPICall response',
      result,
      'Expected result to be "Mock postAPICall response"'
    );
  }

  @isTest
  static void testGetAPICall() {
    // Set the mock implementation
    AWSAPIService.Instance = new MockAPI();

    // Call the method to test
    Test.startTest();
    String result = AWSAPIService.getAPICall('http://example.com/api');
    Test.stopTest();

    // Verify the result
    System.assertEquals(
      'Mock getAPICall response',
      result,
      'Expected result to be "Mock getAPICall response"'
    );
  }

  @isTest
  static void testDeleteAPICall() {
    // Set the mock implementation
    AWSAPIService.Instance = new MockAPI();

    // Call the method to test
    Test.startTest();
    String result = AWSAPIService.deleteAPICall('http://example.com/api');
    Test.stopTest();

    // Verify the result
    System.assertEquals(
      'Mock deleteAPICall response',
      result,
      'Expected result to be "Mock deleteAPICall response"'
    );
  }

  @isTest
  static void testPutAPICall() {
    // Set the mock implementation
    AWSAPIService.Instance = new MockAPI();

    // Call the method to test
    Test.startTest();
    String result = AWSAPIService.putAPICall(
      'http://example.com/api',
      '{"key":"value"}'
    );
    Test.stopTest();

    // Verify the result
    System.assertEquals(
      'Mock putAPICall response',
      result,
      'Expected result to be "Mock putAPICall response"'
    );
  }
}
