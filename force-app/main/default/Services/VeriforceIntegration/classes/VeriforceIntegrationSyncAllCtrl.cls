public with sharing class VeriforceIntegrationSyncAllCtrl {
    public VeriforceIntegrationSyncAllCtrl() {
    }

    /**
     * Get client accounts with Veriforce_Formentera_ID__c
     */
    private static List<Account> getClientAccounts() {
        return AccountSelector.newInstance()
            .selectClientAccountsWithVeriforceFormenteraId(
                VenlinkDatabase.getWithoutSharingInstance()
            );
    }

    /**
     * Get vendor accounts based on account ID
     * Automatically handles Client_Account, Vendor, and Vendor_Parent record types
     */
    @AuraEnabled(cacheable=false)
    public static List<Account> getVendorAccountsByAccountId(Id accountId) {
        try {
            if (accountId == null) {
                throw new AuraHandledException('Account ID is required');
            }
            return AccountSelector.newInstance()
                .selectVendorAccountsByAccountId(
                    accountId,
                    VenlinkDatabase.getWithoutSharingInstance()
                );
        } catch (Exception e) {
            throw new AuraHandledException('Error getting vendor accounts: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce contacts lambda
     */
    @AuraEnabled
    public static String syncContacts(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncContacts(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing contacts: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce addresses lambda
     */
    @AuraEnabled
    public static String syncAddresses(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncAddresses(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing addresses: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce locations lambda
     */
    @AuraEnabled
    public static String syncLocations(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncLocations(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing locations: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce OSHA logs documents lambda
     */
    @AuraEnabled
    public static String syncOshaLogsDocuments(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncOshaLogsDocuments(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing OSHA logs documents: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce Health & Safety data (TRIR, EMR, SSQ, Fatalities, Incident Statistics)
     */
    @AuraEnabled
    public static String syncHealthSafety(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncHealthSafety(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing Health & Safety data: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce tax documents lambda
     */
    @AuraEnabled
    public static String syncTaxDocuments(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncTaxDocuments(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing tax documents: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce insurance details lambda
     */
    @AuraEnabled
    public static String syncInsuranceDetails(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncInsurances(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing insurance details: ' + e.getMessage());
        } 
    }


    /**
     * Sync Veriforce agreements lambda
     */
    @AuraEnabled
    public static String syncAgreements(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncAgreements(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing agreements: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce incident statistics status lambda
     */
    @AuraEnabled
    public static String syncIncidentStatisticsStatus(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncIncidentStatisticsStatus(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing incident statistics status: ' + e.getMessage());
        }
    }
    /**
     * Sync Veriforce employee count lambda
     */
    @AuraEnabled
    public static String syncEmployeeCount(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncEmployeeCount(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing employee count: ' + e.getMessage());
        }
    }
    /**
     * Sync Veriforce overall ranking lambda
     */
    @AuraEnabled
    public static String syncOverallRanking(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncOverallRanking(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing overall ranking: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce product services lambda
     */
    @AuraEnabled
    public static String syncProductServices(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncProductServices(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing product services: ' + e.getMessage());
        }
    }

    /**
     * Sync Insurance Documents lambda
     */
    @AuraEnabled
    public static String syncInsuranceDocuments(String contractorId) {
        try {
            if (String.isBlank(contractorId)) {
                throw new AuraHandledException('Contractor ID is required');
            }
            return VeriforceAPIIntegrationService.syncInsuranceDocuments(contractorId);
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing insurance documents: ' + e.getMessage());
        }
    }

    /**
     * Sync Veriforce contractor data lambda
     * Lambda queries Salesforce directly for accounts with Veriforce_Company_ID__c
     * and updates them with Veriforce_Contractor_ID__c
     */
    @AuraEnabled
    public static String syncContractorData() {
        try {
            return VeriforceAPIIntegrationService.syncContractorData();
        } catch (Exception e) {
            throw new AuraHandledException('Error syncing contractor data: ' + e.getMessage());
        }
    }
}