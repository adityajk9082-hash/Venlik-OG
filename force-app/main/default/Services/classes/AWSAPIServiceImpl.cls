/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class AWSAPIServiceImpl implements AWSAPIService.API {
  @TestVisible
  private static final String AWS_API_ENDPOINT;
  public static Boolean RETURN_RESPONSE_ON_ERROR = false;
  private static final String SERVICE_EXCEPTION_STRING = 'AWS ERROR - {0} : {1}';

  static {
    AWS_API_ENDPOINT = 'callout:AWSAPIConnection'; // AWS_API
  }

  public String postAPICall(String url, String body) {
    system.debug('url---' + url);
    system.debug('AWS_API_ENDPOINT---' + AWS_API_ENDPOINT);
    return emitRequest(AWS_API_ENDPOINT + url, 'POST', body);
  }

  public String getAPICall(String url) {
    return emitRequest(AWS_API_ENDPOINT + url, 'GET', '');
  }

  public String deleteAPICall(String url) {
    return emitRequest(AWS_API_ENDPOINT + url, 'DELETE', '');
  }

  public String putAPICall(String url, String body) {
    return emitRequest(AWS_API_ENDPOINT + url, 'PUT', body);
  }
  
  private String emitRequest(String endpoint, String method, String body) {
    HttpRequest req = new HttpRequest();
    system.debug('---Endpoint------' + endpoint);
    req.setEndpoint(endpoint);
    req.setMethod(method);
    req.setHeader('Content-Type', 'application/json');
    req.setBody(body);
    req.setTimeout(120000);

    Http h = new Http();
    HttpResponse res = h.send(req);

    if (res.getStatusCode() >= 300) {
      System.debug('Request Failed');
      System.debug('Request Endpoint: ' + req.getEndpoint());
      System.debug('Request Body: ' + req.getBody());
      if (RETURN_RESPONSE_ON_ERROR == true) {
        return res.getBody();
      }
      throw new AwsApiServiceException(res.getBody());
    }

    return res.getBody();
  }

  public class AwsApiServiceException extends Exception {
  }
}
