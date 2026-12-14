/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-27-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public with sharing class ContentDocumentLinkSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('ContentDocumentLinkSelector')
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
      'ContentDocumentId',
      'LinkedEntityId',
      'ContentDocument.Title',
      'ContentDocument.FileType'
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'ContentDocumentLink';
  }

  public List<ContentDocumentLink> selectByLinkedEntityIdAndContentTitle(
    Id linkedEntityId,
    String titlePattern,
    VenlinkDatabase.API db
  ) {
    if (linkedEntityId == null || String.isBlank(titlePattern)) {
      return new List<ContentDocumentLink>();
    }

    String query = String.format(
      'SELECT {0} FROM {1} WHERE LinkedEntityId = :p0 AND ContentDocument.Title LIKE :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ linkedEntityId, titlePattern });
  }

  public List<ContentDocumentLink> selectById(
    Set<Id> ids,
    VenlinkDatabase.API db
  ) {
    if (ids == null || ids.isEmpty()) {
      return new List<ContentDocumentLink>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE Id IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, ids);
  }

  public List<ContentDocumentLink> selectByParentId(
    Set<Id> accIds,
    VenlinkDatabase.API db
  ) {
    if (accIds == null || accIds.isEmpty()) {
      return new List<ContentDocumentLink>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE LinkedEntityId IN :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, accIds);
  }

  public List<ContentDocumentLink> selectByLinkedEntityIdAndTitlePattern(
    Id linkedEntityId,
    String titlePattern,
    VenlinkDatabase.API db
  ) {
    if (linkedEntityId == null || String.isBlank(titlePattern)) {
      return new List<ContentDocumentLink>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE LinkedEntityId = :p0 AND ContentDocument.Title LIKE :p1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ linkedEntityId, titlePattern });
  }

  public List<ContentDocumentLink> selectByContentDocumentIdAndLinkedEntityId(
    Id contentDocumentId,
    Id linkedEntityId,
    VenlinkDatabase.API db
  ) {
    if (contentDocumentId == null || linkedEntityId == null) {
      return new List<ContentDocumentLink>();
    }

    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + 'WHERE ContentDocumentId = :p0 AND LinkedEntityId = :p1 LIMIT 1',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, new List<Object>{ contentDocumentId, linkedEntityId });
  }

  public interface API {
    List<ContentDocumentLink> selectByLinkedEntityIdAndContentTitle(
      Id linkedEntityId,
      String titlePattern,
      VenlinkDatabase.API db
    );
    List<ContentDocumentLink> selectById(Set<Id> ids, VenlinkDatabase.API db);
    List<ContentDocumentLink> selectByParentId(
      Set<Id> accIds,
      VenlinkDatabase.API db
    );
    List<ContentDocumentLink> selectByLinkedEntityIdAndTitlePattern(
      Id linkedEntityId,
      String titlePattern,
      VenlinkDatabase.API db
    );
    List<ContentDocumentLink> selectByContentDocumentIdAndLinkedEntityId(
      Id contentDocumentId,
      Id linkedEntityId,
      VenlinkDatabase.API db
    );
  }
}
