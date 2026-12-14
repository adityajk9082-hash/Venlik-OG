/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class Cust_VendorContactHelper {
  public void addAgentForVendor(String vendorId, Set<Id> contactIds) {
    Account vendor = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];
    List<Contact> contacts = ContactSelector.newInstance()
      .selectById(contactIds, VenlinkDatabase.getWithoutSharingInstance());

    List<String> emails = new List<String>();
    for (Contact contact : contacts) {
      emails.add(contact.Email);
    }

    CertficialAPIIntegrationService.AddAgentWrapper addAgentWrapper = new CertficialAPIIntegrationService.AddAgentWrapper(
      vendor.Tax_ID_Number__c,
      vendor.Client_Account__r.Requestor_Id__c,
      emails
    );
    system.debug('### addAgentWrapper: ' + addAgentWrapper);
    CertficialAPIIntegrationService.processAddAgent(addAgentWrapper);

    // Old Contact.Active__c approach - commented out for ACR migration
    // for (Contact contact : contacts) {
    //   if (contact.Active__c == false) {
    //     contact.Active__c = true;
    //   }
    // }
    // update contacts;

    // New ACR approach - Update AccountContactRelation.IsActive instead of Contact.Active__c
    List<AccountContactRelation> acrToUpdate = AccountContactRelationSelector.newInstance()
      .getAccountContactFromVendorIdAndContactType(
        new Set<Id>{ vendorId },
        new Set<String>{ 'Insurance Broker' },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    for (AccountContactRelation acr : acrToUpdate) {
      if (contactIds.contains(acr.ContactId) && !acr.IsActive) {
        acr.IsActive = true;
      }
    }
    update acrToUpdate;
  }

  public void changeAgentForVendor(
    String vendorId,
    String newContactId,
    String oldContactId
  ) {
    system.debug('### changeAgentForVendor - vendorId: ' + vendorId);
    system.debug('### changeAgentForVendor - newContactId: ' + newContactId);
    system.debug('### changeAgentForVendor - oldContactId: ' + oldContactId);
    Account vendor = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];

    Contact newContact = ContactSelector.newInstance()
      .selectById(
        new Set<Id>{ newContactId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];
    Contact oldContact = ContactSelector.newInstance()
      .selectById(
        new Set<Id>{ oldContactId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];

    CertficialAPIIntegrationService.ChangeAgentWrapper changeAgentWrapper = new CertficialAPIIntegrationService.ChangeAgentWrapper(
      vendor.Tax_ID_Number__c,
      oldContact.Email,
      newContact.Email
    );
    system.debug('### changeAgentWrapper: ' + changeAgentWrapper);
    CertficialAPIIntegrationService.processChangeAgent(changeAgentWrapper);

    // Old Contact.Active__c approach - commented out for ACR migration
    // if (oldContact.Active__c == true) {
    //   oldContact.Active__c = false;
    //   update oldContact;
    // }
    //
    // if (newContact.Active__c == false) {
    //   newContact.Active__c = true;
    //   update newContact;
    // }

    // New ACR approach - Update AccountContactRelation.IsActive instead of Contact.Active__c
    List<AccountContactRelation> acrToUpdate = AccountContactRelationSelector.newInstance()
      .getAccountContactFromVendorIdAndContactType(
        new Set<Id>{ vendorId },
        new Set<String>{ 'Insurance Broker' },
        VenlinkDatabase.getWithoutSharingInstance()
      );

    for (AccountContactRelation acr : acrToUpdate) {
      if (acr.ContactId == oldContactId && acr.IsActive) {
        acr.IsActive = false;
      } else if (acr.ContactId == newContactId && !acr.IsActive) {
        acr.IsActive = true;
      }
    }
    update acrToUpdate;
  }

  public Map<String, Object> saveInsuranceBrokerContact(ContactWrapper contactWrapper) {
    try {
      // Check if this is association-only mode (for "Use Existing" functionality)
      if (contactWrapper.associationOnly == true) {
        return associateExistingInsuranceBroker(contactWrapper);
      }
      
      // Check if we're updating an existing contact
      Boolean isUpdate = String.isNotBlank(contactWrapper.contactId);
      
      if (isUpdate) {
        return updateInsuranceBrokerContact(contactWrapper);
      } else {
        return createInsuranceBrokerContact(contactWrapper);
      }
      
    } catch (Exception e) {
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Failed to save Insurance Broker contact: ' + e.getMessage()
      };
    }
  }


  public Map<String, Object> checkAcrOnSameVendorAccount(String email, String accountId) {
    try {
        List<Contact> contacts = ContactSelector.newInstance()
            .selectByEmailAndPersonAccount(
                new Set<String>{ email },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (contacts.isEmpty()) {
            return new Map<String, Object>{
                'status' => 'error',
                'message' => 'No contact found with this email.'
            };
        }
        Contact contact = contacts[0];
        List<AccountContactRelation> acrs = AccountContactRelationSelector.newInstance()
            .selectByAccountAndContactId(
                new Set<Id>{ accountId },
                new Set<Id>{ contact.Id },
                VenlinkDatabase.getWithoutSharingInstance()
            );
        if (!acrs.isEmpty()) {
            // Check if ANY ACR is Insurance Broker + Active
            for (AccountContactRelation acr : acrs) {
                if (acr.Contact_Type__c == 'Insurance Broker') {
                    return new Map<String, Object>{
                        'status' => 'error',
                        'message' => 'This Insurance Broker is already associated with this vendor account.'
                    };
                }
            }
            // Even if ACR exists, but NOT active or NOT Insurance Broker → still block
            return new Map<String, Object>{
                'status' => 'success',
                'message' => 'A relationship already exists between this contact and vendor account.'
            };
        }
        return new Map<String, Object>{
            'status' => 'success',
            'message' => 'No ACR found. You can proceed.'
        };
    } catch (Exception e) {
        return new Map<String, Object>{
            'status' => 'error',
            'message' => 'Failed to check ACR: ' + e.getMessage()
        };
    }
  }



  private Map<String, Object> createInsuranceBrokerContact(ContactWrapper contactWrapper) {
    try {
      // For Insurance Broker contacts, publish platform event to create Person Account
      Insurance_Broker_Account_Event__e insuranceBrokerAccountEvent = new Insurance_Broker_Account_Event__e();
      insuranceBrokerAccountEvent.FirstName__c = contactWrapper.firstName;
      insuranceBrokerAccountEvent.LastName__c = contactWrapper.lastName;
      insuranceBrokerAccountEvent.PersonEmail__c = contactWrapper.email;
      insuranceBrokerAccountEvent.AccountId__c = contactWrapper.accountId;
      insuranceBrokerAccountEvent.PersonPhone__c = contactWrapper.phone;
      insuranceBrokerAccountEvent.PersonTitle__c = contactWrapper.title;
      insuranceBrokerAccountEvent.IsActive__c = contactWrapper.isActive != null ? contactWrapper.isActive : true;
      EventBus.publish(insuranceBrokerAccountEvent);
      
      Map<String, List<String>> vendorEmailsMap = new Map<String, List<String>>();
      vendorEmailsMap.put(contactWrapper.accountId, new List<String>{ contactWrapper.email });
      System.enqueueJob(new CertificialAddAgentQueueable(vendorEmailsMap));
      
      return new Map<String, Object>{
        'status' => 'success',
        'message' => 'Insurance Broker contact created successfully.'
      };
      
    } catch (Exception e) {
      LogWrapper log = new LogWrapper();
      log.logType = 'Error Log';
      log.module = 'Cust_VendorContactHelper';
      log.method = 'createInsuranceBrokerContact';
      log.errorMessage = 'Error creating Insurance Broker contact: ' + e.getMessage();
      log.stackTrace = e.getStackTraceString();
      log.parameters = 'ContactWrapper=' + JSON.serialize(contactWrapper);
      LogController.createLog(log);
      
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Failed to create Insurance Broker contact: ' + e.getMessage()
      };
    }
  }

  private Map<String, Object> updateInsuranceBrokerContact(ContactWrapper contactWrapper) {
    try {
      // Get the existing contact to check if it's a Person Account contact
      List<Contact> contacts = ContactSelector.newInstance()
        .selectById(
          new Set<Id>{ contactWrapper.contactId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
        
      if (contacts.isEmpty()) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Contact not found.'
        };
      }
      
      Contact existingContact = contacts[0];
      
      // Insurance Broker contacts should be Person Account contacts
      if (existingContact.Account.Is_Person_Account__c) {
        // This is a Person Account contact - update Contact only (Person Account will auto-update)
        
        // Update the Contact record
        Contact contact = new Contact();
        contact.Id = contactWrapper.contactId;
        contact.FirstName = contactWrapper.firstName;
        contact.LastName = contactWrapper.lastName;
        contact.Email = contactWrapper.email;
        contact.Phone = contactWrapper.phone;
        contact.Title = contactWrapper.title;
        
        update contact;
        
      } else {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Insurance Broker contact is not a Person Account. Cannot update.'
        };
      }
      
      // Handle AccountContactRelation for vendor account (separate from contact's original account)
      String acrAccountId = String.isNotBlank(contactWrapper.vendorAccountId) ? 
                           contactWrapper.vendorAccountId : contactWrapper.accountId;
      
      List<AccountContactRelation> existingAcrs = AccountContactRelationSelector.newInstance()
        .selectByAccountAndContactId(
          new Set<Id>{ acrAccountId },
          new Set<Id>{ contactWrapper.contactId },
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (!existingAcrs.isEmpty()) {
        AccountContactRelation acr = existingAcrs[0];
        acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : false;
        acr.Contact_Type__c = 'Insurance Broker';
        update acr;
      } else {
        // Create new ACR for vendor account relationship
        AccountContactRelation acr = new AccountContactRelation();
        acr.ContactId = contactWrapper.contactId;
        acr.AccountId = acrAccountId;
        acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : true;
        acr.Contact_Type__c = 'Insurance Broker';
        insert acr;
      }
      
      return new Map<String, Object>{
        'status' => 'success',
        'message' => 'Insurance Broker contact updated successfully.',
        'success' => true,
        'contactId' => contactWrapper.contactId
      };
      
    } catch (DmlException e) {
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Failed to update Insurance Broker contact: ' + e.getMessage()
      };
    }
  }

  public Map<String, Object> getInsuranceBrokerContactForEdit(String vendorId, String contactId) {
    try {
      system.debug('### getInsuranceBrokerContactForEdit ------------- vendorId: ' + vendorId);
      // Query for the contact details using ContactSelector
      List<Contact> contacts = ContactSelector.newInstance()
        .selectById(
          new Set<Id>{ contactId },
          VenlinkDatabase.getWithoutSharingInstance()
        );

        system.debug('### contacts retrieved:----------- ' + contacts);
      
      if (contacts.isEmpty()) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Contact not found.'
        };
      }
      
      Contact contact = contacts[0];    
      // Query for AccountContactRelation using selector
      List<AccountContactRelation> acrs = AccountContactRelationSelector.newInstance()
        .selectByAccountAndContactId(
          new Set<Id>{ vendorId },
          new Set<Id>{ contactId },
          VenlinkDatabase.getWithoutSharingInstance()
        );

        system.debug('### acrs retrieved:----------- ' + acrs);
      
      AccountContactRelation acr = null;
      for (AccountContactRelation acrItem : acrs) {
        if (acrItem.Contact_Type__c == 'Insurance Broker') {
          acr = acrItem;
          break;
        }
      }
      
      if (acr == null) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Insurance Broker contact is not associated with this vendor account.'
        };
      }
      
      // Prepare contact data for editing
      Map<String, Object> contactData = new Map<String, Object>{
        'contactId' => contact.Id,
        'firstName' => contact.FirstName,
        'lastName' => contact.LastName,
        'email' => contact.Email,
        'phone' => contact.Phone,
        'title' => contact.Title,
        'accountId' => vendorId,
        'personAccountId' => contact.AccountId,
        'isActive' => acr.IsActive,
        'contactType' => acr.Contact_Type__c,
        'isInsuranceBroker' => true
      };
      system.debug('### contactData for edit:----------- ' + contactData);
      
      return new Map<String, Object>{
        'status' => 'success',
        'message' => 'Insurance Broker contact retrieved successfully.',
        'contactData' => contactData
      };
      
    } catch (Exception e) {
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Failed to retrieve Insurance Broker contact: ' + e.getMessage()
      };
    }
  }

  /**
   * Queueable class to handle Certificial API calls for adding agents
   */
  public class CertificialAddAgentQueueable implements Queueable, Database.AllowsCallouts {
    private Map<String, List<String>> vendorEmailsMap;

    public CertificialAddAgentQueueable(Map<String, List<String>> vendorEmailsMap) {
        this.vendorEmailsMap = vendorEmailsMap;
    }

    public void execute(QueueableContext context) {
        try {
            Set<Id> vendorIds = new Set<Id>();
            for (String vendorId : vendorEmailsMap.keySet()) {
                vendorIds.add(vendorId);
            }

            List<Account> vendorAccountsList = AccountSelector.newInstance()
                .selectByIds(vendorIds, VenlinkDatabase.getWithoutSharingInstance());
            Map<Id, Account> vendorAccountMap = new Map<Id, Account>();
            for (Account acc : vendorAccountsList) {
                vendorAccountMap.put(acc.Id, acc);
            }

            // Process each vendorId using the map
            for (String vendorId : vendorEmailsMap.keySet()) {
                List<String> contactEmails = vendorEmailsMap.get(vendorId);
                Account vendorAccount = vendorAccountMap.get(vendorId);
                if (vendorAccount == null) {
                    System.debug('Vendor account not found for Certificial API logic: ' + vendorId);
                    continue;
                }
                if( String.isBlank(vendorAccount.Tax_ID_Number__c) ) {
                    System.debug('Tax ID Number is blank for Vendor account: ' + vendorId);
                    continue;
                }
                Boolean shouldCallAPI = false;
                if (String.isNotBlank(vendorAccount.Certificial_Request_Id__c ) && vendorAccount.Tax_ID_Number__c != null) {
                    shouldCallAPI = true;
                }
                if (shouldCallAPI && contactEmails != null && !contactEmails.isEmpty()) {
                    System.debug('Calling Certificial API for Insurance broker contacts: ' + contactEmails);
                    CertficialAPIIntegrationService.AddAgentWrapper addAgentWrapper = new CertficialAPIIntegrationService.AddAgentWrapper(
                        vendorAccount.Tax_ID_Number__c,
                        vendorAccount.Client_Account__r.Requestor_Id__c,
                        contactEmails
                    );
                    system.debug('### addAgentWrapper: ' + addAgentWrapper);
                    CertficialAPIIntegrationService.processAddAgent(addAgentWrapper);
                } else {
                    System.debug('Certificial API call skipped by business rules for vendor: ' + vendorId);
                }
            }
        } catch (Exception e) {
            System.debug('Error in CertificialAddAgentQueueable: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            
            // Add structured logging following CertificialPolicyValidateAPI pattern
            LogWrapper log = new LogWrapper();
            log.logType = 'Error Log';
            log.module = 'CertificialAddAgentQueueable';
            log.method = 'execute';
            log.errorMessage = 'Error in Certificial Add Agent Queueable: ' + e.getMessage();
            log.stackTrace = e.getStackTraceString();
            log.parameters = 'Vendor Emails Map=' + JSON.serialize(vendorEmailsMap);
            
            LogController.createLog(log);
        }
    }
  }

  public Map<String, Object> getContactByEmail(String email) {
    try {
      List<Contact> contacts = ContactSelector.newInstance()
        .selectByEmailAndPersonAccount(
          new Set<String>{email},
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (contacts.isEmpty()) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'No Insurance Broker contact found with the provided email.'
        };
      }
      system.debug('### contacts found:------------  ' + contacts);
      
      Contact contact = contacts[0];
      Boolean isActive = contact.Active__c;
      system.debug('### isActive found:------------  ' + isActive);
      String accountName = contact.Account?.Name;
      Map<String, Object> contactData = new Map<String, Object>{
        'contactId' => contact.Id,
        'firstName' => contact.FirstName,
        'lastName' => contact.LastName,
        'email' => contact.Email,
        'phone' => contact.Phone,
        'title' => contact.Title,
        'contactType' => 'Insurance Broker',
        'isPersonAccount' => contact.Account.Is_Person_Account__c,
        'isActive' => isActive,
        'accountId' => contact.AccountId,
        'accountName' => accountName
      };
      
      return new Map<String, Object>{
        'status' => 'success',
        'contactData' => contactData
      };
      
    } catch (Exception e) {
      System.debug('Error in getContactByEmail: ' + e.getMessage());
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Error retrieving contact: ' + e.getMessage()
      };
    }
  }

  private Map<String, Object> associateExistingInsuranceBroker(ContactWrapper contactWrapper) {
    try {
      // Validate required fields for association
      if (String.isBlank(contactWrapper.contactId)) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Contact ID is required for association.'
        };
      }
      
      if (String.isBlank(contactWrapper.accountId)) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Account ID is required for association.'
        };
      }
      
      // Verify the contact exists and is a Person Account
      List<Contact> existingContacts = ContactSelector.newInstance()
        .selectById(
          new Set<Id>{contactWrapper.contactId},
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (existingContacts.isEmpty()) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Contact not found.'
        };
      }
      
      Contact existingContact = existingContacts[0];
      
      // Verify this is a Person Account contact (Insurance Broker requirement)
      if (!existingContact.Account.Is_Person_Account__c) {
        return new Map<String, Object>{
          'status' => 'error',
          'message' => 'Insurance Broker contacts must be Person Accounts.'
        };
      }
      
      // Check for existing ACR relationship
      List<AccountContactRelation> existingAcrs = AccountContactRelationSelector.newInstance()
        .selectByAccountAndContactId(
          new Set<Id>{contactWrapper.accountId},
          new Set<Id>{contactWrapper.contactId},
          VenlinkDatabase.getWithoutSharingInstance()
        );
      
      if (!existingAcrs.isEmpty()) {
        // Update existing ACR
        AccountContactRelation acr = existingAcrs[0];
        acr.Contact_Type__c = 'Insurance Broker';
        acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : true;
        update acr;
      } else {
        // Create new ACR for the vendor account relationship
        AccountContactRelation acr = new AccountContactRelation();
        acr.ContactId = contactWrapper.contactId;
        acr.AccountId = contactWrapper.accountId;
        acr.Contact_Type__c = 'Insurance Broker';
        acr.IsActive = contactWrapper.isActive != null ? contactWrapper.isActive : true;
        insert acr;
      }
      return new Map<String, Object>{
        'status' => 'success',
        'message' => 'Insurance Broker associated successfully.',
        'contactId' => contactWrapper.contactId
      };
    } catch (Exception e) {
      return new Map<String, Object>{
        'status' => 'error',
        'message' => 'Failed to associate Insurance Broker: ' + e.getMessage()
      };
    }
  }
}