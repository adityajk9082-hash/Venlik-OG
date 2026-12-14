public with sharing class VenlinkRequestApproverSelector implements API {

    @TestVisible
    private static API Instance {
        get {
            if (Instance == null) {
                Instance = (API) Type.forName('VenlinkRequestApproverSelector').newInstance();
            }
            return Instance;
        }
        set;
    }

    public static API newInstance() {
        return Instance;
    }

    public String getFieldListString() {
        Set<String> fields = new Set<String>{
            'Id',
            'Requester__c',
            'Approver__c',
            'Approver__r.Name',
            'CreatedDate'
        };

        return String.join(new List<String>(fields), ',');
    }

    public String getSObjectName() {
        return 'Venlink_Request_Approver__c';
    }

    // Get latest cycle approver record for requester
    public List<Venlink_Request_Approver__c> selectLatestByRequester(Id userId, VenlinkDatabase.API db) {

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Requester__c = :p0 ORDER BY CreatedDate DESC LIMIT 1',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return (List<Venlink_Request_Approver__c>) db.selectMultiple(query, userId);
    }

    public interface API {
        List<Venlink_Request_Approver__c> selectLatestByRequester(Id userId, VenlinkDatabase.API db);
    }
}