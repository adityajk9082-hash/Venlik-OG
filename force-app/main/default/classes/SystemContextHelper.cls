public without sharing class SystemContextHelper {

    /**
     * Performs the given DML operation (insert, update, delete) on a single SObject.
     *
     * @param record The SObject to perform the DML on.
     * @param operation The DML operation type: 'insert', 'update', or 'delete' (case-insensitive).
     */
    public static void performDML(SObject record, String operation) {
        if (record == null || String.isBlank(operation)) {
            throw new IllegalArgumentException('SObject and operation must not be null or empty.');
        }

        String op = operation.trim().toLowerCase();

        if (op == 'insert') {
            insert record;
        } else if (op == 'update') {
            update record;
        } else if (op == 'delete') {
            delete record;
        } else {
            throw new IllegalArgumentException('Unsupported DML operation: ' + operation);
        }
    }

    /**
     * Performs the given DML operation (insert, update, delete) on a list of SObjects.
     *
     * @param records The list of SObjects to perform the DML on.
     * @param operation The DML operation type: 'insert', 'update', or 'delete' (case-insensitive).
     */
    public static void performDML(List<SObject> records, String operation) {
        if (records == null || records.isEmpty() || String.isBlank(operation)) {
            throw new IllegalArgumentException('List of SObjects and operation must not be null or empty.');
        }

        String op = operation.trim().toLowerCase();

        if (op == 'insert') {
            insert records;
        } else if (op == 'update') {
            update records;
        } else if (op == 'delete') {
            delete records;
        } else {
            throw new IllegalArgumentException('Unsupported DML operation: ' + operation);
        }
    }
}