public with sharing class Cust_LocationService {
    @TestVisible
    private static API Instance {
        get {
            if (Instance == null)
                Instance = (API) Type.forName('Cust_LocationServiceImpl').newInstance();
            return Instance;
        }
        set;
    }

    private static API getService() {
        return Instance;
    }


@AuraEnabled
public static Object saveLocation(Object formData) {
    try {
        if (formData instanceof Map<String, Object>) {
            return getService().saveLocation((Map<String, Object>)formData);
        } else if (formData instanceof LocationWrapper) {
            return getService().saveLocation((LocationWrapper)formData);
        }
        return null;
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
    }
}
@AuraEnabled
public static Object getLocationNames() {
    try {
        return getService().getLocationNames();
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
        return null;
    }
}

@AuraEnabled
public static void deleteLocation(Id locationId) {
    try {
        getService().deleteLocation(locationId);
    } catch (Exception e) {
        new CustomAuraHandledException().throwException(e);
    }
}

    //Interface Definition for Implementation Contract
    public interface API {
        String saveLocation(LocationWrapper locationWrapper);
        Map<String, Object> saveLocation(Map<String, Object> formData);
        List<LocationWrapper> getLocationNames();
        void deleteLocation(Id locationId);
    }
}
