/*
 * Copyright 2021 GraphiteRx, inc. All rights reserved.
 */
public with sharing class VenlinkDatabase {
  private static final DatabaseReader DATABASE_READER = new DatabaseReader();

  private static VenlinkDatabase.API s_withSharing = new WithSharing();
  private static VenlinkDatabase.API s_withoutSharing = new WithoutSharing();

  public static VenlinkDatabase.API getWithSharingInstance() {
    return s_withSharing;
  }

  public static void setWithSharingInstance(VenlinkDatabase.API value) {
    s_withSharing = value;
  }

  public static VenlinkDatabase.API getWithoutSharingInstance() {
    return s_withoutSharing;
  }

  public static void setWithoutSharingInstance(VenlinkDatabase.API value) {
    s_withoutSharing = value;
  }

  private inherited sharing class DatabaseReader {
    private Object p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10;

    private void initParams(Object[] p) {
      Integer size = p != null ? p.size() : 0;
      p0 = size > 0 ? p[0] : null;
      p1 = size > 1 ? p[1] : null;
      p2 = size > 2 ? p[2] : null;
      p3 = size > 3 ? p[3] : null;
      p4 = size > 4 ? p[4] : null;
      p5 = size > 5 ? p[5] : null;
      p6 = size > 6 ? p[6] : null;
      p7 = size > 7 ? p[7] : null;
      p8 = size > 8 ? p[8] : null;
      p9 = size > 9 ? p[9] : null;
      p10 = size > 10 ? p[10] : null;
    }

    private void clearParams() {
      p0 = p1 = p2 = p3 = p4 = p5 = p6 = p7 = p8 = p9 = p10 = null;
    }

    public SObject selectSingle(String query, Object p0) {
      return Database.query(query);
    }

    public SObject selectSingle(String query, Object[] p) {
      try {
        initParams(p);
        return Database.query(query);
      } finally {
        clearParams();
      }
    }

    public List<SObject> selectMultiple(String query, Object p0) {
      System.debug('query: ' + query);
      return Database.query(query);
    }

    public List<SObject> selectMultiple(String query, Object[] p) {
      try {
        initParams(p);
        System.debug('query: ' + query);
        return Database.query(query);
      } finally {
        clearParams();
      }
    }
  }

  private with sharing class WithSharing implements API {
    public SObject selectSingle(String query, Object p0) {
      return DATABASE_READER.selectSingle(query, p0);
    }

    public SObject selectSingle(String query, Object[] p) {
      return DATABASE_READER.selectSingle(query, p);
    }

    public List<SObject> selectMultiple(String query, Object p0) {
      return DATABASE_READER.selectMultiple(query, p0);
    }

    public List<SObject> selectMultiple(String query, Object[] p) {
      return DATABASE_READER.selectMultiple(query, p);
    }
  }

  private without sharing class WithoutSharing implements API {
    public SObject selectSingle(String query, Object p0) {
      return DATABASE_READER.selectSingle(query, p0);
    }

    public SObject selectSingle(String query, Object[] p) {
      return DATABASE_READER.selectSingle(query, p);
    }

    public List<SObject> selectMultiple(String query, Object p0) {
      return DATABASE_READER.selectMultiple(query, p0);
    }

    public List<SObject> selectMultiple(String query, Object[] p) {
      return DATABASE_READER.selectMultiple(query, p);
    }
  }

  public interface API {
    SObject selectSingle(String query, Object p);
    SObject selectSingle(String query, Object[] p);

    List<SObject> selectMultiple(String query, Object p0);
    List<SObject> selectMultiple(String query, Object[] p);
  }
}
