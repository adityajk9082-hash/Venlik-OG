/**
 * @description       : Selector for Policy_Limit_Comparison__c object.
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 05-20-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class PolicyLimitComparisonSelector implements API {
    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('PolicyLimitComparisonSelector').newInstance();
            return Instance;
        }
        set;
    }

    public static API newInstance() {
        return Instance;
    }

    public String getFieldListString() {
    Set<String> fields = new Set<String>{
        'availableDeductibleValue__c',
        'available_limit_value__c',
        'Certificate_of_Insurance__c',
        'CreatedById',
        'currencyCode__c',
        'Insurance_Requirement__c',
        'isDeductible__c',
        'isDeductibleAmount__c',
        'LastModifiedById',
        'limit_code__c',
        'Limit_ComparisonId__c',
        'Limit_Issue__c',
        'Limit_Type_Id__c',
        'Modified_On__c',
        'OwnerId',
        'policy_code__c',
        'Name',
        'policyRequestStatus__c',
        'requestId__c',
        'requestedDeductibleValue__c',
        'requestedLimitValue__c',
        'value__c'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

    public String getSObjectName() {
        return 'Policy_Limit_Comparison__c';
    }

    public List<Policy_Limit_Comparison__c> selectByInsuranceReqId(
        Set<Id> ids,
        VenlinkDatabase.API db
    ) {
        if (ids == null || ids.isEmpty()) {
            return new List<Policy_Limit_Comparison__c>();
        }

        String query = String.format(
            'SELECT {0} FROM {1} WHERE Insurance_Requirement__c IN :p0',
            new List<String>{ getFieldListString(), getSObjectName() }
        );

        return db.selectMultiple(query, ids);
    }

    public interface API {
        List<Policy_Limit_Comparison__c> selectByInsuranceReqId(
            Set<Id> ids,
            VenlinkDatabase.API db
        );
    }
}