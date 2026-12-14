public class Utility {
  public static string getFromAddressId() {
    OrgWideEmailAddress orgWideEmailAddresses = [
      SELECT Id, Address
      FROM OrgWideEmailAddress
      WHERE DisplayName = 'Support, Venlink'
      LIMIT 1
    ];
    return orgWideEmailAddresses.Id;
  }

    public static Integer getLevenshteinDistance(String s1, String s2) {
          if (String.isEmpty(s1)) return s2.length();
          if (String.isEmpty(s2)) return s1.length();
  
          List<List<Integer>> distance = new List<List<Integer>>();
          for (Integer i = 0; i <= s1.length(); i++) {
              List<Integer> row = new List<Integer>();
              for (Integer j = 0; j <= s2.length(); j++) {
                  if (i == 0) {
                      row.add(j);
                  } else if (j == 0) {
                      row.add(i);
                  } else {
                      row.add(0);
                  }
              }
              distance.add(row);
          }
  
          for (Integer i = 1; i <= s1.length(); i++) {
              for (Integer j = 1; j <= s2.length(); j++) {
                  Integer cost = (s1.charAt(i - 1) == s2.charAt(j - 1)) ? 0 : 1;
                  Integer deletion = distance[i - 1][j] + 1;
                  Integer insertion = distance[i][j - 1] + 1;
                  Integer substitution = distance[i - 1][j - 1] + cost;
                  distance[i][j] = Math.min(Math.min(deletion, insertion), substitution);
              }
          }
  
          return distance[s1.length()][s2.length()];
      }
  
      // ✅ Similarity Score from Levenshtein (0 to 100)
      public static Decimal getSimilarityScore(String s1, String s2) {
          if (String.isBlank(s1) && String.isBlank(s2)) return 100;
  
          s1 = s1 == null ? '' : s1.toLowerCase().trim();
          s2 = s2 == null ? '' : s2.toLowerCase().trim();
  
          Integer levDistance = getLevenshteinDistance(s1, s2);
          Integer maxLength = Math.max(s1.length(), s2.length());
  
          if (maxLength == 0) return 100;
  
          return (1 - ((Decimal)levDistance / maxLength)) * 100;
      }
  
      // ✅ Soundex algorithm (phonetic code)
      public static String getSoundex(String name) {
          if (String.isBlank(name)) return null;
  
          name = name.toUpperCase();
          Map<String, String> codes = new Map<String, String>{
              'B' => '1', 'F' => '1', 'P' => '1', 'V' => '1',
              'C' => '2', 'G' => '2', 'J' => '2', 'K' => '2', 'Q' => '2', 'S' => '2', 'X' => '2', 'Z' => '2',
              'D' => '3', 'T' => '3',
              'L' => '4',
              'M' => '5', 'N' => '5',
              'R' => '6'
          };
  
          String encoded = name.substring(0, 1);
          String previousCode = codes.get(encoded);
  
          for (Integer i = 1; i < name.length(); i++) {
              String ch = name.substring(i, i + 1);
              if (codes.containsKey(ch)) {
                  String code = codes.get(ch);
                  if (code != previousCode) {
                      encoded += code;
                      previousCode = code;
                  }
              } else {
                  previousCode = null;
              }
  
              if (encoded.length() == 4) break;
          }
  
          while (encoded.length() < 4) {
              encoded += '0';
          }
  
          return encoded;
      }
  
      // ✅ Optional: Compare if Soundex matches
      public static Boolean isSoundexMatch(String s1, String s2) {
          String code1 = getSoundex(s1);
          String code2 = getSoundex(s2);
          return code1 != null && code1 == code2;
      }

  //     public static Boolean isPartialMatchFlexible(String s1, String s2) {
  //     if (String.isBlank(s1) || String.isBlank(s2)) return false;
  
  //     s1 = s1.toLowerCase().trim();
  //     s2 = s2.toLowerCase().trim();
  
  //     for (String token1 : s1.split('\\s+')) {
  //         for (String token2 : s2.split('\\s+')) {
  //             if (token1.contains(token2) || token2.contains(token1)) {
  //                 return true;
  //             }
  //         }
  //     }
  
  //     return false;
  // }

   public static Boolean isPartialMatchFlexible(String s1, String s2) {
        if (String.isBlank(s1) || String.isBlank(s2)) return false;

        s1 = s1.toLowerCase().trim();
        s2 = s2.toLowerCase().trim();

        for (String token1 : s1.split('\\s+')) {
            for (String token2 : s2.split('\\s+')) {
                // 🔑 FIX: Only count partial match if tokens are >=3 chars
                if (token1.length() >= 3 && token2.length() >= 3) {
                    if (token1.contains(token2) || token2.contains(token1)) {
                        return true;
                    }
                }
            }
        }
        return false;
    }
}
