public with sharing class ContentNoteSelector implements API {
     @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('ContentNoteSelector')
          .newInstance();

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
      'Title',
      'TextPreview',
      'CreatedBy.Name' , 
      'CreatedDate',
      'CreatedBy.LastName',
      'CreatedBy.FirstName',
      'Content'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'ContentNote';
  }
  
  public List<ContentNote> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    // Log the input IDs
    System.debug('Input IDs: ' + ids);

    // Check if the IDs are null or empty
    if (ids == null || ids.isEmpty()) {
        System.debug('IDs are null or empty. Returning an empty list.');
        return new List<ContentNote>();
    }

    // Construct the query
    String query = String.format(
        'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0  ORDER BY CreatedDate DESC',
        new List<String>{ getFieldListString(), getSObjectName() }
    );

    // Log the constructed query
    System.debug('Constructed Query: ' + query);

    // Execute the query and fetch the results
    List<ContentNote> result = db.selectMultiple(query, ids);

    // Log the query results
    System.debug('Query Results: ' + result);

    return result;
}


  public interface API {
    List<ContentNote> selectById(Set<Id> ids, VenlinkDatabase.API db);

  }
}