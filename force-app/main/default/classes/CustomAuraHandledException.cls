/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-17-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class CustomAuraHandledException extends Exception {
  public Object throwException(Exception ex) {
    ErrorClass e = new ErrorClass(ex);
    AuraHandledException aex = new AuraHandledException(ex.getMessage());
    aex.setMessage(ex.getMessage());
    throw aex;
  }

  public class ErrorClass {
    public String message { get; set; }
    public String stackTraceMessage { get; set; }

    public ErrorClass(Exception ex) {
      this.message = ex.getMessage();
      this.stackTraceMessage = ex.getStackTraceString();
    }
  }
}
