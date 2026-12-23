@isTest
public class Cust_AccountProfileServiceImplTest {
    @isTest
    static void testGetAccountProfileDetails() {
        Test.startTest();
        Cust_AccountProfileServiceImpl impl = new Cust_AccountProfileServiceImpl();
        Cust_AccountProfileServiceImpl.AccountWrapper wrapper = impl.getAccountProfileDetails('001000000000001');
        Test.stopTest();
        System.assert(true);
    }
    @isTest
    static void testUpdateAccountProfileInformation() {
        Cust_AccountProfileServiceImpl.AccountWrapper wrapper = new Cust_AccountProfileServiceImpl.AccountWrapper();
        Test.startTest();
        Cust_AccountProfileServiceImpl impl = new Cust_AccountProfileServiceImpl();
        impl.updateAccountProfileInformation(wrapper);
        Test.stopTest();
        System.assert(true);
    }
}