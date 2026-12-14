/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 01-01-2026
 * @last modified by  : Prem Pal - Hypermatica
 **/
public with sharing class EmailTemplateSelector implements API {
  @TestVisible
  private static API Instance {
    get {
      if (Instance == null) {
        Instance = (API) Type.forName('EmailTemplateSelector').newInstance();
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
      'HtmlValue', 
      'DeveloperName', 
      'Name', 
      'Subject',
      'Body' 
    };
    List<String> fieldList = new List<String>(fields);
    return String.join(fieldList, ',');
  }

  public String getSObjectName() {
    return 'EmailTemplate';
  }

  public List<EmailTemplate> selectByDeveloperName(
    Set<String> developerNames,
    VenlinkDatabase.API db
  ) {
    String query = String.format(
      'SELECT {0} ' + 'FROM {1} ' + ' Where DeveloperName = :p0',
      new List<String>{ getFieldListString(), getSObjectName() }
    );

    return db.selectMultiple(query, developerNames);
  }

  public List<EmailTemplate> selectByDeveloperNameComplete(
    String developerName,
    VenlinkDatabase.API db
  ) {
    if (String.isBlank(developerName)) {
      return new List<EmailTemplate>();
    }

    String query = 'SELECT Id, Subject, HtmlValue FROM EmailTemplate WHERE DeveloperName = :p0 LIMIT 1';
    return db.selectMultiple(query, new List<String>{ developerName });
  }

  public interface API {
    List<EmailTemplate> selectByDeveloperName(
      Set<String> developerNames,
      VenlinkDatabase.API db
    );
    List<EmailTemplate> selectByDeveloperNameComplete(
      String developerName,
      VenlinkDatabase.API db
    );
  }
}
