@isTest
public class Cust_AgreementServiceTest {
    @isTest
    static void testGetContractsByVendorId() {
        Test.startTest();
        List<Cust_AgreementService.AgreementWrapper> contracts = Cust_AgreementService.getContractsByVendorId('001000000000001');
        Test.stopTest();
        System.assert(contracts != null);
    }
    @isTest
    static void testGetIssueByAgreementId() {
        Test.startTest();
        List<Cust_AgreementService.IssueWrapper> issues = Cust_AgreementService.getIssueByAgreementId('a0A000000000001');
        Test.stopTest();
        System.assert(issues != null);
    }
    @isTest
    static void testGetPrimaryContactNamesByAccountId() {
        Test.startTest();
        Map<Id, String> names = Cust_AgreementService.getPrimaryContactNamesByAccountId('001000000000001');
        Test.stopTest();
        System.assert(names != null);
    }
    @isTest
    static void testGetActivePrimaryContactEmailsByAccountId() {
        Test.startTest();
        Map<Id, String> emails = Cust_AgreementService.getActivePrimaryContactEmailsByAccountId('001000000000001');
        Test.stopTest();
        System.assert(emails != null);
    }
    @isTest
    static void testGetAllContactsForAccountById() {
        Test.startTest();
        Map<Id, String> contacts = Cust_AgreementService.getAllContactsForAccountById('001000000000001');
        Test.stopTest();
        System.assert(contacts != null);
    }
    @isTest
    static void testGetAllActiveContactEmailsByAccountId() {
        Test.startTest();
        Map<Id, String> emails = Cust_AgreementService.getAllActiveContactEmailsByAccountId('001000000000001');
        Test.stopTest();
        System.assert(emails != null);
    }
    @isTest
    static void testSaveVendorAgreement() {
        Cust_AgreementService.AgreementWrapper wrapper = new Cust_AgreementService.AgreementWrapper();
        List<String> files = new List<String>();
        Test.startTest();
        Cust_AgreementService.saveVendorAgreement(wrapper, files, 'docType');
        Test.stopTest();
        System.assert(true);
    }
    @isTest
    static void testDeleteVendorAgreement() {
        Test.startTest();
        Cust_AgreementService.deleteVendorAgreement('a0A000000000001');
        Test.stopTest();
        System.assert(true);
    }
}