@isTest
public class Cust_ConfigCtrlTest {
    @isTest
    static void testCustomerPaymentTypesWhenUserHasNoAccount() {
        Test.startTest();
        List<String> result = Cust_ConfigCtrl.getCustomerPaymentType();
        Test.stopTest();

        System.assertEquals(0, result.size());
    }

    @isTest
    static void testVendorTypesHandleMissingAccountContext() {
        Test.startTest();
        Boolean handled = false;
        try {
            Cust_ConfigCtrl.getVendorTypeForCustomers();
        } catch (AuraHandledException expectedException) {
            handled = true;
        }
        Test.stopTest();

        System.assert(handled, 'Missing customer account context should be surfaced as an AuraHandledException.');
    }

    @isTest
    static void testAgreementTypesHandleMissingAccountContext() {
        Test.startTest();
        Boolean handled = false;
        try {
            Cust_ConfigCtrl.getApplicableAgreementTypeForCustomer();
        } catch (AuraHandledException expectedException) {
            handled = true;
        }
        Test.stopTest();

        System.assert(handled);
    }

    @isTest
    static void testOnboardingDocumentsHandleMissingAccountContext() {
        Test.startTest();
        Boolean handled = false;
        try {
            Cust_ConfigCtrl.getApplicableOnboardingDocumentsForCustomer();
        } catch (AuraHandledException expectedException) {
            handled = true;
        }
        Test.stopTest();

        System.assert(handled);
    }

    @isTest
    static void testVendorAgreementTypesHandleMissingVendor() {
        Account vendor = new Account(Name = 'Vendor Without Client');
        insert vendor;

        Test.startTest();
        Boolean handled = false;
        try {
            Cust_ConfigCtrl.getApplicableAgreementTypeByVendorId(vendor.Id);
        } catch (AuraHandledException expectedException) {
            handled = true;
        }
        Test.stopTest();

        System.assert(handled);
    }
}