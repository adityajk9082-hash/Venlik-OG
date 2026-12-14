/**
 * @description       : Controller for Veriforce API Integration LWC
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 10-08-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class VeriforceAPIIntegrationController {
    
    @AuraEnabled
        public static ResponseWrapper syncVeriforceLambdas(String accountId) {
            // system.debug('VeriforceAPIIntegrationController - syncVeriforceLambdas called with accountId: ' + accountId);
        ResponseWrapper response = new ResponseWrapper();
        
        try {
            // System.debug('VeriforceAPIIntegrationController - syncVeriforceLambdas called with contractorId: ' + contractorId);
            
            Account account = [SELECT Veriforce_Contractor_ID__c FROM Account WHERE Id = :accountId];
            String contractorId = account.Veriforce_Contractor_ID__c;
            
            if (String.isBlank(contractorId)) {
                response.isSuccess = false;
                response.message = 'Contractor ID is required';
                return response;
            }

            // Call the Veriforce API Integration Service for all lambdas (addresses, contacts, etc.)
            String addressesResponse = VeriforceAPIIntegrationService.syncAddresses(contractorId);
            // System.debug('Addresses Response: ' + addressesResponse);

            String contactsResponse = VeriforceAPIIntegrationService.syncContacts(contractorId);
            // System.debug('Contacts Response: ' + contactsResponse);

            String locationsResponse = VeriforceAPIIntegrationService.syncLocations(contractorId);
            // System.debug('Locations Response: ' + locationsResponse);

            // Parse the responses to check success
            Boolean addressesSuccess = false;
            Boolean contactsSuccess = false;
            Boolean locationsSuccess = false;
            String addressesMessage = '';
            String contactsMessage = '';
            String locationsMessage = '';

            try {
                Map<String, Object> addressesResponseMap = (Map<String, Object>) JSON.deserializeUntyped(addressesResponse);
                addressesSuccess = addressesResponseMap.containsKey('success') ? (Boolean)addressesResponseMap.get('success') : true;
                addressesMessage = addressesResponseMap.containsKey('message') ? (String)addressesResponseMap.get('message') : 'Addresses sync completed';
                // System.debug('Addresses Success: ' + addressesSuccess + ', Message: ' + addressesMessage);
            } catch (Exception e) {
                // System.debug('Error parsing addresses response: ' + e.getMessage());
                addressesMessage = 'Error parsing addresses response: ' + e.getMessage();
            }

            try {
                Map<String, Object> contactsResponseMap = (Map<String, Object>) JSON.deserializeUntyped(contactsResponse);
                contactsSuccess = contactsResponseMap.containsKey('success') ? (Boolean)contactsResponseMap.get('success') : true;
                contactsMessage = contactsResponseMap.containsKey('message') ? (String)contactsResponseMap.get('message') : 'Contacts sync completed';
                // System.debug('Contacts Success: ' + contactsSuccess + ', Message: ' + contactsMessage);
            } catch (Exception e) {
                // System.debug('Error parsing contacts response: ' + e.getMessage());
                contactsMessage = 'Error parsing contacts response: ' + e.getMessage();
            }

            try {
                Map<String, Object> locationsResponseMap = (Map<String, Object>) JSON.deserializeUntyped(locationsResponse);
                locationsSuccess = locationsResponseMap.containsKey('success') ? (Boolean)locationsResponseMap.get('success') : true;
                locationsMessage = locationsResponseMap.containsKey('message') ? (String)locationsResponseMap.get('message') : 'Locations sync completed';
                // System.debug('Locations Success: ' + locationsSuccess + ', Message: ' + locationsMessage);
            } catch (Exception e) {
                // System.debug('Error parsing locations response: ' + e.getMessage());
                locationsMessage = 'Error parsing locations response: ' + e.getMessage();
            }

            // Determine overall success
            response.isSuccess = addressesSuccess && contactsSuccess && locationsSuccess;

            if (response.isSuccess) {
                response.message = 'Addresses, Contacts, and Locations synced successfully';
            } else {
                response.message = 'Sync completed with issues - Addresses: ' + addressesMessage + ' | Contacts: ' + contactsMessage + ' | Locations: ' + locationsMessage;
            }

            response.data = 'Addresses: ' + addressesResponse + ' | Contacts: ' + contactsResponse + ' | Locations: ' + locationsResponse;

            // System.debug('VeriforceAPIIntegrationController - Success response: ' + response);

        } catch (Exception e) {
            response.isSuccess = false;
            response.message = 'Error syncing Veriforce data: ' + e.getMessage();
            response.data = null;

            // System.debug('VeriforceAPIIntegrationController - Error: ' + e.getMessage());
        }
        
        return response;
    }
    
    /**
     * @description: Method to call the service class directly with dynamic accountId
     */
    @AuraEnabled
    public static ResponseWrapper callServiceDirectly(String accountId) {
        return syncVeriforceLambdas(accountId);
    }

    public class ResponseWrapper {
        @AuraEnabled
        public Boolean isSuccess { get; set; }
        
        @AuraEnabled
        public String message { get; set; }
        
        @AuraEnabled
        public String data { get; set; }
        
        public ResponseWrapper() {
            this.isSuccess = false;
            this.message = '';
            this.data = null;
        }
    }
}
