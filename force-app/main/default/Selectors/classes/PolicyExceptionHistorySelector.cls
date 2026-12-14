public with sharing class PolicyExceptionHistorySelector implements API {
    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('PolicyExceptionHistorySelector').newInstance();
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
            'Accepted_Limit__c',
            'Insurance_Requirement__c',
            'Insurance_Requirement__r.Id',
            'Name',
            'Compliance_Name__c',
            'Compliance_Type__c',
            'Coverage_Id__c',
            'Coverage_Type_Id__c',
            'Created_By__c',
            'Created_On__c',
            'Current_Limit__c',
            'Exception_Comment__c',
            'Expires_Date__c',
            'Is_Active__c',
            'LastModifiedById',
            'Limit_Id__c',
            'Limit_Type_Id__c',
            'OwnerId',
            'Policy_Id__c',
            'Policy_Number__c',
            'Request_Id__c',
            'Policy_Type__c',
            'Policy_Type_Id__c',
            'Required_Limit__c'
        };
        List<String> fieldList = new List<String>(fields);
        return String.join(fieldList, ',');
    }

    public String getSObjectName() {
        return 'Policy_Exception_History__c';
    }

    public List<Policy_Exception_History__c> selectByInsuranceRequirementId(
        Set<Id> ids,
        VenlinkDatabase.API db
    ) {
        if (ids == null || ids.isEmpty()) {
            return new List<Policy_Exception_History__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Insurance_Requirement__c IN :p0 ORDER BY Created_On__c DESC',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, ids);
    }

    public List<Policy_Exception_History__c> selectByInsuranceId (
        Set<Id> ids,
        VenlinkDatabase.API db
    ) {
        if (ids == null || ids.isEmpty()) {
            return new List<Policy_Exception_History__c>();
        }
        String query = String.format(
            'SELECT {0} ' + 'FROM {1} ' + 'WHERE Certificate_of_Insurance__c IN :p0',
            new List<String>{ getFieldListString(), getSObjectName() }
        );
        return db.selectMultiple(query, ids);
    }

    public interface API {
        List<Policy_Exception_History__c> selectByInsuranceRequirementId(
            Set<Id> ids,
            VenlinkDatabase.API db
        );
        List<Policy_Exception_History__c> selectByInsuranceId(
            Set<Id> ids,
            VenlinkDatabase.API db
        );
    }
}