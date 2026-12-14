public with sharing class LogWrapper {
  @AuraEnabled
  public String recordId { get; set; }
  @AuraEnabled
  public String logType { get; set; }
  @AuraEnabled
  public String errorMessage { get; set; }
  @AuraEnabled
  public String stackTrace { get; set; }
  @AuraEnabled
  public String pageUrl { get; set; }
  @AuraEnabled
  public String module { get; set; }
  @AuraEnabled
  public String method { get; set; }
  @AuraEnabled
  public String platform { get; set; }
  @AuraEnabled
  public String parameters { get; set; }
  @AuraEnabled
  public String pageRef { get; set; }

  public Boolean insertWithFuture = false;

  public interface API {
    SObject getRecord();
  }

  public Log__c getRecord() {
    Log__c log = new Log__c();
    log.Id = this.recordId;
    log.Log_Type__c = this.logType;
    log.Error_Message__c = this.errorMessage;
    if (log.Error_Message__c != null && log.Error_Message__c.length() > 255) {
      log.Error_Message__c = log.Error_Message__c.subString(0, 254);
    }
    log.Stack_Trace__c = this.stackTrace;
    if (log.Stack_Trace__c != null && log.Stack_Trace__c.length() > 131000) {
      log.Stack_Trace__c = log.Stack_Trace__c.subString(0, 130990);
    }
    log.Page_URL__c = this.pageUrl;
    log.Module__c = this.module;
    log.Platform__c = this.platform;
    log.Method__c = this.method;
    log.PageReference__c = pageRef;
    log.Parameters__c = this.parameters;
    if (log.Parameters__c != null && log.Parameters__c.length() > 255) {
      log.Parameters__c = log.Parameters__c.subString(0, 254);
    }
    log.Paramters_Long__c = this.parameters;
    if (
      log.Paramters_Long__c != null &&
      log.Paramters_Long__c.length() > 10000
    ) {
      log.Paramters_Long__c = log.Paramters_Long__c.subString(0, 9999);
    }

    return log;
  }
}
