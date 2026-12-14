public without sharing class DueDiligenceEmailHelper {
  public DueDiligenceEmailHelper() {
  }

  private static Id getSupportFromEmailAddress() {
    return [
      SELECT Id
      FROM OrgWideEmailAddress
      WHERE DisplayName = 'Support, Venlink'
    ]
    .Id;
  }

  private static List<Messaging.EmailFileAttachment> getHealthSafetyHandbookAttachment(Id clientAccountId) {
    List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
    
    if (clientAccountId == null) {
      return attachments;
    }

    try {
      List<ContentDocumentLink> cdLinks = [
        SELECT ContentDocumentId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :clientAccountId
        AND ContentDocument.Title LIKE '%Health%Safety%Handbook%'
        LIMIT 1
      ];

      if (!cdLinks.isEmpty()) {
        List<ContentVersion> versions = [
          SELECT VersionData, Title, FileExtension
          FROM ContentVersion
          WHERE ContentDocumentId = :cdLinks[0].ContentDocumentId
          AND IsLatest = true
          LIMIT 1
        ];

        if (!versions.isEmpty()) {
          Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
          attachment.setFileName(versions[0].Title + '.' + versions[0].FileExtension);
          attachment.setBody(versions[0].VersionData);
          attachments.add(attachment);
        }
      }
    } catch (Exception e) {
      System.debug('Error attaching Health & Safety Handbook: ' + e.getMessage());
    }

    return attachments;
  }

  public static void conductHealthAndSafetyAssessmentNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    String vendorPrimaryContactName = 'Vendor Contact';
    String primaryContactEmail;
    try {
      List<AccountContactRelation> primaryContactRelations = AccountContactRelationSelector.newInstance()
        .getAccountContactFromVendorIdAndContactType(
          new Set<Id>{ vendor.Id },
          new Set<String>{ 'Primary' },
          VenlinkDatabase.getWithoutSharingInstance()
        );

      if (!primaryContactRelations.isEmpty() &&
          primaryContactRelations[0].Contact != null) {
        if (String.isNotBlank(primaryContactRelations[0].Contact.Name)) {
          vendorPrimaryContactName = primaryContactRelations[0].Contact.Name;
        }
        if (String.isNotBlank(primaryContactRelations[0].Contact.Email)) {
          primaryContactEmail = primaryContactRelations[0].Contact.Email;
        }
      }
    } catch (Exception e) {
    }

    if (String.isBlank(primaryContactEmail) &&
        vendor.Vendor_Request__r != null &&
        vendor.Vendor_Request__r.CreatedBy != null &&
        String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Email)) {
      primaryContactEmail = vendor.Vendor_Request__r.CreatedBy.Email;
      if (String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Name)) {
        vendorPrimaryContactName = vendor.Vendor_Request__r.CreatedBy.Name;
      }
    }

    // When Answer_1__c == 'Yes', always send to Requestor (CreatedBy)
    if (vendor.Vendor_Request__r != null &&
        vendor.Vendor_Request__r.Answer_1__c == 'Yes' &&
        vendor.Vendor_Request__r.CreatedBy != null &&
        String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Email)) {
      primaryContactEmail = vendor.Vendor_Request__r.CreatedBy.Email;
      if (String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Name)) {
        vendorPrimaryContactName = vendor.Vendor_Request__r.CreatedBy.Name;
      }
    }

    if (String.isBlank(primaryContactEmail)) {
      return;
    }

    List<String> emailAddresses = new List<String>{ primaryContactEmail };

    List<EmailTemplate> templates = EmailTemplateSelector.newInstance()
      .selectByDeveloperName(
        new Set<String>{
          'Conduct_Health_and_Safety_Assessment_1771395484251'
        },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (templates.isEmpty()) {
      return;
    }
    EmailTemplate template = templates[0];

    Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
      template.Id,
      null,
      vendor.Id
    );
    String templateHtmlBody = emailMessage.getHTMLBody();
    String portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
    String registrationURL = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
    templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL != null ? portalURL : '');
    templateHtmlBody = templateHtmlBody.replace('[VENDOR_PRIMARY_CONTACT]', vendorPrimaryContactName);
    // When Answer_1__c == 'Yes', link points to customer portal account page
    if (vendor.Vendor_Request__r != null && vendor.Vendor_Request__r.Answer_1__c == 'Yes') {
      String accountLink = (portalURL != null ? portalURL : '') + '/Account/' + vendor.Id;
      templateHtmlBody = templateHtmlBody.replace('[registrationURL]', accountLink);
    } else {
      templateHtmlBody = templateHtmlBody.replace('[registrationURL]', registrationURL != null ? registrationURL : '');
    }
    templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_ID]', vendor.Id);

    String accountName = vendor != null ? vendor.Name : null;
    String clientAccountName;
    if (vendor != null) {
      if (vendor.Client_Account__r != null) {
        clientAccountName = vendor.Client_Account__r.Name;
      } else if (vendor.Client_Account__c != null) {
        List<Account> clientAccounts = AccountSelector.newInstance()
          .selectByIds(new Set<Id>{ vendor.Client_Account__c }, VenlinkDatabase.getWithoutSharingInstance());
        if (!clientAccounts.isEmpty()) {
          clientAccountName = clientAccounts[0].Name;
        }
      }
    }

    if (String.isNotBlank(accountName)) {
      templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateHtmlBody = templateHtmlBody.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    String templateSubject = emailMessage.getSubject();
    if (String.isNotBlank(accountName)) {
      templateSubject = templateSubject.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateSubject = templateSubject.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
    email.setSubject(templateSubject);
    email.setHtmlBody(templateHtmlBody);
    email.setToAddresses(emailAddresses);

    List<User> healthSafetyUsers = [
      SELECT Id, Name, Email
      FROM User
      WHERE Id IN (
        SELECT AssigneeId
        FROM PermissionSetAssignment
        WHERE PermissionSet.Name = 'Health_and_Safety'
      )
      AND IsActive = true
      AND Email != null
    ];

    List<String> healthSafetyCcAddresses = new List<String>();
    for (User hsUser : healthSafetyUsers) {
      if (String.isNotBlank(hsUser.Email)) {
        healthSafetyCcAddresses.add(hsUser.Email);
      }
    }
    if (!healthSafetyCcAddresses.isEmpty()) {
      email.setCcAddresses(healthSafetyCcAddresses);
    }

    List<Messaging.EmailFileAttachment> attachments = getHealthSafetyHandbookAttachment(vendor.Client_Account__c);
    if (!attachments.isEmpty()) {
      email.setFileAttachments(attachments);
    }

    email.setWhatId(vendor.Id);
    email.setSaveAsActivity(true);
    email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
  }

  public static void conductCyberSecurityAssessmentNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    String vendorPrimaryContactName = 'Vendor Contact';
    String primaryContactEmail;
    try {
      List<AccountContactRelation> primaryContactRelations = AccountContactRelationSelector.newInstance()
        .getAccountContactFromVendorIdAndContactType(
          new Set<Id>{ vendor.Id },
          new Set<String>{ 'Primary' },
          VenlinkDatabase.getWithoutSharingInstance()
        );

      if (!primaryContactRelations.isEmpty() &&
          primaryContactRelations[0].Contact != null) {
        if (String.isNotBlank(primaryContactRelations[0].Contact.Name)) {
          vendorPrimaryContactName = primaryContactRelations[0].Contact.Name;
        }
        if (String.isNotBlank(primaryContactRelations[0].Contact.Email)) {
          primaryContactEmail = primaryContactRelations[0].Contact.Email;
        }
      }
    } catch (Exception e) {
    }

    if (String.isBlank(primaryContactEmail) &&
        vendor.Vendor_Request__r != null &&
        vendor.Vendor_Request__r.CreatedBy != null &&
        String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Email)) {
      primaryContactEmail = vendor.Vendor_Request__r.CreatedBy.Email;
      if (String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Name)) {
        vendorPrimaryContactName = vendor.Vendor_Request__r.CreatedBy.Name;
      }
    }

    // When Answer_1__c == 'Yes', always send to Requestor (CreatedBy)
    if (vendor.Vendor_Request__r != null &&
        vendor.Vendor_Request__r.Answer_1__c == 'Yes' &&
        vendor.Vendor_Request__r.CreatedBy != null &&
        String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Email)) {
      primaryContactEmail = vendor.Vendor_Request__r.CreatedBy.Email;
      if (String.isNotBlank(vendor.Vendor_Request__r.CreatedBy.Name)) {
        vendorPrimaryContactName = vendor.Vendor_Request__r.CreatedBy.Name;
      }
    }

    if (String.isBlank(primaryContactEmail)) {
      return;
    }

    List<String> emailAddresses = new List<String>{ primaryContactEmail };

    List<EmailTemplate> templates = EmailTemplateSelector.newInstance()
      .selectByDeveloperName(
        new Set<String>{
          'Conduct_Cyber_Security_Assessment_1771416846743'
        },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (templates.isEmpty()) {
      return;
    }
    EmailTemplate template = templates[0];

    Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
      template.Id,
      null,
      vendor.Id
    );
    String templateHtmlBody = emailMessage.getHTMLBody();
    String portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
    String registrationURL  = Cust_KeyValueHelper.getTextValue('Ruby_Portal_URL');
    templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL != null ? portalURL : '');
    templateHtmlBody = templateHtmlBody.replace('[VENDOR_PRIMARY]', vendorPrimaryContactName);
    // When Answer_1__c == 'Yes', link points to customer portal account page
    if (vendor.Vendor_Request__r != null && vendor.Vendor_Request__r.Answer_1__c == 'Yes') {
      String accountLink = (portalURL != null ? portalURL : '') + '/Account/' + vendor.Id;
      templateHtmlBody = templateHtmlBody.replace('[registrationURL]', accountLink);
    } else {
      templateHtmlBody = templateHtmlBody.replace('[registrationURL]', registrationURL != null ? registrationURL : '');
    }
    templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_ID]', vendor.Id);
    String accountName = vendor != null ? vendor.Name : null;
    String clientAccountName;
    if (vendor != null) {
      if (vendor.Client_Account__r != null) {
        clientAccountName = vendor.Client_Account__r.Name;
      } else if (vendor.Client_Account__c != null) {
        List<Account> clientAccounts = AccountSelector.newInstance()
          .selectByIds(new Set<Id>{ vendor.Client_Account__c }, VenlinkDatabase.getWithoutSharingInstance());
        if (!clientAccounts.isEmpty()) {
          clientAccountName = clientAccounts[0].Name;
        }
      }
    }

    if (String.isNotBlank(accountName)) {
      templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateHtmlBody = templateHtmlBody.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    String templateSubject = emailMessage.getSubject();
    if (String.isNotBlank(accountName)) {
      templateSubject = templateSubject.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateSubject = templateSubject.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
    email.setSubject(templateSubject);
    email.setHtmlBody(templateHtmlBody);
    email.setToAddresses(emailAddresses);

    List<User> cyberSecurityUsers = [
      SELECT Id, Name, Email
      FROM User
      WHERE Id IN (
        SELECT AssigneeId
        FROM PermissionSetAssignment
        WHERE PermissionSet.Name = 'Cyber_Security'
      )
      AND IsActive = true
      AND Email != null
    ];

    List<String> cyberCcAddresses = new List<String>();
    for (User csUser : cyberSecurityUsers) {
      if (String.isNotBlank(csUser.Email)) {
        cyberCcAddresses.add(csUser.Email);
      }
    }
    if (!cyberCcAddresses.isEmpty()) {
      email.setCcAddresses(cyberCcAddresses);
    }

    email.setWhatId(vendor.Id);
    email.setSaveAsActivity(true);
    email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
  }

  public static void conductComprehensiveDueDiligenceNotification(
    Account vendor,
    List<User> usersToNotify
  ) {
    List<String> emailAddresses = new List<String>();
    
    // Only use Support_Email config value
    String supportEmail = Cust_KeyValueHelper.getTextValue('Support_Email');
    if (String.isNotBlank(supportEmail)) {
      emailAddresses.add(supportEmail);
    }

    if (emailAddresses.isEmpty()) {
      return;
    }

    List<EmailTemplate> templates = EmailTemplateSelector.newInstance()
      .selectByDeveloperName(
        new Set<String>{
          'Conduct_Comprehensive_Due_Dilligence_Investigation_1771395313189'
        },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (templates.isEmpty()) {
      return;
    }
    EmailTemplate template = templates[0];

    Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
      template.Id,
      null,
      vendor.Id
    );
    String templateHtmlBody = emailMessage.getHTMLBody();
    String portalURL = Cust_KeyValueHelper.getTextValue('PortalURL');
    String supportURL = Cust_KeyValueHelper.getTextValue('Support_Login_URL');
    templateHtmlBody = templateHtmlBody.replace('{BaseURL}', portalURL);
    templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_ID]', vendor.Id);
    templateHtmlBody = templateHtmlBody.replace('[SUPPORT_URL]', supportURL != null ? supportURL : '');


    String accountName = vendor != null ? vendor.Name : null;
    String clientAccountName;
    if (vendor != null) {
      if (vendor.Client_Account__r != null) {
        clientAccountName = vendor.Client_Account__r.Name;
      } else if (vendor.Client_Account__c != null) {
        List<Account> clientAccounts = AccountSelector.newInstance()
          .selectByIds(new Set<Id>{ vendor.Client_Account__c }, VenlinkDatabase.getWithoutSharingInstance());
        if (!clientAccounts.isEmpty()) {
          clientAccountName = clientAccounts[0].Name;
        }
      }
    }

    if (String.isNotBlank(accountName)) {
      templateHtmlBody = templateHtmlBody.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateHtmlBody = templateHtmlBody.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    String templateSubject = emailMessage.getSubject();
    if (String.isNotBlank(accountName)) {
      templateSubject = templateSubject.replace('[ACCOUNT_NAME]', accountName);
    }
    if (String.isNotBlank(clientAccountName)) {
      templateSubject = templateSubject.replace('[CLIENT_ACCOUNT_NAME]', clientAccountName);
    }

    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
    email.setSubject(templateSubject);
    email.setHtmlBody(templateHtmlBody);
    email.setToAddresses(emailAddresses);
    email.setWhatId(vendor.Id);
    email.setSaveAsActivity(true);
    email.setOrgWideEmailAddressId(getSupportFromEmailAddress());
    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
  }
}