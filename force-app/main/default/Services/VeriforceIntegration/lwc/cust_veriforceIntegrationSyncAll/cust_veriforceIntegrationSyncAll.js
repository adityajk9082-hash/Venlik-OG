import { LightningElement, track, api } from 'lwc';
import getVendorAccountsByAccountId from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.getVendorAccountsByAccountId';
import syncContacts from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncContacts';
import syncAddresses from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncAddresses';
import syncLocations from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncLocations';
import syncHealthSafety from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncHealthSafety';
import syncInsuranceDetails from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncInsuranceDetails';
import syncAgreements from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncAgreements';
import syncIncidentStatisticsStatus from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncIncidentStatisticsStatus';
import syncEmployeeCount from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncEmployeeCount';
import syncOverallRanking from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncOverallRanking';
import syncProductServices from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncProductServices';
import syncInsuranceDocuments from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncInsuranceDocuments';
import syncTaxDocuments from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncTaxDocuments';
import syncOshaLogsDocuments from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncOshaLogsDocuments';
import syncContractorData from '@salesforce/apex/VeriforceIntegrationSyncAllCtrl.syncContractorData';

export default class Cust_veriforceIntegrationSyncAll extends LightningElement {
    @api recordId; // Account ID from where this component is called (Client, Vendor, or Vendor_Parent)
    @track isLoading = false;
    @track resultMessage = '';
    @track vendors = [];
    @track contractorIds = [];
    @track showSuccessToast = false;
    @track showErrorToast = false;
    @track showInfoToast = false;
    @track syncDataOptions = [
        { label: 'Contacts', value: 'contacts', checked: false },
        { label: 'Addresses', value: 'addresses', checked: false },
        { label: 'Locations', value: 'locations', checked: false },
        { label: 'Health & Safety', value: 'healthSafety', checked: false },
        { label: 'Incident Stats', value: 'incidentStatisticsStatus', checked: false },
        { label: 'Insurance', value: 'insurance', checked: false },
        { label: 'Agreements', value: 'agreements', checked: false },
        { label: 'Employee Count', value: 'employeeCount', checked: false },
        { label: 'Overall Rank', value: 'overallRanking', checked: false },
        { label: 'Products', value: 'productServices', checked: false },
        { label: 'Insurance Documents', value: 'insuranceDocuments', checked: false },
        { label: 'Tax Documents', value: 'taxDocuments', checked: false },
        { label: 'OSHA Documents', value: 'oshaLogsDocuments', checked: false }
    ];

    @track selectedSyncTypes = [];
    @track isSyncing = false;

    // Individual loading states for each button
    @track isContactsLoading = false;
    @track isAddressesLoading = false;
    @track isLocationsLoading = false;
    @track isHealthSafetyLoading = false;
    @track isIncidentStatisticsStatusLoading = false;
    @track isInsuranceLoading = false;
    @track isAgreementsLoading = false;
    @track isEmployeeCountLoading = false;
    @track isOverallRankingLoading = false;
    @track isProductServicesLoading = false;
    @track isInsuranceDocumentsLoading = false;
    @track isTaxDocumentsLoading = false;
    @track isAcknowledgementFormLoading = false;
    @track isSyncContractorIdLoading = false;

    // Individual sync handlers
    async handleContactsSync() {
        // console.log('Starting contacts sync...');
        await this.performSync('contacts');
    }

    async handleAddressesSync() {
        // console.log('Starting addresses sync...');
        await this.performSync('addresses');
    }

    async handleLocationsSync() {
        // console.log('Starting locations sync...');
        await this.performSync('locations');
    }

    async handleOshaLogsDocumentsSync() {
        console.log('Starting OSHA documents sync...');
        await this.performSync('oshaLogsDocuments');
    }

    async handleTaxDocumentsSync() {
        console.log('Starting tax documents sync...');
        await this.performSync('taxDocuments');
    }

    async handleHealthSafetySync() {
        console.log('Starting Health & Safety sync...');
        await this.performSync('healthSafety');
    }

    async handleIncidentStatisticsStatusSync() {
        console.log('Starting incident statistics status sync...');
        await this.performSync('incidentStatisticsStatus');
    }

    async handleInsuranceSync() {
        console.log('Starting insurance sync...');
        await this.performSync('insurance');
    }
    
    async handleEmployeeCountSync() {
        console.log('Starting employee count sync...');
        await this.performSync('employeeCount');
    }
    
    async handleProductServicesSync() {
        console.log('Starting product-services sync...');
        await this.performSync('productServices');
    }

    async handleInsuranceDocumentsSync() {
        console.log('Starting insurance documents sync...');
        await this.performSync('insuranceDocuments');
    }

