public with sharing class VendorRegistrationHelper {
    /**
     * @description Processes vendor registration assessments including bank and IRS verification notifications
     * @param vendorAccountId The ID of the vendor account that was just created
     */
    public static void processVendorRegistrationAssessments(Id vendorAccountId) {
        // Query the vendor account with required fields
        List<Account> vendors = AccountSelector.newInstance()
            .selectByIds(
                new Set<Id>{ vendorAccountId },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        
        if (vendors.isEmpty()) {
            System.debug('Vendor account not found: ' + vendorAccountId);
            return;
        }
        
        Account vendor = vendors[0];
        
        // Trigger assessment notifications
        sendBankVerificationAssessmentNotification(vendor);
        sendIRSVerificationAssessmentNotification(vendor);
    }

    /**
     * @description Sends bank verification assessment email when vendor type requires bank verification
     * @param vendor The vendor account that was approved
     */
    private static void sendBankVerificationAssessmentNotification(Account vendor) {
        // --- Ensure all required data is present before sending email ---
        if (vendor.Vendor_Type__c == null) {
            System.debug('No Vendor_Type__c set on vendor. Skipping bank verification email.');
            return;
        }

        List<Vendor_Type__c> vendorTypes = [
            SELECT Id, Bank_Verification_Required__c
            FROM Vendor_Type__c 
            WHERE Id = :vendor.Vendor_Type__c
            LIMIT 1
        ];
        if (vendorTypes.isEmpty() || vendorTypes[0].Bank_Verification_Required__c != 'Yes') {
            System.debug('Bank verification not required for this vendor type. Skipping email.');
            return;
        }

        List<AccountContactRelation> primaryContacts = AccountContactRelationSelector.newInstance()
            .getAccountContactFromVendorIdAndContactType(
                new Set<Id>{ vendor.Id },
                new Set<String>{ 'Primary' },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (primaryContacts.isEmpty()) {
            System.debug('No primary contact found. Skipping bank verification email.');
            return;
        }

        String supportEmail = Cust_KeyValueHelper.getTextValue('Support_Email');
        if (String.isBlank(supportEmail)) {
            System.debug('Support email not configured. Skipping bank verification email.');
            return;
        }

        List<EmailTemplate> templates = EmailTemplateSelector.newInstance()
            .selectByDeveloperName(
                new Set<String>{
                    'Conduct_Bank_Verification_Assessment_Email_1771307484925'
                },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (templates.isEmpty()) {
            System.debug('Bank verification email template not found. Skipping email.');
            return;
        }
        EmailTemplate template = templates[0];
        // --- End required data checks ---

        Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
            template.Id,
            primaryContacts[0].ContactId,
            vendor.Id
        );
        String templateHtmlBody = emailMessage.getHTMLBody();
        String portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
        templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL);

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setSubject(emailMessage.getSubject());
        email.setHtmlBody(templateHtmlBody);
        email.setToAddresses(new List<String>{ supportEmail });
        email.setWhatId(vendor.Id);
        email.setSaveAsActivity(true);
        email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });

        System.debug('Bank verification assessment email sent to: ' + supportEmail);
        
        // Send bell notification to support users using dynamic metadata
        sendDynamicBellNotificationToSupportUsers(
            vendor.Id,
            'Bank_Verifiaction_Yes',
            vendor.Name
        );
        
    }

    /**
     * @description Sends IRS verification assessment email when vendor type requires IRS verification
     * @param vendor The vendor account that was approved
     */
    private static void sendIRSVerificationAssessmentNotification(Account vendor) {
        if (vendor.Vendor_Request__c == null) {
            return;
        }

        List<Vendor_Request__c> vendorRequests = VendorRequestSelector.newInstance()
            .selectById(
                new Set<Id>{ vendor.Vendor_Request__c },
                VenlinkDatabase.getWithoutSharingInstance()
            );
            
        if (vendorRequests.isEmpty() || 
            vendorRequests[0].Vendor_Type_Lkp__r == null ||
            vendorRequests[0].Vendor_Type_Lkp__r.IRS_Verification_Required__c != 'Yes') {
            return;
        }

        List<AccountContactRelation> primaryContacts = AccountContactRelationSelector.newInstance()
            .getAccountContactFromVendorIdAndContactType(
                new Set<Id>{ vendor.Id },
                new Set<String>{ 'Primary' },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (primaryContacts.isEmpty()) {
            return;
        }

        String supportEmail = Cust_KeyValueHelper.getTextValue('Support_Email');
        if (String.isBlank(supportEmail)) {
            return;
        }

        List<EmailTemplate> templates = EmailTemplateSelector.newInstance()
            .selectByDeveloperName(
                new Set<String>{
                    'Conduct_IRS_Verification_Email_1771307626117'
                },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (templates.isEmpty()) {
            return;
        }
        EmailTemplate template = templates[0];

        Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
            template.Id,
            primaryContacts[0].ContactId,
            vendor.Id
        );
        String templateHtmlBody = emailMessage.getHTMLBody();
        String portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
        templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL);

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setSubject(emailMessage.getSubject());
        email.setHtmlBody(templateHtmlBody);
        email.setToAddresses(new List<String>{ supportEmail });
        email.setWhatId(vendor.Id);
        email.setSaveAsActivity(true);
        email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
        
        // Send bell notification to support users using dynamic metadata
        sendDynamicBellNotificationToSupportUsers(
            vendor.Id,
            'IRS_Verification_Yes',
            vendor.Name
        );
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
     * @description Sends bell notification to support users
     * @param targetId The ID of the target record
     * @param title The notification title
     * @param description The notification description
     * @param notificationDevName Optional developer name for custom notification template
     */
    private static void sendBellNotificationToSupportUsers(
        String targetId,
        String title,
        String description,
        String notificationDevName
    ) {
        try {
            List<User> supportUsers = getSupportUsers();
            
            if (supportUsers.isEmpty()) {
                return;
            }
            
            Set<String> supportUserIds = new Set<String>();
            for (User user : supportUsers) {
                supportUserIds.add(user.Id);
            }
            
            // Try to get custom notification template first
            String finalTitle = title;
            String finalDescription = description;
            
            if (String.isNotBlank(notificationDevName)) {
                try {
                    List<Customer_Portal_Bell_Notification__mdt> bellNotifications = 
                        Cust_BellNotificationSelector.newInstance()
                            .selectByDeveloperName(
                                new Set<String>{ notificationDevName },
                                VenlinkDatabase.getWithoutSharingInstance()
                            );
                    
                    if (!bellNotifications.isEmpty()) {
                        finalTitle = bellNotifications[0].Notification_Title__c;
                        finalDescription = bellNotifications[0].Notification_Description__c;
                    }
                } catch (Exception metadataEx) {
                }
            }
            
            Cust_BellNotificationService.sendNotification(
                new Cust_BellNotificationService.NotificationRequest(
                    targetId,
                    finalTitle,
                    finalDescription,
                    supportUserIds
                )
            );
                        
        } catch (Exception e) {
        }
    }
    
    /**
     * @description Gets active support users from VenLink_Support group with fallback to email matching
     * @return List<User> List of active support users
     */
    private static List<User> getSupportUsers() {
        List<User> supportUsers = new List<User>();
        
        try {
            // Get users from VenLink_Support group using selector
            List<GroupMember> groupMembers = GroupMemberSelector.newInstance()
                .selectQueueMembersByDeveloperName(
                    new Set<String>{ 'VenLink_Support' },
                    VenlinkDatabase.getWithoutSharingInstance()
                );
            
            if (!groupMembers.isEmpty()) {
                Set<Id> userIds = new Set<Id>();
                for (GroupMember gm : groupMembers) {
                    String userId = String.valueOf(gm.UserOrGroupId);
                    if (userId.startsWith('005')) { // User ID prefix
                        userIds.add(gm.UserOrGroupId);
                    }
                }
                
                if (!userIds.isEmpty()) {
                    supportUsers = UserSelector.newInstance()
                        .selectById(userIds, VenlinkDatabase.getWithoutSharingInstance());
                }
            }
        } catch (Exception groupEx) {
        }
        
        // If no group found, try to find internal users by matching support email
        if (supportUsers.isEmpty()) {
            String supportEmail = Cust_KeyValueHelper.getTextValue('Support_Email');
            
            if (String.isNotBlank(supportEmail)) {
                supportUsers = UserSelector.newInstance()
                    .selectActiveSystemAdministratorsByEmail(
                        supportEmail,
                        VenlinkDatabase.getWithoutSharingInstance()
                    );
            }
            
            // Final fallback - try to find users with VenLink Support User permission
            if (supportUsers.isEmpty()) {
                try {
                    List<PermissionSetAssignment> assignments = [
                        SELECT AssigneeId
                        FROM PermissionSetAssignment
                        WHERE PermissionSet.Name = 'VenLink_Support_User'
                        AND Assignee.IsActive = true
                    ];
                    
                    Set<Id> userIds = new Set<Id>();
                    for (PermissionSetAssignment psa : assignments) {
                        userIds.add(psa.AssigneeId);
                    }
                    
                    if (!userIds.isEmpty()) {
                        supportUsers = UserSelector.newInstance()
                            .selectById(userIds, VenlinkDatabase.getWithoutSharingInstance());
                    }
                } catch (Exception permEx) {
                }
            }
        }
        
        return supportUsers;
    }
    
    /**
     * @description Sends bell notification to support users using dynamic metadata
     * @param targetId The ID of the target record
     * @param metadataDeveloperName The developer name of the notification metadata
     * @param vendorName The vendor name to replace in the description
     */
    public static void sendDynamicBellNotificationToSupportUsers(
        String targetId,
        String metadataDeveloperName,
        String vendorName
    ) {
        try {
            List<User> supportUsers = getSupportUsers();
            
            if (supportUsers.isEmpty()) {
                System.debug('No support users found for bell notification');
                return;
            }
            
            Set<String> supportUserIds = new Set<String>();
            for (User user : supportUsers) {
                supportUserIds.add(user.Id);
            }
            
            // Query notification metadata dynamically
            String notificationTitle = 'Action Item: Assessment Required';
            String notificationDescription = 'Assessment required for vendor ' + vendorName;
            
            try {
                List<Customer_Portal_Bell_Notification__mdt> bellNotifications = [
                    SELECT Id, Notification_Title__c, Notification_Description__c
                    FROM Customer_Portal_Bell_Notification__mdt 
                    WHERE DeveloperName = :metadataDeveloperName
                    LIMIT 1
                ];
                
                if (!bellNotifications.isEmpty()) {
                    notificationTitle = bellNotifications[0].Notification_Title__c;
                    notificationDescription = bellNotifications[0].Notification_Description__c;
                    
                    // Replace {Name} placeholder with vendor name if it exists
                    if (String.isNotBlank(notificationDescription) && notificationDescription.contains('{Name}')) {
                        notificationDescription = notificationDescription.replace('{Name}', vendorName);
                    }
                } else {
                }
            } catch (Exception metadataEx) {
            }
            
            Cust_BellNotificationService.sendNotification(
                new Cust_BellNotificationService.NotificationRequest(
                    targetId,
                    notificationTitle,
                    notificationDescription,
                    supportUserIds
                )
            );     
        } catch (Exception e) {
        }
    }
}