/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-15-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class Cust_AccountProfileCtrl {
  @AuraEnabled(cacheable=true)
  public static List<AccountWrapper> getAccountProfile() {
    try {
      List<User> users = UserSelector.newInstance()
        .selectById(
          new Set<Id>{ UserInfo.getUserId() },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      AccountWrapper accountWrapper = Cust_AccountProfileService.getAccountProfileDetails(
        users[0].AccountId
      );
      return new List<AccountWrapper>{ accountWrapper };
      //   return Cust_AccountProfileService.getAccountProfileDetails(users[0].AccountId);
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }

  @AuraEnabled
  public static String updateAccountProfileInformation(
    AccountWrapper accountInformation
  ) {
    try {
      return Cust_AccountProfileService.updateAccountProfileInformation(
        accountInformation
      );
      // System.debug('Updated Account Id: ' + updatedAccountId);
      // return updatedAccountId;
    } catch (Exception e) {
      new CustomAuraHandledException().throwException(e);
      return null;
    }
  }
}