    async handleOverallRankingSync() {
        console.log('Starting overall ranking sync...');
        await this.performSync('overallRanking');
    }

    async handleAgreementsSync() {
    //     console.log('Starting agreements sync...');
    //     await this.performSync('agreements');
      }

    handleCheckboxChange(event) {
        const value = event.target.value;
        const checked = event.target.checked;
        
        // Update the options array
        this.syncDataOptions = this.syncDataOptions.map(option => {
            if (option.value === value) {
                return { ...option, checked: checked };
            }
            return option;
        });

        // Update selected sync types array
        if (checked) {
            this.selectedSyncTypes.push(value);
        } else {
            this.selectedSyncTypes = this.selectedSyncTypes.filter(type => type !== value);
        }
    }

    async handleSyncData() {
        if (this.selectedSyncTypes.length === 0) {
            this.resultMessage = 'Please select at least one sync type.';
            this.showErrorToast = true;
            this.autoHideToast();
            return;
        }

        // Show info toast immediately
        this.showInfoToast = true;
        this.autoHideInfoToast();

        this.isSyncing = true;
        this.resultMessage = '';
        this.showSuccessToast = false;
        this.showErrorToast = false;

        let syncResults = [];
        let hasErrors = false;
        let successfulSyncs = [];
        let failedSyncs = [];

        // Call contractor data sync Lambda FIRST before processing any other sync types
        // This ensures contractor IDs are updated from SSQ IDs before syncing other data
        try {
            console.log('Auto-calling Contractor Data Sync Lambda before other syncs...');
            const contractorResponse = await syncContractorData();
            console.log('Contractor Data Sync Response:', contractorResponse);
            
            // Parse and log response
            try {
                const syncResult = JSON.parse(contractorResponse);
                console.log(`Contractor sync completed: ${syncResult.successCount || 0} success, ${syncResult.failureCount || 0} failed out of ${syncResult.totalAccounts || 0} accounts`);
            } catch (parseError) {
                console.log('Contractor data sync completed (could not parse response)');
            }
        } catch (error) {
            console.error('Error calling Contractor Data Sync Lambda (continuing with other syncs):', error);
            // Don't stop the process - continue with other sync operations
        }

        try {
            // Process all selected sync types sequentially for better error tracking
            for (const syncType of this.selectedSyncTypes) {
                try {
                    await this.performSync(syncType);
                    successfulSyncs.push(this.getSyncTypeDisplayText(syncType));
                    syncResults.push(`${this.getSyncTypeDisplayText(syncType)}: Success`);
                } catch (error) {
                    hasErrors = true;
                    const errorMsg = error.body && error.body.message ? error.body.message : error.message;
                    failedSyncs.push(`${this.getSyncTypeDisplayText(syncType)} (${errorMsg})`);
                    syncResults.push(`${this.getSyncTypeDisplayText(syncType)}: Error - ${errorMsg}`);
                    console.error(`Error syncing ${syncType}:`, error);
                }
            }
            
            // Show final results
            if (!hasErrors) {
                this.resultMessage = `Successfully synced all selected data types: ${successfulSyncs.join(', ')}`;
                this.showSuccessToast = true;
            } else if (successfulSyncs.length > 0) {
                this.resultMessage = `Partial success - Synced: ${successfulSyncs.join(', ')}. Failed: ${failedSyncs.join(', ')}`;
                this.showErrorToast = true;
            } else {
                this.resultMessage = `All sync operations failed. Failed: ${failedSyncs.join(', ')}`;
                this.showErrorToast = true;
            }
            
        } catch (error) {
            const errorMsg = error.body && error.body.message ? error.body.message : error.message;
            this.resultMessage = `Unexpected error during sync operation: ${errorMsg}`;
            this.showErrorToast = true;
        }

        this.isSyncing = false;
        this.autoHideToast();
    }

