public with sharing class TimelineTrackerSelector implements API {
    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('TimelineTrackerSelector').newInstance();
            return Instance;
        }
        set;
    }

    public static API newInstance() {
        return Instance;
    }

    public String getFieldListString() {
        Set<String> fields = new Set<String>{
            'Name',
            'Id',
            'Customer_Account__r.Name',
            'End_Date__c',
            'Start_Date__c',
            'Responsible_Party__c',
            'Sequence__c',
            'Status__c',
            'Vendor_Account__r.Name',
            'Title__c',
            'Stage__c',
            'Vendor_Request__c',
            'Code__c',
            'LastModifiedBy.Name',
            'CreatedDate',
            'CreatedBy.Name',
            'CreatedBy.FirstName',
            'CreatedBy.LastName',
            'Modified_By__c',
            'Modified_By__r.Name',
            'Modified_Date__c'
        };
        List<String> fieldList = new List<String>(fields);
        return String.join(fieldList, ',');
    }

    public String getSObjectName() {
        return 'Timeline_Tracker__c';
    }

    public List<Timeline_Tracker__c> selectByAccountIdAndRecordTypeId(
        Id accountId,
        Id recordTypeId,
        VenlinkDatabase.API db
    ) {
        if (accountId == null || recordTypeId == null) {
            return new List<Timeline_Tracker__c>();
        }
        
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Customer_Account__c = :p0 AND RecordTypeId = :p1  ORDER by Sequence__c ASC ,Responsible_Party__c ',
            new List<String>{ getFieldListString(), getSObjectName() }
        );
        
        return db.selectMultiple(query, new List<Id>{ accountId, recordTypeId });
    }

     public List<Timeline_Tracker__c> selectActualRecordsByAccountIdAndRecordTypeId(
        Id accountId,
        Id recordTypeId,
        VenlinkDatabase.API db
    ) {
        if (accountId == null || recordTypeId == null) {
            return new List<Timeline_Tracker__c>();
        }
        
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Account__c = :p0 AND RecordTypeId = :p1 ORDER BY Sequence__c ASC, Responsible_Party__c ASC',
            new List<String>{ getFieldListString(), getSObjectName() }
        );
        
        return db.selectMultiple(query, new List<Id>{ accountId, recordTypeId });
    }

    
    public List<Timeline_Tracker__c> selectByVendorRequestId(
        Id vendorRequestId,
        VenlinkDatabase.API db
    ) {
        if (vendorRequestId == null) {
            return new List<Timeline_Tracker__c>();
        }
        
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Request__c = :p0',
            new List<String>{ getFieldListString(), getSObjectName() }
        );
        
        return db.selectMultiple(query, new List<Id>{ vendorRequestId });
    }

    public Timeline_Tracker__c selectById(Id timelineTrackerId, VenlinkDatabase.API db) {
        if (timelineTrackerId == null) {
            return null;
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Id = :p0',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return (Timeline_Tracker__c) db.selectSingle(query, new List<Id>{ timelineTrackerId });
    }

    public List<Timeline_Tracker__c> selectByRecordTypeIdRequestIdAndCode(
        Id recordTypeId,
        Id requestId,
        List<String> stepCodes,
        VenlinkDatabase.API db
    ) {
        if (recordTypeId == null || requestId == null || stepCodes == null || stepCodes.isEmpty()) {
            return new List<Timeline_Tracker__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE RecordTypeId = :p0 AND Vendor_Request__c = :p1 AND Code__c IN :p2',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ recordTypeId, requestId, stepCodes });
    }

    public List<Timeline_Tracker__c> selectActualRecordsByAccountIdAndRecordTypeIdWithStatusHistory(
        Id accountId,
        Id recordTypeId,
        VenlinkDatabase.API db
    ) {
        if (accountId == null || recordTypeId == null) {
            return new List<Timeline_Tracker__c>();
        }
        
        Set<String> fields = new Set<String>{
            'Name',
            'Id',
            'Customer_Account__r.Name',
            'End_Date__c',
            'Start_Date__c',
            'Responsible_Party__c',
            'Sequence__c',
            'Status__c',
            'Vendor_Account__r.Name',
            'Title__c',
            'Stage__c',
            'Vendor_Request__c',
            'Code__c',
            'LastModifiedBy.Name',
            'CreatedDate',
            'CreatedBy.Name',
            'CreatedBy.Id',
            'CreatedBy.FirstName', 
            'CreatedBy.LastName',
            'Modified_By__c',
            'Modified_By__r.Name',
            'Modified_Date__c',
            '(SELECT Id, Field, OldValue, NewValue, CreatedDate, CreatedBy.Name, CreatedBy.FirstName, CreatedBy.LastName FROM Histories WHERE Field = \'Status__c\' ORDER BY CreatedDate DESC LIMIT 1)'
        };
        
        String fieldsString = String.join(new List<String>(fields), ',');
        
        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Account__c = :p0 AND RecordTypeId = :p1 ORDER BY Sequence__c ASC, Responsible_Party__c ASC',
            new List<String>{ fieldsString, getSObjectName() }
        );
        
        return db.selectMultiple(query, new List<Id>{ accountId, recordTypeId });
    }

    public List<Timeline_Tracker__c> selectByAccountIdsAndResponsiblePartyAndStage(
        Set<Id> accountIds,
        String responsibleParty,
        String stage,
        String recordTypeName,
        VenlinkDatabase.API db
    ) {
        if (accountIds == null || accountIds.isEmpty() || String.isBlank(responsibleParty) || String.isBlank(stage)) {
            return new List<Timeline_Tracker__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Account__c IN :p0 AND Responsible_Party__c = :p1 AND Stage__c = :p2 AND RecordType.Name = :p3',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ accountIds, responsibleParty, stage, recordTypeName });
    }

    public List<Timeline_Tracker__c> selectByAccountIdCodeAndRecordTypeId(
        Id recordTypeId,
        Id accountId,
        List<String> stepCodes,
        VenlinkDatabase.API db
    ) {
        if (recordTypeId == null || accountId == null || stepCodes == null || stepCodes.isEmpty()) {
            return new List<Timeline_Tracker__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE RecordTypeId = :p0 AND Vendor_Account__c = :p1 AND Code__c IN :p2',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ recordTypeId, accountId, stepCodes });
    }

    public List<Timeline_Tracker__c> selectByVendorAccountAndCode(
        Id vendorAccountId,
        String trackerCode,
        VenlinkDatabase.API db
    ) {
        if (vendorAccountId == null || String.isBlank(trackerCode)) {
            return new List<Timeline_Tracker__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Account__c = :p0 AND Code__c = :p1 LIMIT 1',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ vendorAccountId, trackerCode });
    }

    public List<Timeline_Tracker__c> selectByVendorRequestIdAndCode(
        Id vendorRequestId,
        String trackerCode,
        VenlinkDatabase.API db
    ) {
        if (vendorRequestId == null || String.isBlank(trackerCode)) {
            return new List<Timeline_Tracker__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Vendor_Request__c = :p0 AND Code__c = :p1 LIMIT 1',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ vendorRequestId, trackerCode });
    }


    public interface API {
        List<Timeline_Tracker__c> selectByAccountIdAndRecordTypeId(Id accountId, Id recordTypeId, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectActualRecordsByAccountIdAndRecordTypeId(Id accountId, Id recordTypeId, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectActualRecordsByAccountIdAndRecordTypeIdWithStatusHistory(Id accountId, Id recordTypeId, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByVendorRequestId( Id vendorRequestId, VenlinkDatabase.API db);
        Timeline_Tracker__c selectById(Id timelineTrackerId, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByRecordTypeIdRequestIdAndCode(Id recordTypeId, Id requestId,  List<String> stepCodes, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByAccountIdsAndResponsiblePartyAndStage(Set<Id> accountIds, String responsibleParty, String stage, String recordTypeName, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByAccountIdCodeAndRecordTypeId(Id recordTypeId, Id accountId, List<String> stepCodes, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByVendorAccountAndCode(Id vendorAccountId, String trackerCode, VenlinkDatabase.API db);
        List<Timeline_Tracker__c> selectByVendorRequestIdAndCode(Id vendorRequestId, String trackerCode, VenlinkDatabase.API db);

    }
}