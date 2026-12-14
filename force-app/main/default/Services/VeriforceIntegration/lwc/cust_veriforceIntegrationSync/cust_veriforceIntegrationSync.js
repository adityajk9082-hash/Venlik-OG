import { LightningElement, api, track } from 'lwc';
import syncVeriforceLambdas from '@salesforce/apex/VeriforceAPIIntegrationController.syncVeriforceLambdas';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class Cust_veriforceAPIIntegration extends LightningElement {
    @api recordId; // This will be the Account ID when used as a record action
    @track isLoading = false;
    @track showSuccessMessage = false;
    @track showErrorMessage = false;
    @track successMessage = '';
    @track errorMessage = '';
    @track apiResponse = '';

    @api async invoke() {
        // This method is called when the Quick Action button is clicked
        // Directly execute the sync without showing any modal
        await this.handleSyncVeriforce();
    }
    
    async handleSyncVeriforce() {
        this.isLoading = true;
        try {
            const result = await syncVeriforceLambdas({ accountId: this.recordId });
            if (result.isSuccess) {
                this.showToast('Success', 'Veriforce Data Synced successfully', 'success');
            } else {
                this.showToast('Error', result.message, 'error');
            }
        } catch (error) {
            const errorMsg = error.body ? error.body.message : error.message;
            this.showToast('Error', 'Unexpected error: ' + errorMsg, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}