    async performSync(syncType) {
        // Set individual loading state
        this.setLoadingState(syncType, true);
        
        // Only reset these if not called from handleSyncData
        if (!this.isSyncing) {
            this.resultMessage = '';
            this.vendors = [];
            this.contractorIds = [];
            this.showSuccessToast = false;
            this.showErrorToast = false;
        }
        
        try {
            // Step 1: Get account ID and fetch vendor accounts
            // The selector handles the record type logic internally
            if (!this.recordId) {
                throw new Error('Account ID is required');
            }
            console.log('Account ID:', this.recordId);

            // Step 2: Get vendor accounts based on account type
            // If Client_Account: gets all linked vendors
            // If Vendor or Vendor_Parent: gets only this specific account
            const vendorAccounts = await getVendorAccountsByAccountId({ accountId: this.recordId });
            
            if (!vendorAccounts || vendorAccounts.length === 0) {
                const errorMessage = 'No vendor accounts with Veriforce Contractor ID found.';
                if (!this.isSyncing) {
                    this.resultMessage = errorMessage;
                    this.showErrorToast = true;
                    this.autoHideToast();
                } else {
                    throw new Error(errorMessage);
                }
                this.setLoadingState(syncType, false);
                return;
            }

            this.vendors = vendorAccounts;
            this.contractorIds = vendorAccounts
                .filter(vendor => vendor.Veriforce_Contractor_ID__c)
                .map(vendor => vendor.Veriforce_Contractor_ID__c);

            if (this.contractorIds.length === 0) {
                const errorMessage = 'No vendors found with Veriforce Contractor IDs.';
                if (!this.isSyncing) {
                    this.resultMessage = errorMessage;
                    this.showErrorToast = true;
                    this.autoHideToast();
                } else {
                    throw new Error(errorMessage);
                }
                this.setLoadingState(syncType, false);
                return;
            }

            // Step 3 & 4: Iterate through contractor IDs and call lambda one by one
            let errorCount = 0;
            let successCount = 0;
            const syncTypeText = this.getSyncTypeText(syncType);
            
            for (let i = 0; i < this.contractorIds.length; i++) {
                console.log(`Syncing ${syncTypeText} for contractor ID ${i + 1} of ${this.contractorIds.length}`);
                const contractorId = this.contractorIds[i];
                
                try {
                    let response;
                    switch(syncType) {
                        case 'contacts':
                            response = await syncContacts({ contractorId: contractorId });
                            break;
                        case 'addresses':
                            response = await syncAddresses({ contractorId: contractorId });
                            break;
                        case 'locations':
                            response = await syncLocations({ contractorId: contractorId });
                            break;
                        case 'healthSafety':
                            response = await syncHealthSafety({ contractorId: contractorId });
                            break;
                        case 'incidentStatisticsStatus':
                            response = await syncIncidentStatisticsStatus({ contractorId: contractorId });
                            break;
                        case 'insurance':
                            response = await syncInsuranceDetails({ contractorId: contractorId });
                            break;
                        case 'oshaLogsDocuments':
                            response = await syncOshaLogsDocuments({ contractorId: contractorId });
                            break;
                        case 'agreements':
                            response = await syncAgreements({ contractorId: contractorId });
                            break;
                        case 'employeeCount':
                            response = await syncEmployeeCount({ contractorId: contractorId });
                            break;
                        case 'overallRanking':
                            response = await syncOverallRanking({ contractorId: contractorId });
                            break;
                        case 'taxDocuments':
                            response = await syncTaxDocuments({ contractorId: contractorId });
                            break;
                        case 'productServices':
                            response = await syncProductServices({ contractorId: contractorId });
                            break;
                        case 'insuranceDocuments':
                            response = await syncInsuranceDocuments({ contractorId: contractorId });
                            break;
                        default:
                            throw new Error('Invalid sync type');
                    }
                    
                    console.log(`${syncTypeText} Response:`, response);
                    
                    // Check if response indicates success or error
                    let isError = false;
                    if (response) {
                        try {
                            // Try to parse as JSON first
                            const jsonResponse = JSON.parse(response);
                            
                            // For JSON responses with syncResult, use structured validation
                            if (jsonResponse.syncResult) {
                                // Check for explicit success === false OR failed count > 0
                                if (jsonResponse.syncResult.success === false || 
                                    (jsonResponse.syncResult.failed && jsonResponse.syncResult.failed > 0)) {
                                    isError = true;
                                }
                                // Otherwise, if syncResult exists, it's considered successful
                            }
                            // For JSON responses without syncResult, check for error indicators in the response string
                            else if (!jsonResponse.syncResult && (response.includes('Error') || response.includes('Server Error'))) {
                                isError = true;
                            }
                        } catch (parseError) {
                            // If not JSON, fall back to string checking (for legacy responses)
                            // Be more careful here - avoid "Failed:" in success messages
                            if (response.includes('Error:') || response.includes('Server Error') || 
                                (response.includes('Failed') && !response.includes('Failed: 0'))) {
                                isError = true;
                            }
                        }
                    }
                    
                    if (isError) {
                        errorCount++;
                        console.error(`${syncTypeText} failed for contractor ID ${contractorId}:`, response);
                    } else {
                        successCount++;
                    }
                    
                } catch (error) {
                    errorCount++;
                    console.error(`Error syncing ${syncTypeText} for contractor ID ${contractorId}:`, error);
                }
            }
            console.log('Total Errors:', errorCount);
            console.log('Total Success:', successCount);
            console.log('Total Contractor IDs:', this.contractorIds.length);

            // If we're in multi-sync mode, throw error if any contractor failed
            if (this.isSyncing && errorCount > 0) {
                throw new Error(`${syncTypeText} sync failed for ${errorCount} out of ${this.contractorIds.length} contractors`);
            }

            // Only show individual sync messages if not part of multi-sync
            if (!this.isSyncing) {
                // Compile final result message and show appropriate toast
                if (errorCount === 0) {
                    this.resultMessage = `Veriforce ${this.getSyncTypeDisplayText(syncType)} synced successfully (${successCount}/${this.contractorIds.length} contractors)`;
                    this.showSuccessToast = true;
                } else {
                    this.resultMessage = `${syncTypeText} sync completed with ${errorCount} errors out of ${this.contractorIds.length} contractors. ${successCount} succeeded.`;
                    this.showErrorToast = true;
                }
                console.log(this.resultMessage);
                this.autoHideToast();
            }

        } catch (error) {
            const errorMsg = error.body && error.body.message ? error.body.message : error.message;
            console.error('Unexpected error in performSync:', errorMsg);
            
            if (!this.isSyncing) {
                this.resultMessage = `Error: ${errorMsg}`;
                this.showErrorToast = true;
                this.autoHideToast();
            } else {
                // Re-throw the error for handleSyncData to catch
                throw error;
            }
        }
        
        this.setLoadingState(syncType, false);
    }

