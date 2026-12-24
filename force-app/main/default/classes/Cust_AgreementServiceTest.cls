@isTest
public class Cust_AgreementServiceTest {
    @isTest
    static void testDelegatesAllOperations() {
        RecordingAgreementService fakeService = new RecordingAgreementService();
        Cust_AgreementService.Instance = fakeService;

        Test.startTest();
        List<AgreementWrapper> contracts = Cust_AgreementService.getContractsByVendorId('vendor-id');
        List<IssueWrapper> issues = Cust_AgreementService.getIssueByAgreementId('agreement-id');
        Map<Id, String> primaryNames = Cust_AgreementService.getPrimaryContactNamesByAccountId('account-id');
        Map<Id, String> primaryEmails = Cust_AgreementService.getActivePrimaryContactEmailsByAccountId('account-id');
        Map<Id, String> contacts = Cust_AgreementService.getAllContactsForAccountById('account-id');
        Map<Id, String> activeEmails = Cust_AgreementService.getAllActiveContactEmailsByAccountId('account-id');
        AgreementWrapper saved = Cust_AgreementService.saveVendorAgreement(null, new List<String>(), 'document');
        Id deletedId = Cust_AgreementService.deleteVendorAgreement(null);
        AgreementWrapper updated = Cust_AgreementService.updateVendorAgreement(null, new List<String>(), 'document');
        AgreementWrapper deactivated = Cust_AgreementService.deactivateVendorAgreement(null);
        List<VendorDetailWrapper.Folder> vendorDocuments =
            Cust_AgreementService.getVendorDocumentsByAgreementId(null, 'contract');
        List<VendorDetailWrapper.Folder> sessionDocuments =
            Cust_AgreementService.getAgreementDocumentsByUserSession('session');
        Cust_AgreementService.moveFile(new List<String>(), 'destination');
        Map<String, Object> vendorAccounts = Cust_AgreementService.getVendorAccountsAndContracts();
        Test.stopTest();

        System.assertEquals(1, contracts.size());
        System.assertEquals(1, issues.size());
        System.assertEquals(1, primaryNames.size());
        System.assertEquals(1, primaryEmails.size());
        System.assertEquals(1, contacts.size());
        System.assertEquals(1, activeEmails.size());
        System.assertEquals('saved', saved.id);
        System.assertEquals(null, deletedId);
        System.assertEquals('updated', updated.id);
        System.assertEquals('deactivated', deactivated.id);
        System.assertEquals(0, vendorDocuments.size());
        System.assertEquals(0, sessionDocuments.size());
        System.assertEquals('destination', fakeService.destinationKey);
        System.assertEquals(1, vendorAccounts.size());
    }

    private class RecordingAgreementService implements Cust_AgreementService.API {
        private String destinationKey;

        public List<AgreementWrapper> getContractsByVendorId(String vendorId) {
            return new List<AgreementWrapper>{ new AgreementWrapper() };
        }

        public List<IssueWrapper> getIssueByAgreementId(String agreementId) {
            return new List<IssueWrapper>{ new IssueWrapper() };
        }

        public Map<Id, String> getPrimaryContactNamesByAccountId(String vendorId) {
            return new Map<Id, String>{ UserInfo.getUserId() => 'Primary Contact' };
        }

        public Map<Id, String> getActivePrimaryContactEmailsByAccountId(String vendorId) {
            return new Map<Id, String>{ UserInfo.getUserId() => 'primary@example.test' };
        }

        public Map<Id, String> getAllContactsForAccountById(String vendorId) {
            return new Map<Id, String>{ UserInfo.getUserId() => 'Contact' };
        }

        public Map<Id, String> getAllActiveContactEmailsByAccountId(String vendorId) {
            return new Map<Id, String>{ UserInfo.getUserId() => 'contact@example.test' };
        }

        public AgreementWrapper saveVendorAgreement(AgreementWrapper details, List<String> files, String documentType) {
            AgreementWrapper result = new AgreementWrapper();
            result.id = 'saved';
            return result;
        }

        public AgreementWrapper updateVendorAgreement(AgreementWrapper details, List<String> files, String documentType) {
            AgreementWrapper result = new AgreementWrapper();
            result.id = 'updated';
            return result;
        }

        public AgreementWrapper deactivateVendorAgreement(AgreementWrapper details) {
            AgreementWrapper result = new AgreementWrapper();
            result.id = 'deactivated';
            return result;
        }

        public Id deleteVendorAgreement(Id agreementId) {
            return null;
        }

        public List<VendorDetailWrapper.Folder> getVendorDocumentsByAgreementId(Id vendorId, String contractNumber) {
            return new List<VendorDetailWrapper.Folder>();
        }

        public List<VendorDetailWrapper.Folder> getAgreementDocumentsByUserSession(String userTempFolder) {
            return new List<VendorDetailWrapper.Folder>();
        }

        public void moveFile(List<String> sourceKey, String destinationKey) {
            this.destinationKey = destinationKey;
        }

        public Map<String, Object> getVendorAccountsAndContracts() {
            return new Map<String, Object>{ 'result' => 'ok' };
        }
    }
}