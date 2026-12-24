@isTest
public class Cust_AccountProfileServiceImplTest {
    @isTest
    static void testGetAccountProfileDetails() {
        Account accountRecord = new Account(Name = 'Profile Test Account');
        insert accountRecord;

        Test.startTest();
        AccountWrapper result = new Cust_AccountProfileServiceImpl()
            .getAccountProfileDetails(String.valueOf(accountRecord.Id));
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(accountRecord.Id, result.accountId);
        System.assertEquals(accountRecord.Name, result.name);
        System.assertEquals(0, result.caseIds.size());
        System.assertEquals(0, result.vendorLocationNames.size());
        System.assertEquals(0, result.vendorProduct.size());
    }

    @isTest
    static void testUpdateAccountProfileInformation() {
        Account accountRecord = new Account(Name = 'Profile Update Account');
        insert accountRecord;

        AccountWrapper accountInformation = new AccountWrapper();
        accountInformation.accountId = accountRecord.Id;
        accountInformation.name = 'Updated Profile Account';
        accountInformation.Phone = '555-0100';
        accountInformation.Website = 'https://example.test';
        accountInformation.iban = 'TEST-IBAN';

        Test.startTest();
        String updatedId = new Cust_AccountProfileServiceImpl()
            .updateAccountProfileInformation(accountInformation);
        Test.stopTest();

        Account updatedAccount = [
            SELECT Name, Phone, Website, IBAN__c
            FROM Account
            WHERE Id = :accountRecord.Id
        ];
        System.assertEquals(String.valueOf(accountRecord.Id), updatedId);
        System.assertEquals('Updated Profile Account', updatedAccount.Name);
        System.assertEquals('555-0100', updatedAccount.Phone);
        System.assertEquals('https://example.test', updatedAccount.Website);
        System.assertEquals('TEST-IBAN', updatedAccount.IBAN__c);
    }
}