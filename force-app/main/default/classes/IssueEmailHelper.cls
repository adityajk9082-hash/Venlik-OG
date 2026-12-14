public with sharing class IssueEmailHelper {
    /**
     * @description Sends email notification when an issue is created to the appropriate requester
     * @param issueRecord The Issue__c record that was created
     */
    public static void sendIssueCreatedNotificationToRequester(Issue__c issueRecord) {
        if (issueRecord == null || issueRecord.Vendor_Account__c == null) {
            return;
        }

        try {
            // Get the vendor account and related vendor request
            List<Account> vendorAccounts = AccountSelector.newInstance()
                .selectByIds(
                    new Set<Id>{ issueRecord.Vendor_Account__c },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            
            if (vendorAccounts.isEmpty()) {
                return;
            }

            Account vendorAccount = vendorAccounts[0];
            
        Boolean isCyberSecurity = issueRecord.Issue_Category__c == 'Cyber Security & Data Protection';
        Boolean isHealthAndSafety = issueRecord.Issue_Category__c == 'Health and Safety';
            if (vendorAccount.Vendor_Request__c == null || isCyberSecurity || isHealthAndSafety) {

        // Vendor Corrective Action and No-Assessment types go to Vendor Primary Contact,
        // not to the internal H&S / Cyber team.
        Boolean isVendorFacingHSOrCyber =
            issueRecord.Issue_Type__c == 'Vendor Corrective Action'                ||
            issueRecord.Issue_Type__c == 'No Health and Safety Assessment on File' ||
            issueRecord.Issue_Type__c == 'No Cyber Security Assessment on file';

        Boolean isAnswer1Yes = false;
        if (isVendorFacingHSOrCyber &&
            issueRecord.Issue_Type__c == 'Vendor Corrective Action' &&
            vendorAccount.Vendor_Request__c != null) {
          List<Vendor_Request__c> vrs = VendorRequestSelector.newInstance()
            .selectById(
              new Set<Id>{ vendorAccount.Vendor_Request__c },
              VenlinkDatabase.getWithoutSharingInstance()
            );
          if (!vrs.isEmpty() && vrs[0].Answer_1__c == 'Yes') {
            isAnswer1Yes = true;
            isVendorFacingHSOrCyber = false;
          }
        }

        if (isVendorFacingHSOrCyber) {
            String vendorFacingTemplateName;
            if (issueRecord.Issue_Type__c == 'No Health and Safety Assessment on File') {
                vendorFacingTemplateName = 'Conduct_Health_and_Safety_Assessment_1771395484251';
            } else if (issueRecord.Issue_Type__c == 'No Cyber Security Assessment on file') {
                vendorFacingTemplateName = 'Conduct_Cyber_Security_Assessment_1771416846743';
            } else if (issueRecord.Issue_Category__c == 'Health and Safety') {
                vendorFacingTemplateName = 'Vendor_Corrective_Action_HS_Issue_Email';
            } else {
                vendorFacingTemplateName = 'Vendor_Corrective_Action_Cyber_Issue_Email';
            }

            List<AccountContactRelation> primaryContacts =
                AccountContactRelationSelector.newInstance()
                    .getAccountContactFromVendorIdAndContactType(
                        new Set<Id>{ vendorAccount.Id },
                        new Set<String>{ 'Primary' },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
            if (primaryContacts.isEmpty() || primaryContacts[0].Contact == null ||
                String.isBlank(primaryContacts[0].Contact.Email)) {
                return;
            }

            String primaryContactName  = primaryContacts[0].Contact.Name;
            String primaryContactEmail = primaryContacts[0].Contact.Email;

            List<EmailTemplate> vendorTemplateList = EmailTemplateSelector.newInstance()
                .selectByDeveloperName(
                    new Set<String>{ vendorFacingTemplateName },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            if (vendorTemplateList.isEmpty()) return;

            Messaging.SingleEmailMessage vendorEmailMsg;
            try {
                vendorEmailMsg = Messaging.renderStoredEmailTemplate(
                    vendorTemplateList[0].Id,
                    primaryContacts[0].ContactId,
                    issueRecord.Id
                );
            } catch (Exception ex) { return; }

            String vendorBody    = vendorEmailMsg.getHTMLBody();
            String vendorSubject = vendorEmailMsg.getSubject();
            String portalURL     = Cust_KeyValueHelper.getTextValue('PortalURL');
            string registrationURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
            String clientName    = vendorAccount.Client_Account__r != null
                                    ? vendorAccount.Client_Account__r.Name : '';

            if (vendorBody != null) {
                vendorBody = vendorBody.replace('[PRIMARY_CONTACT_NAME]',   primaryContactName);
                vendorBody = vendorBody.replace('[VENDOR_PRIMARY_CONTACT]', primaryContactName);
                vendorBody = vendorBody.replace('[VENDOR_PRIMARY]',         primaryContactName);
                vendorBody = vendorBody.replace('[VENDOR_NAME]',            vendorAccount.Name != null ? vendorAccount.Name : '');
                vendorBody = vendorBody.replace('[CLIENT_ACCOUNT_NAME]',    clientName);
                vendorBody = vendorBody.replace('{BaseURL}',                portalURL != null ? portalURL : '');
                vendorBody = vendorBody.replace('[registrationURL]',        registrationURL != null ? registrationURL : '');               
                vendorBody = vendorBody.replace('[ACCOUNT_ID]',             vendorAccount.Id);
            }
            if (vendorSubject != null) {
                vendorSubject = vendorSubject.replace('[CLIENT_ACCOUNT_NAME]', clientName);
                vendorSubject = vendorSubject.replace('[VENDOR_NAME]',         vendorAccount.Name != null ? vendorAccount.Name : '');
            }

            Messaging.SingleEmailMessage vendorEmail = new Messaging.SingleEmailMessage();
            vendorEmail.setSubject(vendorSubject);
            vendorEmail.setHtmlBody(vendorBody);
            vendorEmail.setToAddresses(new List<String>{ primaryContactEmail });
            vendorEmail.setWhatId(issueRecord.Id);
            vendorEmail.setSaveAsActivity(true);
            vendorEmail.setOrgWideEmailAddressId(getSupportFromEmailAddress());
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ vendorEmail });
            return;
        }

        List<String> recipientEmailAddresses = new List<String>();
        Map<Id, List<String>> cyberEmailsByClientAccount = new Map<Id, List<String>>();
        Map<Id, List<String>> healthEmailsByClientAccount = new Map<Id, List<String>>();
        Map<Id, String> cyberClientAccountNamesById = new Map<Id, String>();
 
        // For Cyber Security and Health & Safety, first resolve all related
        // client accounts under this vendor and build a shared lookup of
        // client account Ids and names.
        if (isCyberSecurity || isHealthAndSafety) {
          System.debug('sendIssueCreatedNotificationToRequester - vendor parent account: ' + vendorAccount.Id);
  Id parentAccountId = vendorAccount.ParentId != null ? vendorAccount.ParentId : vendorAccount.Id;
          List<Account> clientAccountList = AccountSelector.newInstance()
            .selectChildAccountsByParentIds(
              new Set<Id>{ parentAccountId  },
              VenlinkDatabase.getWithoutSharingInstance()
            );
 
          Set<Id> clientAccountIds = new Set<Id>();
          for (Account acc : clientAccountList) {
            if (acc.Client_Account__c != null) {
              clientAccountIds.add(acc.Client_Account__c);
              if (acc.Client_Account__r != null &&
                  String.isNotBlank(acc.Client_Account__r.Name)) {
                cyberClientAccountNamesById.put(acc.Client_Account__c, acc.Client_Account__r.Name);
              }
            }
          }
 
          if (!clientAccountIds.isEmpty()) {
            // Cyber Security recipients grouped per client account
            if (isCyberSecurity) {
              List<User> cyberSecurityUsers = UserSelector.newInstance()
                .selectActiveUsersByPermissionSetAndContactAccountIds(
                  'Cyber_Security',
                  clientAccountIds,
                  VenlinkDatabase.getWithoutSharingInstance()
                );
 
              System.debug('sendIssueCreatedNotificationToRequester - Cyber Security Users found: ' + cyberSecurityUsers);
 
              for (User user : cyberSecurityUsers) {
                if (user.ContactId != null && user.Contact.AccountId != null) {
                  Id clientAccId = user.Contact.AccountId;
                  if (!cyberEmailsByClientAccount.containsKey(clientAccId)) {
                    cyberEmailsByClientAccount.put(clientAccId, new List<String>());
                  }
                  cyberEmailsByClientAccount.get(clientAccId).add(user.Email);
                  // Also track a flat list for the common emptiness check
                  recipientEmailAddresses.add(user.Email);
                }
              }
            }
 
            // Health & Safety recipients grouped per client account
            if (isHealthAndSafety) {
              List<User> healthAndSafetyUsers = UserSelector.newInstance()
                .selectActiveUsersByPermissionSetAndContactAccountIds(
                  'Health_and_Safety',
                  clientAccountIds,
                  VenlinkDatabase.getWithoutSharingInstance()
                );
 
              System.debug('sendIssueCreatedNotificationToRequester - Health and Safety Users found: ' + healthAndSafetyUsers);
 
              for (User user : healthAndSafetyUsers) {
                if (user.ContactId != null && user.Contact.AccountId != null) {
                  Id clientAccId = user.Contact.AccountId;
                  if (!healthEmailsByClientAccount.containsKey(clientAccId)) {
                    healthEmailsByClientAccount.put(clientAccId, new List<String>());
                  }
                  healthEmailsByClientAccount.get(clientAccId).add(user.Email);
                  // Track a flat list for the common emptiness check
                  recipientEmailAddresses.add(user.Email);
                }
              }
            }
          }
        }
 
        if (recipientEmailAddresses.isEmpty()) {
          return;
        }
        // Use existing issue templates for Health & Safety / Cyber Security
        String templateDeveloperName;
        if (issueRecord.Issue_Category__c == 'Health and Safety') {
          templateDeveloperName = isAnswer1Yes
            ? 'Vendor_Corrective_Action_HS_Yes_1774612129118'
            : 'Health_And_Saftey_1771915031246';
        } else if (issueRecord.Issue_Category__c == 'Cyber Security & Data Protection') {
          templateDeveloperName = isAnswer1Yes
            ? 'Vendor_Corrective_Actions_Cyber_S_Yes_Flow_1774612584345'
            : 'Cyber_Security_1771916471123';
        } else {
          // Only these categories are supported when Vendor_Request__c is null
          return;
        }
 
        List<EmailTemplate> templateListForTeams = EmailTemplateSelector.newInstance()
          .selectByDeveloperName(
            new Set<String>{ templateDeveloperName },
            VenlinkDatabase.getWithoutSharingInstance()
          );
 
        if (templateListForTeams.isEmpty()) {
          return;
        }
 
        EmailTemplate teamTemplate = templateListForTeams[0];
 
        Messaging.SingleEmailMessage teamEmailMessage;
        try {
          teamEmailMessage = Messaging.renderStoredEmailTemplate(
            teamTemplate.Id,
            null,
            issueRecord.Id
          );
        } catch (Exception exTemplate) {
          return;
        }
 
        String teamTemplateHtmlBody = teamEmailMessage.getHTMLBody();
        String portalURLForTeams = Cust_KeyValueHelper.getTextValue('PortalURL');
 
        // Resolve fallback client (parent) account name (used for Health & Safety
        // and as a backup if we can't find a specific client Account name)
        String clientAccountNameForTeams = '';
        if (vendorAccount.Client_Account__r != null &&
            String.isNotBlank(vendorAccount.Client_Account__r.Name)) {
          clientAccountNameForTeams = vendorAccount.Client_Account__r.Name;
        } else if (vendorAccount.Client_Account__c != null) {
          List<Account> clientAccountsForTeams = AccountSelector.newInstance()
            .selectByIds(
              new Set<Id>{ vendorAccount.Client_Account__c },
              VenlinkDatabase.getWithoutSharingInstance()
            );
          if (!clientAccountsForTeams.isEmpty() &&
              String.isNotBlank(clientAccountsForTeams[0].Name)) {
            clientAccountNameForTeams = clientAccountsForTeams[0].Name;
          }
        }
 
        if (teamTemplateHtmlBody != null) {
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('{BaseURL}', portalURLForTeams != null ? portalURLForTeams : '');
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[ISSUE_TYPE]', issueRecord.Issue_Type__c != null ? issueRecord.Issue_Type__c : '');
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[ISSUE_CATEGORY]', issueRecord.Issue_Category__c != null ? issueRecord.Issue_Category__c : '');
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[VENDOR_NAME]', vendorAccount.Name != null ? vendorAccount.Name : '');
          // IMPORTANT: do NOT replace [CLIENT_ACCOUNT_NAME] here; we'll do it
          // per-client-account for Cyber Security, and once for Health & Safety
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[ISSUE_SUBJECT]', issueRecord.Subject__c != null ? issueRecord.Subject__c : '');
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[ISSUE_ID]', issueRecord.Id);
          teamTemplateHtmlBody = teamTemplateHtmlBody.replace('[ACCOUNT_ID]', vendorAccount.Id);
        }
 
        // Send emails differently for Cyber Security vs Health & Safety
        if (issueRecord.Issue_Category__c == 'Cyber Security & Data Protection') {
          // One email per client Account, with its own name and recipients
          List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
          for (Id clientAccId : cyberEmailsByClientAccount.keySet()) {
            List<String> emailsForClient = cyberEmailsByClientAccount.get(clientAccId);
            if (emailsForClient == null || emailsForClient.isEmpty()) {
              continue;
            }
 
            String clientNameForThisEmail = '';
            if (cyberClientAccountNamesById.containsKey(clientAccId)) {
              clientNameForThisEmail = cyberClientAccountNamesById.get(clientAccId);
            } else {
              clientNameForThisEmail = clientAccountNameForTeams;
            }
 
            String htmlBodyForThisClient = teamTemplateHtmlBody;
            if (htmlBodyForThisClient != null) {
              htmlBodyForThisClient = htmlBodyForThisClient.replace('[CLIENT_ACCOUNT_NAME]', clientNameForThisEmail);
            }
 
                        String subjectForThisClient = teamEmailMessage.getSubject();
                        if (subjectForThisClient != null) {
                            subjectForThisClient = subjectForThisClient.replace('[CLIENT_ACCOUNT_NAME]', clientNameForThisEmail);
                            subjectForThisClient = subjectForThisClient.replace('[VENDOR_NAME]', vendorAccount.Name != null ? vendorAccount.Name : '');
                        }
            Messaging.SingleEmailMessage emailPerClient = new Messaging.SingleEmailMessage();
            emailPerClient.setSubject(subjectForThisClient);
            emailPerClient.setHtmlBody(htmlBodyForThisClient);
            emailPerClient.setToAddresses(emailsForClient);
            emailPerClient.setWhatId(issueRecord.Id);
            emailPerClient.setSaveAsActivity(true);
            emailPerClient.setOrgWideEmailAddressId(getSupportFromEmailAddress());
 
            emailsToSend.add(emailPerClient);
          }
 
          if (!emailsToSend.isEmpty()) {
            Messaging.sendEmail(emailsToSend);
          }
        } else {
          // Health & Safety path: one email per client Account, same as
          // Cyber Security, but using the Health_and_Safety recipients
          List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
          for (Id clientAccId : healthEmailsByClientAccount.keySet()) {
            List<String> emailsForClient = healthEmailsByClientAccount.get(clientAccId);
            if (emailsForClient == null || emailsForClient.isEmpty()) {
              continue;
            }
 
            String clientNameForThisEmail = '';
            if (cyberClientAccountNamesById.containsKey(clientAccId)) {
              clientNameForThisEmail = cyberClientAccountNamesById.get(clientAccId);
            } else {
              clientNameForThisEmail = clientAccountNameForTeams;
            }
 
            String htmlBodyForThisClient = teamTemplateHtmlBody;
            if (htmlBodyForThisClient != null) {
              htmlBodyForThisClient = htmlBodyForThisClient.replace('[CLIENT_ACCOUNT_NAME]', clientNameForThisEmail);
            }
 
            String subjectForThisClient = teamEmailMessage.getSubject();
            if (subjectForThisClient != null) {
                subjectForThisClient = subjectForThisClient.replace('[CLIENT_ACCOUNT_NAME]', clientNameForThisEmail);
                subjectForThisClient = subjectForThisClient.replace('[VENDOR_NAME]', vendorAccount.Name != null ? vendorAccount.Name : '');
            }

            Messaging.SingleEmailMessage emailPerClient = new Messaging.SingleEmailMessage();
            emailPerClient.setSubject(subjectForThisClient);
            emailPerClient.setHtmlBody(htmlBodyForThisClient);
            emailPerClient.setToAddresses(emailsForClient);
            emailPerClient.setWhatId(issueRecord.Id);
            emailPerClient.setSaveAsActivity(true);
            emailPerClient.setOrgWideEmailAddressId(getSupportFromEmailAddress());
 
            emailsToSend.add(emailPerClient);
          }
 
          //Fallback: if for some reason we didn't group by client account,
          //send a single email to all recipients using the fallback name
          if (!emailsToSend.isEmpty()) {
            Messaging.sendEmail(emailsToSend);
          } else if (!recipientEmailAddresses.isEmpty()) {
            String finalHtmlBody = teamTemplateHtmlBody;
            if (finalHtmlBody != null) {
              finalHtmlBody = finalHtmlBody.replace('[CLIENT_ACCOUNT_NAME]', clientAccountNameForTeams);
            }
 
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject(teamEmailMessage.getSubject());
            email.setHtmlBody(finalHtmlBody);
            email.setToAddresses(recipientEmailAddresses);
            email.setWhatId(issueRecord.Id);
            email.setSaveAsActivity(true);
            email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
 
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
          }
        }
        return;
      }

            
            // SCENARIO 2: Vendor account HAS a vendor request (normal flow)
            // Get the vendor request to find the requester
            List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
                .selectById(
                    new Set<Id>{ vendorAccount.Vendor_Request__c },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            
            if (vendorRequests.isEmpty()) {
                return;
            }
            
            Vendor_Request__c vendorRequest = vendorRequests[0];
            
            // Always set vendor name from vendor account
            String vendorName = vendorAccount.Name != null ? vendorAccount.Name : '';
            
            // Get vendor primary contact name for template replacement
            String vendorPrimaryContactName = 'Vendor Contact';
            List<AccountContactRelation> primaryContactRelations = AccountContactRelationSelector.newInstance()
                .getAccountContactFromVendorIdAndContactType(
                    new Set<Id>{ vendorAccount.Id },
                    new Set<String>{ 'Primary' },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            
            if (!primaryContactRelations.isEmpty() && primaryContactRelations[0].Contact != null) {
                vendorPrimaryContactName = primaryContactRelations[0].Contact.Name;
            }
            
            // Get client account name for template replacement
            String clientAccountName = '';
            if (vendorRequest.Client_Account__c != null) {
                List<Account> clientAccounts = AccountSelector.newInstance()
                    .selectByIds(
                        new Set<Id>{ vendorRequest.Client_Account__c },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                if (!clientAccounts.isEmpty()) {
                    clientAccountName = clientAccounts[0].Name;
                }
            }
            
            // Determine recipient email addresses
            List<String> recipientEmailAddresses = new List<String>();
            String vendorDisplayName = vendorAccount.Name;
            
            // Initialize isInsuranceRelatedIssue variable for later use
            Boolean isInsuranceRelatedIssue = false;
            
            // Initialize primaryContactName for template replacement
            // String primaryContactName = '';
            

            
            
            // PRIORITY 1: Check for conflict of interest issues first - always send to ONLY legal team with Legal permission
            if (issueRecord.Issue_Type__c == 'Conflict of Interest' ||
                issueRecord.Issue_Category__c == 'Legal' || 
                issueRecord.Issue_Category__c == 'Conflict of Interest' ||
                (issueRecord.Issue_Type__c != null && issueRecord.Issue_Type__c.containsIgnoreCase('Conflict'))) {
                
                System.debug('Processing Conflict of Interest issue - Issue Type: ' + issueRecord.Issue_Type__c + ', Category: ' + issueRecord.Issue_Category__c);
                
                // Get users with Legal permission only for conflict of interest issues
                List<User> legalUsers = getActiveUsersForGroup(
                    'Legal_Team_Approval_Queue_Name',
                    String.valueOf(vendorRequest.Client_Account__c)
                );
                
                if (!legalUsers.isEmpty()) {
                    vendorDisplayName = 'Legal Team';
                    for (User user : legalUsers) {
                        if (String.isNotBlank(user.Email)) {
                            recipientEmailAddresses.add(user.Email);
                            System.debug('Adding Legal permission user to recipients: ' + user.Name + ' - ' + user.Email);
                        }
                    }
                    System.debug('Conflict of Interest issue - sending email to Legal Team ONLY. Recipients: ' + recipientEmailAddresses);
                } else {
                    System.debug('WARNING: No users with Legal permission found for conflict of interest issue. No email will be sent.');
                }
                // No fallback - if no legal users exist, no email will be sent for conflict of interest issues
            }
            // PRIORITY 2: Special handling for Primary Insurance Agent and Insurance category issues
            else {
                isInsuranceRelatedIssue = (issueRecord.Issue_Category__c == 'Missing Onboarding Documents' && 
                                                (issueRecord.Issue_Type__c == 'Deposit Slip' || 
                                                    issueRecord.Issue_Type__c == 'W9' || 
                                                    issueRecord.Issue_Type__c == 'Pricing'));
                if (isInsuranceRelatedIssue) {
                    // For insurance-related issues, always send to vendor primary contact
                    if (!primaryContactRelations.isEmpty() && 
                        primaryContactRelations[0].Contact != null && 
                        String.isNotBlank(primaryContactRelations[0].Contact.Email)) {
                        recipientEmailAddresses.add(primaryContactRelations[0].Contact.Email);
                        vendorDisplayName = vendorPrimaryContactName;
                    }
                }
                else {
                    // Send email to requester (customer) or specialized users based on issue category
                    
                    // Check for IRS/Bank Verification first (before default logic)
                    if (issueRecord.Issue_Category__c == 'Vendor Onboarding Assessments' && 
                            issueRecord.Issue_Type__c == 'Bank Verification') {
                        List<User> accountingUser = getActiveUsersForGroup(
                            'Account_Team_Approval_Queue_Name',
                            String.valueOf(vendorRequest.Client_Account__c)
                        );
                        if (!accountingUser.isEmpty()) {
                            vendorDisplayName = 'Accounting Team';
                            for (User user : accountingUser) {
                                recipientEmailAddresses.add(user.Email);
                            }
                        }
                    }
                    else if (issueRecord.Issue_Category__c == 'Vendor Onboarding Assessments' && 
                            issueRecord.Issue_Type__c == 'IRS Verification') {
                        List<User> accountingUser = getActiveUsersForGroup(
                            'Account_Team_Approval_Queue_Name',
                            String.valueOf(vendorRequest.Client_Account__c)
                        );
                        if (!accountingUser.isEmpty()) {
                            vendorDisplayName = 'Accounting Team';
                            for (User user : accountingUser) {
                                recipientEmailAddresses.add(user.Email);
                            }
                        }
                    }
                }
            } // Close the else block for non-conflict-of-interest issues
            
            // if (recipientEmailAddresses.isEmpty()) {
            //     return;
            // }
            
            // Determine email template developer name based on issue category and recipient type
            String templateDeveloperName = '';
            
            // 1. Conflict of Interest Issues - use the internal Legal Team template
            if (issueRecord.Issue_Type__c == 'Conflict of Interest' ||
                issueRecord.Issue_Category__c == 'Legal' ||
                issueRecord.Issue_Category__c == 'Conflict of Interest' ||
                (issueRecord.Issue_Type__c != null && issueRecord.Issue_Type__c.containsIgnoreCase('Conflict'))) {
                // Internal template addressed to Legal Team
                templateDeveloperName = 'Override_Conflict_of_Interest_Issue_Created_Customer_1770897441730';
                System.debug('Using conflict of interest template for legal team: ' + templateDeveloperName);
            }
            // 2. Missing Contact Information — Primary Insurance Agent
            else if (issueRecord.Issue_Type__c == 'Missing Primary Contact' && 
                    issueRecord.Issue_Category__c == 'Missing Contact Information') {
                // Always use the same template for vendor primary contact
                templateDeveloperName = 'Issue_Created_1759762858347';
            }
            // 2. Insurance Category — Missing Agent Types
            else if (issueRecord.Issue_Category__c == 'Insurance' &&
                        issueRecord.Issue_Type__c == 'Missing Secondary Insurance Agent'
                        && vendorAccount.Answer_1__c == 'Yes') {
                templateDeveloperName = 'Missing_Secondary_Insurance_Agent_Email_1773139471607';
                String templateHtmlBody = '';
                templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : ''
                    );
                
                // Get primary contact email AND name for this vendor
                List<AccountContactRelation> primaryContact = AccountContactRelationSelector.newInstance()
                    .getAccountContactFromVendorIdAndContactType(
                        new Set<Id>{ issueRecord.Vendor_Account__c },
                        new Set<String>{ 'Primary' },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                if (!primaryContact.isEmpty() && primaryContact[0].Contact != null) {
                    // Update vendorPrimaryContactName for template replacement
                    if (String.isNotBlank(primaryContact[0].Contact.Name)) {
                        vendorPrimaryContactName = primaryContact[0].Contact.Name;
                    }
                    // ✅ Get Insurance Team Users
                List<User> insuranceUsers = getActiveUsersForGroup(
                    'Insurance_Team_Approval_Queue_Name',
                    String.valueOf(vendorRequest.Client_Account__c)
                );

                if (!insuranceUsers.isEmpty()) {
                    vendorDisplayName = 'Insurance Team';
                    for (User user : insuranceUsers) {
                        recipientEmailAddresses.add(user.Email);
                    }
                }
                    // Add contact email to recipients
                    if (String.isNotBlank(primaryContact[0].Contact.Email)) {
                        recipientEmailAddresses.add(primaryContact[0].Contact.Email);
                    }
                }
            }

            else if (issueRecord.Issue_Category__c == 'Insurance' && 
                    issueRecord.Issue_Type__c == 'Missing Primary Insurance Agent'
                        && vendorAccount.Answer_1__c == 'Yes') {
                templateDeveloperName = 'Missing_Primary_Insurance_Agent_Email_1773138869983';
                String templateHtmlBody = '';
                templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : ''
                    );
                
                // Get primary contact email AND name for this vendor
                List<AccountContactRelation> primaryContact = AccountContactRelationSelector.newInstance()
                    .getAccountContactFromVendorIdAndContactType(
                        new Set<Id>{ issueRecord.Vendor_Account__c },
                        new Set<String>{ 'Primary' },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                if (!primaryContact.isEmpty() && primaryContact[0].Contact != null) {
                    // Update vendorPrimaryContactName for template replacement
                    if (String.isNotBlank(primaryContact[0].Contact.Name)) {
                        vendorPrimaryContactName = primaryContact[0].Contact.Name;
                    }
                    // ✅ Get Insurance Team Users
                List<User> insuranceUsers = getActiveUsersForGroup(
                    'Insurance_Team_Approval_Queue_Name',
                    String.valueOf(vendorRequest.Client_Account__c)
                );

                if (!insuranceUsers.isEmpty()) {
                    vendorDisplayName = 'Insurance Team';
                    for (User user : insuranceUsers) {
                        recipientEmailAddresses.add(user.Email);
                    }
                }
                    // Add contact email to recipients
                    if (String.isNotBlank(primaryContact[0].Contact.Email)) {
                        recipientEmailAddresses.add(primaryContact[0].Contact.Email);
                    }
                }
            }

            else if (issueRecord.Issue_Category__c == 'Insurance' && 
                    issueRecord.Issue_Type__c == 'Missing Primary Insurance Agent'
                        && vendorAccount.Answer_1__c == 'No') {
                templateDeveloperName = 'Missing_Primary_Insurance_Agent_No_Flow_1773149173436';
                String templateHtmlBody = '';
                // String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                // templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL);
                templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : ''
                    );
                
                // Get primary contact email AND name for this vendor
                List<AccountContactRelation> primaryContact = AccountContactRelationSelector.newInstance()
                    .getAccountContactFromVendorIdAndContactType(
                        new Set<Id>{ issueRecord.Vendor_Account__c },
                        new Set<String>{ 'Primary' },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                if (!primaryContact.isEmpty() && primaryContact[0].Contact != null) {
                    // Update vendorPrimaryContactName for template replacement
                    if (String.isNotBlank(primaryContact[0].Contact.Name)) {
                        vendorPrimaryContactName = primaryContact[0].Contact.Name;
                    }
                    // Add contact email to recipients
                    if (String.isNotBlank(primaryContact[0].Contact.Email)) {
                        recipientEmailAddresses.add(primaryContact[0].Contact.Email);
                    }
                }
            }
            else if (issueRecord.Issue_Category__c == 'Insurance' && 
                    issueRecord.Issue_Type__c == 'Missing Secondary Insurance Agent'
                        && vendorAccount.Answer_1__c == 'No') {
                templateDeveloperName = 'Missing_Secondary_Insurance_Agent_Vendor_Email_1773143125189';
                String templateHtmlBody = '';
                // String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                
                templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : ''
                    );
                
                // Get primary contact email AND name for this vendor
                List<AccountContactRelation> primaryContact = AccountContactRelationSelector.newInstance()
                    .getAccountContactFromVendorIdAndContactType(
                        new Set<Id>{ issueRecord.Vendor_Account__c },
                        new Set<String>{ 'Primary' },
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
                
                if (!primaryContact.isEmpty() && primaryContact[0].Contact != null) {
                    // Update vendorPrimaryContactName for template replacement
                    if (String.isNotBlank(primaryContact[0].Contact.Name)) {
                        vendorPrimaryContactName = primaryContact[0].Contact.Name;
                    }
                    // Add contact email to recipients
                    if (String.isNotBlank(primaryContact[0].Contact.Email)) {
                        recipientEmailAddresses.add(primaryContact[0].Contact.Email);
                    }
                }
            }
            
            else if (issueRecord.Issue_Category__c == 'Vendor Onboarding Assessments' && 
                    issueRecord.Issue_Type__c == 'Bank Verification') {
                templateDeveloperName = 'Vendor_Onboarding_Review_Bank_Authorization_Issues';
            }
            else if (issueRecord.Issue_Category__c == 'Vendor Onboarding Assessments' && 
                    issueRecord.Issue_Type__c == 'IRS Verification') {
                templateDeveloperName = 'Vendor_Onboarding_Review_IRS_Verification_Issues';
            }

            else if (issueRecord.Issue_Category__c == 'Due Diligence' && 
                (issueRecord.Issue_Type__c == 'Business Registration/Entity Verification' ||  
                    issueRecord.Issue_Type__c == 'Permitting and Regulatory' || 
                    issueRecord.Issue_Type__c == 'Professional Licenses' || 
                    issueRecord.Issue_Type__c == 'Transportation' || 
                    issueRecord.Issue_Type__c == 'Ownership and Management Structure' ||
                    issueRecord.Issue_Type__c == 'Sanction and Watchlist Screening' || 
                    issueRecord.Issue_Type__c == 'Open Source Inquiries' || 
                    issueRecord.Issue_Type__c == 'Credit Worthiness' || 
                    issueRecord.Issue_Type__c == 'Financial Statement Review' || 
                    issueRecord.Issue_Type__c == 'Uncategorized')) {

                // ✅ Set Template
                templateDeveloperName = 'Review_Due_Diligence_Issues_Email_1772210504576';

                // ✅ Get Security Team Users
                List<User> securityUsers = getActiveUsersForGroup(
                    'Security_Team_Approval_Queue_Name',
                    String.valueOf(vendorRequest.Client_Account__c)
                );

                if (!securityUsers.isEmpty()) {
                    vendorDisplayName = 'Security Team';
                    for (User user : securityUsers) {
                        recipientEmailAddresses.add(user.Email);
                    }
                }
            }
            
            else if (issueRecord.Issue_Category__c == 'Missing Onboarding Documents' && 
                    (issueRecord.Issue_Type__c == 'Deposit Slip' || 
                        issueRecord.Issue_Type__c == 'W9'|| 
                        issueRecord.Issue_Type__c == 'Pricing')) {
                templateDeveloperName = 'Vendor_Registration_Help_Missing_Onboarding_Documents_Customer_1771855521929';
            }
            // 3. All Other Issues
            else {
                templateDeveloperName = 'Override_Conflict_of_Interest_Issue_Created_Customer_1770897441730';
            }
            
            // Get the email template
            List<EmailTemplate> templateList = EmailTemplateSelector.newInstance()
                .selectByDeveloperName(
                    new Set<String>{ templateDeveloperName },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            
            if (templateList.isEmpty()) {
                return;
            }
            
            EmailTemplate template = templateList[0];
            // Render the email template
            
            Messaging.SingleEmailMessage emailMessage;
            try {
                Id targetContactId = vendorRequest.CreatedById;
                if (isInsuranceRelatedIssue && !primaryContactRelations.isEmpty()) {
                    targetContactId = primaryContactRelations[0].ContactId;
                }
            
                emailMessage = Messaging.renderStoredEmailTemplate(
                    template.Id,
                    targetContactId,
                    issueRecord.Id
                );
            } catch (Exception templateEx) {
                return;
            }
            
            String templateHtmlBody = emailMessage.getHTMLBody();
           templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_ID]', vendorAccount.Id);

            String portalURL;
            Boolean isNoFlowInsuranceIssue = (vendorAccount.Answer_1__c == 'No' && 
                issueRecord.Issue_Category__c == 'Insurance' &&
                (issueRecord.Issue_Type__c == 'Missing Primary Insurance Agent' ||
                 issueRecord.Issue_Type__c == 'Missing Secondary Insurance Agent' ||
                 issueRecord.Issue_Type__c == 'Expired Certificate of Insurance (COI)' ||
                 issueRecord.Issue_Type__c == 'Non-compliant Certificate of Insurance (COI)' ||
                 issueRecord.Issue_Type__c == 'No Insurance on File' ||
                 issueRecord.Issue_Type__c == 'No Risk Assessment on File'));
            
            Boolean isConflictOfInterest = (issueRecord.Issue_Type__c == 'Conflict of Interest' ||
                issueRecord.Issue_Category__c == 'Legal' ||
                issueRecord.Issue_Category__c == 'Conflict of Interest' ||
                (issueRecord.Issue_Type__c != null && issueRecord.Issue_Type__c.containsIgnoreCase('Conflict')));
          
            if (isConflictOfInterest) {
                portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
            } else if (isNoFlowInsuranceIssue) {
                portalURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
            } else {
                portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
            }
            
            // Replace template placeholders with actual values
            if (templateHtmlBody != null) {
                templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL != null ? portalURL : '');
                templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_ID]', vendorAccount.Id);
                templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL != null ? portalURL : '');
                templateHtmlBody = templateHtmlBody.replace('[ISSUE_TYPE]', issueRecord.Issue_Type__c != null ? issueRecord.Issue_Type__c : '');
                templateHtmlBody = templateHtmlBody.replace('[ISSUE_CATEGORY]', issueRecord.Issue_Category__c != null ? issueRecord.Issue_Category__c : '');
                templateHtmlBody = templateHtmlBody.replace('[VENDOR_NAME]', vendorAccount.Name != null ? vendorAccount.Name : '');
                templateHtmlBody = templateHtmlBody.replace('[ISSUE_SUBJECT]', issueRecord.Subject__c != null ? issueRecord.Subject__c : '');
                templateHtmlBody = templateHtmlBody.replace('[ISSUE_ID]', issueRecord.Id);
                templateHtmlBody = templateHtmlBody.replace('[REQUESTER_NAME]', vendorRequest.CreatedBy.Name != null ? vendorRequest.CreatedBy.Name : 'Requester');
                templateHtmlBody = templateHtmlBody.replace('[PRIMARY_CONTACT_NAME]', String.isNotBlank(vendorPrimaryContactName) ? vendorPrimaryContactName : 'Primary Contact');
                templateHtmlBody = templateHtmlBody.replace('[VENDOR_ACCOUNT_NAME]', String.isNotBlank(vendorName) ? vendorName : 'Vendor Account');
                templateHtmlBody = templateHtmlBody.replace('[VENDOR_PRIMARY_CONTACT_NAME]', String.isNotBlank(vendorDisplayName) ? vendorDisplayName : 'Vendor Contact');  
                templateHtmlBody = templateHtmlBody.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
                // registrationUrl logic for Vendor_Onboarding_Review_Bank_Authorization_Issues
                // if (templateDeveloperName == 'Vendor_Registration_Help_Missing_Onboarding_Documents_Customer_1771855521929') {
                //     if (vendorAccount.Answer_1__c == 'Yes') {
                //         templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', portalURL != null ? portalURL : '');
                //     } else {
                //         String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                //         templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL);
                //     }
                // } else {
                //     String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                //     templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL);
                // }
                 // registrationUrl logic
                // For Bank and IRS templates, always use BaseURL (portalURL)
             if (templateDeveloperName == 'Vendor_Onboarding_Review_Bank_Authorization_Issues' ||
    templateDeveloperName == 'Vendor_Onboarding_Review_IRS_Verification_Issues' ||
    templateDeveloperName == 'Override_Conflict_of_Interest_Issue_Created_Customer_1770897441730') {
    templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', portalURL != null ? portalURL : '');
}
                // For Missing Onboarding Documents, use conditional logic based on Answer_1__c
                else if (templateDeveloperName == 'Vendor_Registration_Help_Missing_Onboarding_Documents_Customer_1771855521929') {
                    if (vendorAccount.Answer_1__c == 'Yes') {
                        templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', portalURL != null ? portalURL : '');
                    } else {
                        String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                        templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL);
                    }
                }
                else if (templateDeveloperName == 'Missing_Primary_Insurance_Agent_No_Flow_1773149173436' ||
                         templateDeveloperName == 'Missing_Secondary_Insurance_Agent_Vendor_Email_1773143125189') {
                    String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                    templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL != null ? rubyBaseURL : '');
                }
                else {
                    String rubyBaseURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
                    templateHtmlBody = templateHtmlBody.replace('{registrationUrl}', rubyBaseURL);
                }
                
                if (issueRecord.Issue_Category__c == 'Cyber Security & Data Protection' || 
                    issueRecord.Issue_Category__c == 'Health and Safety') {
                    templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : ''
                    );
                    templateHtmlBody = templateHtmlBody.replace(
                        '[VENDOR_PRIMARY_CONTACT_NAME]',
                        String.isNotBlank(vendorDisplayName) ? vendorDisplayName : vendorDisplayName
                    );
                    // Also replace any greeting placeholders with team name
                    if (String.isNotBlank(vendorDisplayName)) {
                        templateHtmlBody = templateHtmlBody.replace('Hi ' + vendorRequest.CreatedBy.Name, 'Hi ' + vendorDisplayName);
                        templateHtmlBody = templateHtmlBody.replace('Hi ' + vendorPrimaryContactName, 'Hi ' + vendorDisplayName);
                    }
                }
                
                // Health and Safety specific placeholders
                if (issueRecord.Issue_Category__c == 'Health and Safety') {
                    // Get TRIR and SSQ scores from the vendor account's assessment data
                    String trirScore = '';
                    String ssqScore = '';
                    
                    // Try to get scores from related assessment if available
                    if (issueRecord.Assessment__c != null) {
                        try {
                            List<Assessments__c> assessments = AssessmentSelector.newInstance()
                                .selectByIds(new Set<Id>{ issueRecord.Assessment__c }, VenlinkDatabase.getWithoutSharingInstance());
                            if (!assessments.isEmpty()) {
                                trirScore = assessments[0].TRIR_Score__c != null ? assessments[0].TRIR_Score__c : '';
                                ssqScore = assessments[0].SSQ_Score__c != null ? String.valueOf(assessments[0].SSQ_Score__c) : '';
                            }
                        } catch (Exception ex) {
                            System.debug('Could not retrieve assessment scores: ' + ex.getMessage());
                        }
                    }
                }
            }

            String templateSubjectBody = emailMessage.getSubject();
            templateSubjectBody = templateSubjectBody.replace(
                '[CLIENT_ACCOUNT_NAME]', 
                clientAccountName
            );
            templateSubjectBody = templateSubjectBody.replace(
                '[VENDOR_NAME]', 
                vendorAccount.Name != null ? vendorAccount.Name : ''
            );
            
            // Create and configure the email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject(templateSubjectBody);
            email.setHtmlBody(templateHtmlBody);
            email.setToAddresses(recipientEmailAddresses);
            email.setWhatId(issueRecord.Id);
            email.setSaveAsActivity(true);
            
            Id supportEmailId = getSupportFromEmailAddress();
            email.setOrgWideEmailAddressId(supportEmailId);
            
            // Add CC for Conflict of Interest issues
            if (issueRecord.Issue_Type__c == 'Conflict of Interest' ||
                issueRecord.Issue_Category__c == 'Legal' || 
                issueRecord.Issue_Category__c == 'Conflict of Interest') {
                String supportEmailAddress = Cust_KeyValueHelper.getTextValue('Support_Email');
                if (String.isNotBlank(supportEmailAddress)) {
                    email.setCcAddresses(new String[] { supportEmailAddress });
                }
            }
            
            // Add CC for Insurance issues - add requester to CC
            if (issueRecord.Issue_Category__c == 'Insurance' && 
                (issueRecord.Issue_Type__c == 'Missing Primary Insurance Agent' || 
                 issueRecord.Issue_Type__c == 'Missing Secondary Insurance Agent')) {
                if (vendorRequest.CreatedBy != null && String.isNotBlank(vendorRequest.CreatedBy.Email)) {
                    email.setCcAddresses(new String[] { vendorRequest.CreatedBy.Email });
                }
            }
            
            // Send the email
            try {
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                
                // Log successful email sending for conflict of interest issues
                if (issueRecord.Issue_Type__c == 'Conflict of Interest' ||
                    issueRecord.Issue_Category__c == 'Legal' || 
                    issueRecord.Issue_Category__c == 'Conflict of Interest' ||
                    (issueRecord.Issue_Type__c != null && issueRecord.Issue_Type__c.containsIgnoreCase('Conflict'))) {
                    System.debug('SUCCESS: Conflict of Interest email sent to Legal Team: ' + recipientEmailAddresses);
                } else {
                    System.debug('Email sent successfully for issue: ' + issueRecord.Issue_Type__c + ' to recipients: ' + recipientEmailAddresses);
                }
            } catch (Exception emailEx) {
                throw emailEx;
            }
            
        } catch (Exception e) {
            // Handle error silently or re-throw if needed
        }
    }

    /**
     * @description Gets the Support, Venlink org-wide email address ID
     * @return Id of the org-wide email address
     */
    private static Id getSupportFromEmailAddress() {
        return [
            SELECT Id
            FROM OrgWideEmailAddress
            WHERE DisplayName = 'Support, Venlink'
        ].Id;
    }

    /**
     * @description Gets active users for a specific group/permission based on client account
     * @param groupName The name of the group/permission to query
     * @param clientId The client account ID
     * @return List<User> List of active users with the specified permission
     */
    public static List<User> getActiveUsersForGroup(String groupName, String clientId) {
        String filterClause = '';
        if (groupName == 'Accounts_Payable_Permission') {
            filterClause = 'AND Contact.Accounts_Payable_Permission__c = true ';
        } else if (groupName == 'Vendor_Request_Approval_Queue_Name') {
            filterClause = 'AND Contact.Request_Approver_Permission__c = true';
        } else if (groupName == 'Insurance_Team_Approval_Queue_Name') {
            filterClause = ' AND Contact.Insurance_Permission__c = true';
        } else if (groupName == 'Legal_Team_Approval_Queue_Name') {
            filterClause = ' AND Contact.Legal_Permission__c = true';
        } else if (groupName == 'Security_Team_Approval_Queue_Name') {
            filterClause = ' AND Contact.Security_Permission__c = true';
        } else if (groupName == 'Account_Team_Approval_Queue_Name') {
            filterClause = ' AND Contact.Accounting_Permission__c = true';
        }

        return UserSelector.newInstance()
            .selectByAccountIdWithFilterClause(
                new Set<Id>{ clientId },
                filterClause,
                VenlinkDatabase.getWithoutSharingInstance()
            );
    }
}