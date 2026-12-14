/**
 * @description       :
 * @author            : Prem Pal - Hypermatica
 * @group             :
 * @last modified on  : 11-23-2024
 * @last modified by  : Prem Pal - Hypermatica
 **/
public with sharing class ReusableLookupController {
  @AuraEnabled
  public static List<ResultWrapper> fetchRecords(SearchWrapper inputWrapper) {
    try {
      if (inputWrapper != null) {
        String fieldsToQuery = 'SELECT Id, ';
        if (string.isNotBlank(inputWrapper.fieldApiName)) {
          fieldsToQuery = fieldsToQuery + inputWrapper.fieldApiName;
        }
        if(string.isNotBlank(inputWrapper.otherFieldApiName)){
            // Use toLabel() if otherFieldLabel is specified, otherwise use the field directly
            if(string.isNotBlank(inputWrapper.otherFieldLabel)) {
                fieldsToQuery = fieldsToQuery + ', toLabel(' + inputWrapper.otherFieldApiName + ') ' + inputWrapper.otherFieldLabel;
            } else {
                fieldsToQuery = fieldsToQuery + ', ' + inputWrapper.otherFieldApiName;
            }
        }
        // if(string.isNotBlank(inputWrapper.otherFieldApiName1)){
        //     fieldsToQuery = fieldsToQuery + ', ' + inputWrapper.otherFieldApiName1;
        // }
        String query;
        query = fieldsToQuery + ' FROM ' + inputWrapper.objectApiName;
        String filterCriteria;
        if (inputWrapper.fieldApiName != null) {
          filterCriteria =
            inputWrapper.fieldApiName +
            ' LIKE ' +
            '\'%' +
            String.escapeSingleQuotes(inputWrapper.searchString.trim()) +
            '%\' ';
          if (String.isNotBlank(inputWrapper.filterClause)) {
            filterCriteria += ' AND ' + inputWrapper.filterClause;
          }
          //filterCriteria += inputWrapper.otherFieldApiName + ' LIKE ' + '\'' + String.escapeSingleQuotes(inputWrapper.searchString.trim()) + '%\' OR ';
          //filterCriteria += inputWrapper.otherFieldApiName1 + ' LIKE ' + '\'' + String.escapeSingleQuotes(inputWrapper.searchString.trim()) + '%\'';
          filterCriteria += ' LIMIT 1000';
          // if(String.isNotBlank(inputWrapper.selectedRecordId)) {
          //     query += ' WHERE Id = \''+ inputWrapper.selectedRecordId + '\'';
          // }else if(String.isNotBlank(inputWrapper.parentFieldApiName) && String.isNotBlank(inputWrapper.parentRecordId)){
          //     query += ' WHERE '+ inputWrapper.parentFieldApiName+ ' = \''+ inputWrapper.parentRecordId + '\'';
          //     query += ' AND ' + filterCriteria;
          // }
          // else {
          query += ' WHERE ' + filterCriteria;

          // }
        } else {
          filterCriteria += ' LIMIT 1000';
          query += filterCriteria;
        }
        List<ResultWrapper> returnWrapperList = new List<ResultWrapper>();
        for (SObject s : Database.query(query)) {
          ResultWrapper wrap = new ResultWrapper();
          wrap.mainField = (String) s.get(inputWrapper.fieldApiName);
          if(string.isNotBlank(inputWrapper.otherFieldApiName)){
              // Get the field value using the alias if otherFieldLabel is provided, otherwise use the field API name
              String fieldKey = string.isNotBlank(inputWrapper.otherFieldLabel) ? inputWrapper.otherFieldLabel : inputWrapper.otherFieldApiName;
              wrap.subField = (String)s.get(fieldKey);
          }
          // wrap.subField1 = (String)s.get(inputWrapper.otherFieldApiName1);
          wrap.id = (String) s.get('id');
          returnWrapperList.add(wrap);
        }
        return returnWrapperList;
      }
      return null;
    } catch (Exception err) {
      throw new AuraHandledException(err.getMessage());
    }
  }

  public class ResultWrapper {
    @AuraEnabled
    public String mainField { get; set; }
    @AuraEnabled public String subField{get;set;}
    // @AuraEnabled public String subField1{get;set;}
    @AuraEnabled
    public String id { get; set; }
  }

  public class SearchWrapper {
    @AuraEnabled
    public String objectApiName { get; set; }
    @AuraEnabled
    public String fieldApiName { get; set; }
    @AuraEnabled
    public String filterClause { get; set; }
    @AuraEnabled public String otherFieldApiName{get;set;}
    @AuraEnabled public String otherFieldLabel{get;set;} // Parameter for toLabel alias
    // @AuraEnabled public String otherFieldApiName1{get;set;}
    @AuraEnabled
    public String searchString { get; set; }
    @AuraEnabled
    public String selectedRecordId { get; set; }
    @AuraEnabled
    public String parentRecordId { get; set; }
    @AuraEnabled
    public String parentFieldApiName { get; set; }
  }
}
