public without sharing class LogService {
  static List<LogWrapper> logs = new List<LogWrapper>();

  @TestVisible
  private static API Instance {
    get {
      if (Instance == null)
        Instance = (API) Type.forName('LogServiceImpl').newInstance();

      return Instance;
    }
    set;
  }

  public static void createLog(LogWrapper log) {
    getService().createLog(log);
  }

  public static void createLogs(List<LogWrapper> logs) {
    getService().createLogs(logs);
  }

  public interface API {
    void createLog(LogWrapper log);
    void createLogs(List<LogWrapper> log);
  }

  private static API getService() {
    return Instance;
  }

  public static void addLog(LogWrapper log) {
    logs.add(log);
  }

  public static void persistLogs() {
    createLogs(logs);
  }
}
