/**
 * @description       : Selector class to fetch tasks for an account using a selector pattern.
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 09-09-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class TaskSummarySelector implements API {

    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('TaskSummarySelector').newInstance();

            return Instance;
        }
        set;
    }

    public static API newInstance() {
        return Instance;
    }

    public String getFieldListString() {
        Set<String> fields = new Set<String>{
            'Subject',
            'Account.Client_Account__r.Name',
            'AccountId',
            'Status',
            'Issue__c',
            'Issue__r.Issue_Category__c',
            'Issue__r.Issue_Type__c'
        };
        List<String> fieldList = new List<String>(fields);
        return String.join(fieldList, ',');
    }

    public String getSObjectName() {
        return 'Task';
    }

    public List<Task> getAllGroupedRealatedTask(String accountId, Set<Id> queueIds, VenlinkDatabase.API db) {
        if (accountId == null) {
            return new List<Task>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Subject != null AND OwnerId IN :p1 AND isClosed = false ',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, new List<Object>{ accountId, queueIds });
    }

    public interface API {
        List<Task> getAllGroupedRealatedTask(String accountId, Set<Id> queueIds, VenlinkDatabase.API db);
    }
}
