public with sharing class LogController {
  @AuraEnabled
  public static void createLog(LogWrapper log) {
    try {
      LogService.createLog(log);
    } catch (Exception e) {
      System.debug('=====' + e);
    }
  }
}