    // Helper method to set loading state for individual buttons
    setLoadingState(syncType, isLoading) {
        switch(syncType) {
            case 'contacts':
                this.isContactsLoading = isLoading;
                break;
            case 'addresses':
                this.isAddressesLoading = isLoading;
                break;
            case 'locations':
                this.isLocationsLoading = isLoading;
                break;
            case 'healthSafety':
                this.isHealthSafetyLoading = isLoading;
                break;
            case 'oshaLogsDocuments':
                this.isOshaLogsDocumentsLoading = isLoading;
                break;
            case 'incidentStatisticsStatus':
                this.isIncidentStatisticsStatusLoading = isLoading;
                break;
            case 'insurance':
                this.isInsuranceLoading = isLoading;
                break;
            case 'agreements':
                this.isAgreementsLoading = isLoading;
                break;
            case 'employeeCount':
                this.isEmployeeCountLoading = isLoading;
                break;
            case 'taxDocuments':
                this.isTaxDocumentsLoading = isLoading;
                break;
            case 'productServices':
                this.isProductServicesLoading = isLoading;
                break;
            case 'overallRanking':
                this.isOverallRankingLoading = isLoading;
                break;
            case 'insuranceDocuments':
                this.isInsuranceDocumentsLoading = isLoading;
                break;
        }
    }

    // Helper method to get sync type text for logging
    getSyncTypeText(syncType) {
        switch(syncType) {
            case 'contacts': return 'contacts';
            case 'addresses': return 'addresses';
            case 'locations': return 'locations';
            case 'healthSafety': return 'Health & Safety';
            case 'insurance': return 'Insurance';
            case 'oshaLogsDocuments': return 'OSHA Logs Documents';
            case 'taxDocuments': return 'Tax Documents';
            case 'agreements': return 'Agreements';
            case 'incidentStatisticsStatus': return 'Incident Statistics Status';
            case 'employeeCount': return 'Employee Count';
            case 'overallRanking': return 'Overall Rank';
            case 'productServices': return 'Product-Services';
            case 'insuranceDocuments': return 'Insurance Documents';
            default: return syncType;
        }
    }

    // Helper method to get display text for success messages
    getSyncTypeDisplayText(syncType) {
        switch(syncType) {
            case 'contacts': return 'Contacts';
            case 'addresses': return 'Addresses';
            case 'locations': return 'Locations';
            case 'healthSafety': return 'Health & Safety';
            case 'insurance': return 'Insurance';
            case 'oshaLogsDocuments': return 'OSHA Logs Documents';
            case 'taxDocuments': return 'Tax Documents';
            case 'agreements': return 'Agreements';
            case 'incidentStatisticsStatus': return 'Incident Statistics Status';
            case 'agreements': return 'Agreements';
            case 'employeeCount': return 'Employee Count';
            case 'overallRanking': return 'Overall Rank';
            case 'productServices': return 'Product-Services';
            case 'insuranceDocuments': return 'Insurance Documents';
            default: return syncType;
        }
    }

    closeToast() {
        this.showSuccessToast = false;
        this.showErrorToast = false;
    }

    closeInfoToast() {
        this.showInfoToast = false;
    }

    autoHideToast() {
        // Auto-hide toast after 4 seconds
        setTimeout(() => {
            this.closeToast();
        }, 4000);
    }

    autoHideInfoToast() {
        // Auto-hide info toast after 5 seconds
        setTimeout(() => {
            this.closeInfoToast();
        }, 5000);
    }
}