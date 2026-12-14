/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-03-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class Cust_KeyValueHelper {
  @AuraEnabled(cacheable=true)
  public static String getTextValue(String key) {
    Customer_Key_Value_Setting__mdt keyValue = [
      SELECT Value__c
      FROM Customer_Key_Value_Setting__mdt
      WHERE DeveloperName = :key
    ];
    return keyValue.Value__c;
  }

  @AuraEnabled(cacheable=true)
  public static String getTextValueForJS(String key) {
    return getTextValue(key);
  }
}
