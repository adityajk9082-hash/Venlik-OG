/**
 * @description       : Controller class for handling user sign-in and password reset functionality
 * @group             :
 * @last modified on  : 12-13-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/
public without sharing class SignInCtrl {
  /**
   * @description       : Method to handle user login
   * @param username    : The username of the user
   * @param password    : The password of the user
   * @param startUrl    : The URL to redirect to after successful login
   * @param forgotUrl   : The URL to redirect to if the user forgot their password
   * @return            : The URL to redirect to after login or an error message
   **/
  // @AuraEnabled
  // public static String login(
  //   String username,
  //   String password,
  //   String startUrl,
  //   String forgotUrl
  // ) {
  //   try {
  //     ApexPages.PageReference lgn = Site.login(username, password, startUrl);
  //     return lgn.getUrl();
  //   } catch (Exception ex) {
  //     new CustomAuraHandledException().throwException(ex);
  //     return null;
  //   }
  // }


  @AuraEnabled
public static String login(
    String username,
    String password,
    String startUrl
) {
    try {
        ApexPages.PageReference lgn =
            Site.login(username, password, startUrl);

        return lgn != null ? lgn.getUrl() : null;

    } catch (Exception ex) {
        new CustomAuraHandledException().throwException(ex);
        return null;
    }
}

  /**
   * @description       : Method to handle forgot password functionality
   * @param username    : The username of the user who forgot their password
   * @return            : The User object if the email was sent successfully, otherwise null
   **/

  @AuraEnabled
  public static Map<String, Object> forgotPassword(String username) {
    System.debug('Username Parameter: ' + username);
    Map<String, Object> response = new Map<String, Object>();
    response.put('success', false);
    response.put('username', username);
    // Fetch users by username
    List<User> users = [
      SELECT Id, Email
      FROM User
      WHERE Username = :username
      LIMIT 1
    ];
    System.debug('Queried Users: ' + users);
    if (!users.isEmpty()) {
      User user = users[0];
      System.debug('User Found: ' + user.Id);
      Site.forgotPassword(username);
      response.put('success', true);
      response.put('message', 'Password reset successfully!');
    } else {
      System.debug('User not found.');
      response.put('success', false);
      response.put('message', 'Username not found.');
    }

    return response;
  }
}
