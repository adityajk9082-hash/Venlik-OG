/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-03-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class ContentVersionSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('ContentVersionSelector').newInstance();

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
      'FileExtension',
      'Document_Type__c',
      'ContentDocumentId',
      'PathOnClient',
      'ContentSize',
      'IsLatest',
      'FileType',
      'VersionData'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'ContentVersion';
  }

  public List<ContentVersion> selectById(Set<Id> ids, VenlinkDatabase.API db) {
    if (ids == null || ids.isEmpty()) {
      return new List<ContentVersion>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<ContentVersion> selectByContentDocumentIds(
    Set<Id> documentIds,
    VenlinkDatabase.API db
  ) {
    if (documentIds == null || documentIds.isEmpty()) {
      return new List<ContentVersion>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE ContentDocumentId IN :p0 AND IsLatest=true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, documentIds);
  }

  public List<ContentVersion> selectByContentDocumentIdsAndTitlePattern(
    Set<Id> documentIds,
    String titlePattern,
    VenlinkDatabase.API db
  ) {
    if (documentIds == null || documentIds.isEmpty() || String.isBlank(titlePattern)) {
      return new List<ContentVersion>();
    }

    String query = String.format(
      'SELECT {0} ' +
        'FROM {1} ' +
        'WHERE ContentDocumentId IN :p0 AND Title LIKE :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Object>{ documentIds, titlePattern });
  }

  // public List<ContentVersion> selectByTitle(
  //   String title,
  //   VenlinkDatabase.API db
  // ) {
  //   if (String.isBlank(title)) {
  //     return new List<ContentVersion>();
  //   }
  //   String query = String.format(
  //     'SELECT {0} FROM {1} WHERE Title = :p0',
  //     new List<String>{ getFieldListString(), getSObjectName() }
  //   );
  //   return db.selectMultiple(query, new List<String>{ title });
  // }

  public List<ContentVersion> selectByTitle(String searchKey, VenlinkDatabase.API db) {
        if (String.isBlank(searchKey)) {
            return new List<ContentVersion>();
        }
        // Ensure wildcards are present and trim
        String pattern = searchKey.contains('%') ? searchKey : '%' + searchKey + '%';
        pattern = pattern.replace('\'', '\\\'');
        // Use bind variable for pattern
        String query =
            'SELECT ' + getFieldListString() +
            ' FROM ' + getSObjectName() +
            ' WHERE Title LIKE \'' + pattern + '\'';
        System.debug('ContentDocumentSelector.selectByTitleLike - Query: ' + query);
        System.debug('selectByTitle - pattern: ' + pattern);
        List<ContentVersion> results = db.selectMultiple(query, new List<String>{ pattern });
        System.debug('ContentDocumentSelector.selectByTitleLike - Results size: ' + results.size());
        for (ContentVersion cv : results) {
            System.debug('ContentVersionSelector.selectByTitle - Found Title: "' + cv.Title + '"');
        }
        return results;
    }

  public List<ContentVersion> selectByContentDocumentId(
    Id contentDocumentId,
    VenlinkDatabase.API db
  ) {
    if (contentDocumentId == null) {
      return new List<ContentVersion>();
    }
    String query = String.format(
      'SELECT {0} FROM {1} WHERE ContentDocumentId = :p0 AND IsLatest=true',
      new List<String>{ getFieldListString(), getSObjectName() }
    );
    return db.selectMultiple(query, new List<Id>{ contentDocumentId });
  }

  public interface API {
    List<ContentVersion> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<ContentVersion> selectByContentDocumentIds(
      Set<Id> documentIds,
      VenlinkDatabase.API db
    );
    // List<ContentVersion> selectByTitle(
    //   String title,
    //   VenlinkDatabase.API db
    // );
    List<ContentVersion> selectByContentDocumentIdsAndTitlePattern(
      Set<Id> documentIds,
      String titlePattern,
      VenlinkDatabase.API db
    );
    List<ContentVersion> selectByContentDocumentId(
      Id contentDocumentId,
      VenlinkDatabase.API db
    );

    List<ContentVersion> selectByTitle(String searchKey, VenlinkDatabase.API db);
  }
}
