public without sharing class LoggingSettingController {
    // @AuraEnabled
    // public static Boolean isLoggingEnabled() {
    //     LoggingSetting__mdt setting = [
    //         SELECT IsLoggingEnabled__c 
    //         FROM LoggingSetting__mdt 
    //         WHERE DeveloperName = 'LoggingDefaultSetting'
    //         LIMIT 1
    //     ];
    //     return setting.IsLoggingEnabled__c;
    // }
     @AuraEnabled
    public static Boolean isLoggingEnabled() {

        List<LoggingSetting__mdt> settings = [
            SELECT IsLoggingEnabled__c
            FROM LoggingSetting__mdt
            WHERE DeveloperName = 'LoggingDefaultSetting'
            LIMIT 1
        ];

        if (settings.isEmpty()) {
            return false;
        }

        return settings[0].IsLoggingEnabled__c;
    }
}