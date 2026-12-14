public with sharing class Cust_UsersListCtrl {
    public Cust_UsersListCtrl() {

    }
    @AuraEnabled
    public static List<UserWrapper> getUsersByAccountId( ) {
      try {
        System.debug('Entered getUsersByAccountId method');
          List<User> users = UserSelector.newInstance()
                .selectAllId(new Set<Id>{ UserInfo.getUserId() },
                  VenlinkDatabase.getWithoutSharingInstance());
          System.debug('users111111111: ' + users);
          List<User> getAllUsers = UserSelector.newInstance()
                .selectByAccountIdAndProfileName(new Set<Id>{ users[0].AccountId },
                            'Venlink Customer Portal User Lite',
                            VenlinkDatabase.getWithoutSharingInstance());

          System.debug('getAllUsers222222222: ' + getAllUsers);
          List<UserWrapper> userWrappers = new List<UserWrapper>();
          for (User user : getAllUsers) {
            userWrappers.add(new UserWrapper(user));
          }
          System.debug('userWrappers333333333: ' + userWrappers);

          return userWrappers;

      } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
      }
    }

    @AuraEnabled
    public static UserWrapper getUserById(Id userId) {
      try {
          List<User> users = UserSelector.newInstance()
                .selectById(new Set<Id>{ userId },
                            VenlinkDatabase.getWithoutSharingInstance());
                            System.debug('users--------------: ' + users);
          UserWrapper userWrappers = new UserWrapper(users[0]);
          
          return userWrappers;
      } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
      }
    }


    @AuraEnabled
    public static user saveUserChanges(UserWrapper userInformation){
      try {
        return Cust_UserProfileService.updateUserProfileInformation(userInformation);
      } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
      }
    }

    @AuraEnabled
    public static List<UserWrapper> saveNewUser(UserWrapper userInformation){
      try {
        return Cust_UserProfileService.saveNewUser(userInformation);
      } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
      }
    }

@AuraEnabled
public static Map<String, Object> resetPassword(String username) {
    Map<String, Object> response = new Map<String, Object>();

    try {
        // Validate the User ID
        if (String.isEmpty(username)) {
            response.put('success', false);
            response.put('message', 'Invalid User ID provided.');
            return response;
        }

        // Call the Site.forgotPassword method
        Site.forgotPassword(username);

        // Success response
        response.put('success', true);
        response.put('message', 'Password reset successful.');
    } catch (Exception e) {
        // Handle exceptions gracefully and provide a meaningful response
        response.put('success', false);
        response.put('message', 'Error resetting password: ' + e.getMessage());
        System.debug('Error resetting password: ' + e);
    }

    return response;
}

@AuraEnabled
public static Map<String, Object> checkManagerHierarchyCycle(Id userId, Id managerId) {
    Map<String, Object> response = new Map<String, Object>();
    
    try {
        // Validate the inputs
        if (userId == null || managerId == null) {
            response.put('hasCycle', false);
            response.put('message', 'Invalid User ID or Manager ID provided.');
            return response;
        }

        // Check if the selected manager's manager is the current user (cycle detected)
        List<User> managerDetails = UserSelector.newInstance()
            .selectById(new Set<Id>{ managerId }, VenlinkDatabase.getWithoutSharingInstance());
        
        if (!managerDetails.isEmpty() && managerDetails[0].ManagerId == userId) {
            response.put('hasCycle', true);
            response.put('managerName', managerDetails[0].Name);
            response.put('message', 'The selected manager (' + managerDetails[0].Name + ') already reports to this user. Proceeding with this change will create a reporting loop, where the manager ends up reporting back to this user.');
        } else {
            response.put('hasCycle', false);
            response.put('message', 'No hierarchy cycle detected.');
        }
    } catch (Exception e) {
        response.put('hasCycle', false);
        response.put('message', 'Error checking hierarchy: ' + e.getMessage());
        System.debug('Error checking hierarchy cycle: ' + e);
    }

    return response;
}

@AuraEnabled
public static Map<String, Object> getCycleApprover(Id userId) {
    Map<String, Object> response = new Map<String, Object>();
    
    try {
        if (userId == null) {
            response.put('hasCycleApprover', false);
            return response;
        }

        // Query for cycle approver records where this user is the requester
        List<Venlink_Request_Approver__c> cycleApprovers = VenlinkRequestApproverSelector.newInstance()
            .selectLatestByRequester(userId, VenlinkDatabase.getWithoutSharingInstance());

        if (!cycleApprovers.isEmpty()) {
            response.put('hasCycleApprover', true);
            response.put('cycleApproverId', cycleApprovers[0].Id);
            response.put('approverUserId', cycleApprovers[0].Approver__c);
            response.put('approverName', cycleApprovers[0].Approver__r.Name);
        } else {
            response.put('hasCycleApprover', false);
        }
    } catch (Exception e) {
        response.put('hasCycleApprover', false);
        response.put('message', 'Error fetching cycle approver: ' + e.getMessage());
        System.debug('Error fetching cycle approver: ' + e);
    }

    return response;
}

@AuraEnabled
public static Map<String, Object> removeCycleApprover(Id cycleApproverId) {
    Map<String, Object> response = new Map<String, Object>();
    
    try {
        if (cycleApproverId == null) {
            response.put('success', false);
            response.put('message', 'Invalid Cycle Approver ID provided.');
            return response;
        }

        // Delete the cycle approver record
        delete new Venlink_Request_Approver__c(Id = cycleApproverId);
        
        response.put('success', true);
        response.put('message', 'Cycle approver removed successfully.');
    } catch (Exception e) {
        response.put('success', false);
        response.put('message', 'Error removing cycle approver: ' + e.getMessage());
        System.debug('Error removing cycle approver: ' + e);
    }

    return response;
}

@AuraEnabled
public static Map<String, Object> checkIfUserCanRemoveApproverPermission(Id userId) {
    Map<String, Object> response = new Map<String, Object>();
    
    try {
        // Validate the User ID
        if (userId == null) {
            response.put('canRemove', false);
            response.put('message', 'Invalid User ID provided.');
            return response;
        }

        // Check if this user is assigned as a manager to any other users
        List<User> managedUsers = UserSelector.newInstance()
            .selectByManagerId(new Set<Id>{ userId }, VenlinkDatabase.getWithoutSharingInstance());

        if (!managedUsers.isEmpty()) {
            response.put('canRemove', false);
            response.put('message', 'You can’t remove this permission right now. This user is assigned as a manager to other users. Reassign the managed users to another manager and try again.');
            response.put('managedUsersCount', managedUsers.size());
        } else {
            response.put('canRemove', true);
            response.put('message', 'Permission can be removed.');
        }
    } catch (Exception e) {
        response.put('canRemove', false);
        response.put('message', 'Error checking manager assignments: ' + e.getMessage());
        System.debug('Error checking manager assignments: ' + e);
    }

    return response;
}
}