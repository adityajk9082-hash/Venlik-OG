/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-12-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class Cust_VendorEnrollHelper {
  public void enrollVendor(String vendorId) {
    Account vendor = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
      )[0];
    // List<Contact> primaryContacts = ContactSelector.newInstance()
    //   .selectByAccountIdWithType(
    //     new Set<Id>{ vendorId },
    //     'Primary',
    //     VenlinkDatabase.getWithoutSharingInstance()
    //   );
        List<AccountContactRelation> accountContactRelations =
    AccountContactRelationSelector.newInstance()
    .getAccountContactFromVendorIdAndContactType(
        new Set<Id>{ vendorId },
        new Set<String>{ 'Primary' },
        VenlinkDatabase.getWithoutSharingInstance()
    );
    if (accountContactRelations.isEmpty() ) {
      throw new CustomException(
        'Primary Contact is Missing. Please add a Primary Contact.'
      );
    }
    Address contactAddress = vendor?.ShippingAddress;
    Address accountAddress = vendor?.ShippingAddress;
    CertificialEnrollWrapper.Vendor vendorWrapper = new CertificialEnrollWrapper.Vendor();
    vendorWrapper.firstName = accountContactRelations[0]?.Contact.FirstName; //First Name of Vendor primary Contact.
    vendorWrapper.lastName = accountContactRelations[0]?.Contact.LastName; //Last Name of Vendor primary Contact.
    vendorWrapper.email = accountContactRelations[0]?.Contact.Email; //Email of Vendor primary Contact.
    vendorWrapper.addressLine1 = contactAddress?.getStreet(); // Address of Vendor primary Contact.
    vendorWrapper.addressLine2 = '';
    vendorWrapper.city = contactAddress?.getCity();
    vendorWrapper.state = contactAddress?.getState();
    vendorWrapper.country = contactAddress?.getCountry();
    vendorWrapper.postCode = contactAddress?.getPostalCode();
    vendorWrapper.companyName = vendor?.Name; //Name of Vendor Account.
    vendorWrapper.companyAddressLine1 = accountAddress?.getStreet(); // Physical Address of Vendor Account.
    vendorWrapper.companyAddressLine2 = '';
    vendorWrapper.companyCity = accountAddress?.getCity();
    vendorWrapper.companyPostalCode = accountAddress?.getPostalCode();
    vendorWrapper.companyState = accountAddress?.getState();
    vendorWrapper.companyCountry = accountAddress?.getCountry(); //.length() == 2 ? accountAddress?.getCountry() : 'US';
    vendorWrapper.taxId = vendor?.Tax_ID_Number__c; // Tax ID Number field of vendor Account.

    String requestorId = vendor?.Client_Account__r.Requestor_Id__c;

    if (requestorId == null) {
      throw new CustomException('Requestor not found. Please contact Support');
    }
    String supplierId = vendor?.Vendor_ID__c;
    if (supplierId == null) {
      throw new CustomException('Supplier ID not found. Please contact Support');
    }
    Certificial_Enrollment_Template_Config__c certiTemplate = getTemplateNameForVendorEnroll(
      vendorId
    );
    CertificialEnrollWrapper enrollWrapper = new CertificialEnrollWrapper(
      certiTemplate.Template_Name__c,
      requestorId,
      supplierId,
      Constants.isEvidenceRequest,
      Constants.instructionText,
      Constants.projectName,
      vendorWrapper
    );

    List<Certificial_Policy_Requirement_Mapping__mdt> policyReMapping = [
      SELECT Policy_Code__c, Policy_Name__c
      FROM Certificial_Policy_Requirement_Mapping__mdt
    ];

    Map<String, String> policyNameMap = new Map<String, String>();
    for (Certificial_Policy_Requirement_Mapping__mdt p : policyReMapping) {
      policyNameMap.put(p.Policy_Name__c, p.Policy_Code__c);
    }

    List<Integer> additionalPolicyTypes = new List<Integer>();
    if (
      riskAssessment != null &&
      certiTemplate.Allowed_Additional_Policy_Types__c != null
    ) {
      Set<String> applicablePolicyTypes = new Set<String>(
        certiTemplate.Allowed_Additional_Policy_Types__c.split(';')
      );
      if (
        riskAssessment.Vendor_provide_professional_service__c == 'Yes' &&
        applicablePolicyTypes.contains('Professional Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('Professional Liability'))
        );
      }
      if (
        riskAssessment.Own_Rent_Borrow_or_Lease_Equipment__c == 'Yes' &&
        applicablePolicyTypes.contains('Contractors Equipment Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('Contractors Equipment Liability'))
        );
      }
      if (
        riskAssessment.Vendor_use_any_aircraft_for_work__c == 'Yes' &&
        applicablePolicyTypes.contains('Aircraft Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('Aircraft Liability'))
        );
      }
      if (
        riskAssessment.Vendor_use_unmanned_aerial_vehicles__c == 'Yes' &&
        applicablePolicyTypes.contains('UAV/Drone Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('UAV/Drone Liability'))
        );
      }
      if (
        riskAssessment.Provide_Software_or_Access_Systems_Data__c == 'Yes' &&
        applicablePolicyTypes.contains('Cyber')
      ) {
        additionalPolicyTypes.add(Integer.valueOf(policyNameMap.get('Cyber')));
      }
      if (
        riskAssessment.Remove_Asbestos__c == 'Yes' &&
        applicablePolicyTypes.contains('Asbestos Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('Asbestos Liability'))
        );
      }
      if (
        riskAssessment.Drilling_Downhole_Underground_Work__c == 'Yes' &&
        applicablePolicyTypes.contains('Pollution Liability')
      ) {
        additionalPolicyTypes.add(
          Integer.valueOf(policyNameMap.get('Pollution Liability'))
        );
      }
    }

    enrollWrapper.addOnPolicyType = additionalPolicyTypes;
    String response = CertficialAPIIntegrationService.enrollVendor(
      enrollWrapper
    );

    EnrollResponse enrollResponse = (EnrollResponse) JSON.deserialize(
      response,
      EnrollResponse.class
    );

    if (
      enrollResponse != null &&
      enrollResponse.data != null &&
      enrollResponse.data.code == 200
    ) {
      Account vendorAccount = new Account(
        Id = vendorId,
        Certificial_Request_Id__c = enrollResponse.data.requestId + '',
        Overall_Account_Compliance__c = 'Pending Agent Response'
      );
      Database.update(new List<Account>{ vendorAccount }, true); 
      // Complete the REQUEST_INSURANCE_COVERAGE timeline tracker now that we have the Certificial Request ID
      TimelineTrackerController.completeInsuranceCoverageRequest(vendorId, enrollResponse.data.requestId + '');
      // Send email notification to the primary contact via email service
      Cust_EmailService.sendInsuranceNotification(
        vendor
      );

      // Start the enrollment status check first, then chain AddAgentWrapper
      try {
        System.enqueueJob(new EnrollmentStatusWrapper(vendorId, enrollResponse.data.requestId + ''), 2);
      } catch (Exception ex) {
        CustomException ce = new CustomException(
          'Error in queuing enrollment status: ' + ex.getMessage()
        );
      }
      
      // added delay of 2 seconds to avoid issue with certificial
      // System.enqueueJob(new AddAgentWrapper(vendorId), 2);
    } else {
      throw new CustomException('Enrollment Failed');
    }
  }

  public String uploadCOI(String vendorId, String fileName, Blob fileBody) {
    try {
      system.debug('Vendor ID--------uploadCOI---------------: ' + vendorId);
      system.debug('File Name--------uploadCOI---------------: ' + fileName);
      system.debug('File Body--------uploadCOI---------------: ' + fileBody);
      Integer policyRequestId = null;
      Account vendor = AccountSelector.newInstance()
        .selectByIds(
          new Set<Id>{ vendorId },
          VenlinkDatabase.getWithoutSharingInstance()
        )[0];
      policyRequestId = vendor != null && vendor.Policy_Request_ID__c != null
        ? Integer.valueOf(vendor.Policy_Request_ID__c)
        : null;
      system.debug('Policy Request ID-------------------------: ' + policyRequestId);
      String base64FileContent = EncodingUtil.base64Encode(fileBody);
      system.debug('Base64 File Content-------------------------: ' + base64FileContent);
      String agentEmail = '';
      String certificateDocName = fileName;
      String priority = 'Standard';

      Map<String, Object> payload = new Map<String, Object>{
        'policyRequestId' => policyRequestId,
        'agentEmail' => agentEmail,
        'certificateDocName' => certificateDocName,
        'priority' => priority,
        'fileContent' => base64FileContent
      };
      system.debug('Payload-------------------------: ' +  payload.keySet());
      String requestBody = JSON.serialize(payload);
      system.debug('Request Body-------------------------: ' + requestBody);
      String response = CertficialAPIIntegrationService.coiUpload(requestBody);
      system.debug('Response body-------------------------: ' + response);

      // If upload is successful, update the Insurance__c record using InsuranceSelector
      if (response != null && response.contains('success') && response.contains('200')) {
        try {
          List<Insurance__c> insuranceRecords = InsuranceSelector.newInstance()
            .selectByAccountId(new Set<Id>{vendorId}, VenlinkDatabase.getWithoutSharingInstance());
          
          if (!insuranceRecords.isEmpty()) {
            Insurance__c insuranceRecord = insuranceRecords[0];
            insuranceRecord.IsCoiUploaded__c = true;
            update insuranceRecord;
            system.debug('Insurance record updated successfully: ' + insuranceRecord.Id);
               // Complete the INSURANCE_AGENT_UPLOADED_COI_FOR_PROCESSING timeline tracker when COI is uploaded
            TimelineTrackerController.completeTimelineTrackerByCode(vendorId, TimelineTrackerConstants.INSURANCE_AGENT_UPLOADED_COI_FOR_PROCESSING);
          } else {
            system.debug('No Insurance record found for vendor: ' + vendorId);
          }
        } catch (Exception updateException) {
          system.debug('Error updating Insurance record: ' + updateException.getMessage());
        }
      }
      
      return response;
    } catch (Exception e) {
      Map<String, Object> errorResponse = new Map<String, Object>{
            'status' => 'error',
            'code' => 500,
            'message' => e.getMessage()
        };
        return JSON.serialize(errorResponse);
    }
  }

  public class AddAgentWrapper implements Queueable, Database.AllowsCallouts {
    String vendorId;
    public AddAgentWrapper(String vendorId) {
      this.vendorId = vendorId;
    }
    public void execute(System.QueueableContext ctx) {
      try {
        // List<Contact> contacts = ContactSelector.newInstance()
        //   .selectByAccountIdWithType(
        //     new Set<Id>{ vendorId },
        //     'Insurance Broker',
        //     VenlinkDatabase.getWithoutSharingInstance()
        //   );
        List<AccountContactRelation> ACR = AccountContactRelationSelector.newInstance()
          .getAccountContactFromVendorIdAndContactType(
            new Set<Id>{ vendorId },
            new Set<String>{ 'Insurance Broker' },
            VenlinkDatabase.getWithoutSharingInstance()
          );

        Set<Id> contactIds = new Set<Id>();
        for (AccountContactRelation AccountCR : ACR) {
          contactIds.add(AccountCR.ContactId);
        }
        Cust_VendorService.addContactAgentForVendor(vendorId, contactIds);
      } catch (Exception ex) {
        LogWrapper logWrapper = new LogWrapper();
        logWrapper.logType = 'Error Log';
        logWrapper.errorMessage = 'Error - ' + ex.getMessage();
        logWrapper.stackTrace = ex.getStackTraceString();
        logWrapper.module = 'Enroll Vendor';
        logWrapper.method = 'AddAgentWrapper.execute.handle';
        logWrapper.parameters = vendorId;
        LogService.addLog(logWrapper);
        logService.persistLogs();
      }
    }
  }
  
  /**
   * @description Separate Queueable class for S3 COI processing to avoid mixed DML issues
   */
  public class S3COIProcessorWrapper implements Queueable, Database.AllowsCallouts {
    String vendorId;
    String policyRequestId;
    Boolean chainToAddAgent;
    
    public S3COIProcessorWrapper(String vendorId, String policyRequestId) {
      this.vendorId = vendorId;
      this.policyRequestId = policyRequestId;
      this.chainToAddAgent = false; // Default to not chaining
    }
    
    public S3COIProcessorWrapper(String vendorId, String policyRequestId, Boolean chainToAddAgent) {
      this.vendorId = vendorId;
      this.policyRequestId = policyRequestId;
      this.chainToAddAgent = chainToAddAgent;
    }
    
    public void execute(System.QueueableContext ctx) {
      try {
        system.debug('Starting S3 COI processing for vendor: ' + vendorId);
        checkAndProcessCOIFiles(vendorId, policyRequestId);
        
        // Chain to AddAgentWrapper if requested
        if (chainToAddAgent) {
          System.enqueueJob(new AddAgentWrapper(vendorId));
        }
        
      } catch (Exception ex) {
        system.debug('Error in S3 COI processing: ' + ex.getMessage());
        logError('Error in S3 COI processing: ' + ex.getMessage(), 
                'execute', vendorId + ', ' + policyRequestId, ex);
      }
    }
    
    /**
     * @description Checks if COI is uploaded and processes S3 files if needed
     * @param vendorId The vendor account ID
     * @param policyRequestId The policy request ID from enrollment
     */
    private void checkAndProcessCOIFiles(String vendorId, String policyRequestId) {
      try {
        // Query vendor account with Registration_Status__c filter
        Set<String> allowedStatuses = new Set<String>{'Onboarding Complete', 'Insurance Verification'};
        
        List<Account> vendors = AccountSelector.newInstance()
          .selectByIdsWithRegistrationStatus(
            new Set<Id>{ vendorId },
            allowedStatuses,
            VenlinkDatabase.getWithoutSharingInstance()
          );
        
        // Check if account exists with allowed registration status
        if (vendors.isEmpty()) {
          system.debug('No account found with allowed Registration Status for vendor: ' + vendorId + '. Required statuses: ' + allowedStatuses);
          return; // Exit early if account doesn't have the required status
        }
        
        Account vendor = vendors[0];
        system.debug('Found vendor with Registration Status: ' + vendor.Registration_Status__c);
        
        // Check if COI is already uploaded
        List<Insurance__c> insuranceRecords = InsuranceSelector.newInstance()
          .selectByAccountId(new Set<Id>{vendorId}, VenlinkDatabase.getWithoutSharingInstance());
        
        if (insuranceRecords.isEmpty()) {
          system.debug('No Insurance record found for vendor: ' + vendorId);
          return;
        }
        
        Insurance__c insuranceRecord = insuranceRecords[0];
        if (insuranceRecord.IsCoiUploaded__c == true) {
          system.debug('COI already uploaded for vendor: ' + vendorId);
          return;
        }
        
        
        String vendorExternalId = vendor.Vendor_ID__c;
        String clientName = vendor.Client_Account__r.Name;
        
        if (String.isBlank(vendorExternalId)) {
          system.debug('Vendor_ID__c is blank for account: ' + vendorId);
          logError('Vendor External ID is blank', 'checkAndProcessCOIFiles', vendorId + ', ' + policyRequestId, null);
          return;
        }
        
        if (String.isBlank(clientName)) {
          system.debug('Client Account Name is blank for account: ' + vendorId);
          logError('Client Account Name is blank', 'checkAndProcessCOIFiles', vendorId + ', ' + policyRequestId, null);
          return;
        }
        
        // Check AWS S3 for COI files
        List<S3FileWrapper> s3Files = checkS3ForCOIFiles(vendorExternalId, clientName);
        system.debug('Number of files found in S3: ' + s3Files.size());
        system.debug('S3 Files: ' + JSON.serialize(s3Files));
        
        if (s3Files.isEmpty()) {
          system.debug('No COI files found in S3 for vendor: ' + vendorExternalId);
          return;
        }
        
        // Find and process only the most recently modified file
        S3FileWrapper mostRecentFile = findMostRecentFile(s3Files);
        
        if (mostRecentFile != null) {
          system.debug('Processing most recent file: ' + mostRecentFile.fileName + 
                      ' (Last Modified: ' + mostRecentFile.lastModified + ')');
          processS3COIFile(vendorId, mostRecentFile, vendorExternalId, clientName);
        } else {
          system.debug('No valid file found to process for vendor: ' + vendorExternalId);
        }
        
      } catch (Exception ex) {
        system.debug('Error in checkAndProcessCOIFiles: ' + ex.getMessage());
        logError('Error checking and processing COI files: ' + ex.getMessage(), 
                'checkAndProcessCOIFiles', vendorId + ', ' + policyRequestId, ex);
      }
    }
    
    /**
     * @description Finds the file with the most recent modification date from the list
     * @param s3Files List of S3 file wrappers to evaluate
     * @return S3FileWrapper The file with the most recent lastModified date, null if list is empty
     */
    private S3FileWrapper findMostRecentFile(List<S3FileWrapper> s3Files) {
      if (s3Files == null || s3Files.isEmpty()) {
        return null;
      }
      
      S3FileWrapper mostRecentFile = null;
      DateTime mostRecentDate = null;
      
      system.debug('Evaluating ' + s3Files.size() + ' files to find most recent:');
      
      for (S3FileWrapper file : s3Files) {
        system.debug('File: ' + file.fileName + ', Last Modified: ' + file.lastModified);
        
        // Initialize with first file or update if current file is more recent
        if (mostRecentFile == null || 
            (file.lastModified != null && 
             (mostRecentDate == null || file.lastModified > mostRecentDate))) {
          mostRecentFile = file;
          mostRecentDate = file.lastModified;
        }
      }
      
      if (mostRecentFile != null) {
        system.debug('Selected most recent file: ' + mostRecentFile.fileName + 
                    ' (Last Modified: ' + mostRecentDate + ')');
      }
      
      return mostRecentFile;
    }
    
    /**
     * @description Processes a single COI file from S3 using pre-signed URL
     * @param vendorId The vendor account ID
     * @param s3File The S3 file wrapper containing file information
     * @param vendorExternalId The vendor external ID for S3 path
     * @param clientName The client account name for S3 path
     */
    private void processS3COIFile(String vendorId, S3FileWrapper s3File, String vendorExternalId, String clientName) {
      try {
        // Construct S3 key path
        String s3Key = 'vendor_documents/' + clientName + '/' + vendorExternalId + '/Insurance/' + s3File.fileName;
        system.debug('S3 Key for download: ' + s3Key);
        
        // Get pre-signed URL from Lambda API Gateway
        Map<String, String> downloadResult = downloadFileFromS3(s3Key);
        String presignedUrl = downloadResult.get('url');
        
        if (String.isNotBlank(presignedUrl)) {
          // Download file content using pre-signed URL
          Blob fileContent = downloadFileContentFromPresignedUrl(presignedUrl);
          
          if (fileContent != null && fileContent.size() > 0) {
            // Call uploadCOI method
            Cust_VendorEnrollHelper helper = new Cust_VendorEnrollHelper();
            String uploadResult = helper.uploadCOI(vendorId, s3File.fileName, fileContent);
            
            system.debug('COI Upload Result for file ' + s3File.fileName + ': ' + uploadResult);
            
            // Check if upload was successful
            if (String.isNotBlank(uploadResult) && 
                (uploadResult.contains('"status":"success"') || uploadResult.contains('"code":200'))) {
              system.debug('COI file ' + s3File.fileName + ' uploaded successfully for vendor: ' + vendorId);
            } else {
              system.debug('COI upload failed for file ' + s3File.fileName + ': ' + uploadResult);
            }
          } else {
            system.debug('Downloaded file content is null or empty for: ' + s3File.fileName);
          }
        } else {
          system.debug('Pre-signed URL is blank for file: ' + s3File.fileName);
        }
        
      } catch (Exception fileEx) {
        system.debug('Error processing COI file ' + s3File.fileName + ': ' + fileEx.getMessage());
        logError('Error processing COI file: ' + fileEx.getMessage(), 
                'processS3COIFile', vendorId + ', ' + s3File.fileName, fileEx);
      }
    }
    
    /**
     * @description Validates if the file is a valid COI document
     * @param fileName The name of the file
     * @return Boolean indicating if file is valid COI
     */
    private Boolean isValidCOIFile(String fileName) {
      if (String.isBlank(fileName)) {
        return false;
      }
      
      String lowerFileName = fileName.toLowerCase();
      // Check for common COI file extensions and naming patterns
      return (lowerFileName.endsWith('.pdf') || 
              lowerFileName.endsWith('.doc') || 
              lowerFileName.endsWith('.docx')) &&
             (lowerFileName.contains('coi') || 
              lowerFileName.contains('certificate') || 
              lowerFileName.contains('insurance'));
    }
    
    /**
     * @description Checks AWS S3 for COI files for the given vendor (uses existing Lambda API)
     * @param vendorExternalId The vendor external ID
     * @param clientName The client account name
     * @return List of S3 file wrappers
     */
    private List<S3FileWrapper> checkS3ForCOIFiles(String vendorExternalId, String clientName) {
      List<S3FileWrapper> files = new List<S3FileWrapper>();
      
      try {
        // Construct the vendor path for the Lambda API
        String vendorPath = 'vendor_documents/' + clientName + '/' + vendorExternalId;
        system.debug('Checking vendor files at path: ' + vendorPath);
        
        // Use the existing Lambda endpoint to get all vendor files
        String url = String.format(
          GET_VENDOR_FILES_URL,
          new List<String>{ EncodingUtil.urlEncode(vendorPath, 'UTF-8') }
        );
        System.debug('API URL: ' + url);

        // Call the external API
        String response = AWSAPIService.getAPICall(url);
        System.debug('### API Response: ' + response);

        // Parse the response to find Insurance folder files
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        List<Object> data = (List<Object>) responseMap.get('data');
        
        if (data != null) {
          // Look for the Insurance folder
          for (Object folderDataObj : data) {
            Map<String, Object> folderData = (Map<String, Object>) folderDataObj;
            String folderName = (String) folderData.get('folderName');
            
            // Check if this is the Insurance folder
            if ('Insurance'.equalsIgnoreCase(folderName)) {
              system.debug('Found Insurance folder');
              List<Object> folderFiles = (List<Object>) folderData.get('files');
              
              if (folderFiles != null) {
                for (Object fileDataObj : folderFiles) {
                  Map<String, Object> fileData = (Map<String, Object>) fileDataObj;
                  
                  S3FileWrapper file = new S3FileWrapper();
                  file.fileName = (String) fileData.get('fileName');
                  file.filePath = (String) fileData.get('key');
                  
                  // Parse lastModified if available
                  String lastModified = (String) fileData.get('lastModified');
                  if (String.isNotBlank(lastModified)) {
                    try {
                      file.lastModified = DateTime.valueOfGmt(lastModified.replace('T', ' ').replace('Z', ''));
                    } catch (Exception ex) {
                      file.lastModified = System.now();
                      system.debug('Error parsing lastModified date: ' + ex.getMessage());
                    }
                  } else {
                    file.lastModified = System.now();
                  }
                  
                  // Set file size if available
                  Integer fileSize = (Integer) fileData.get('fileSize');
                  file.fileSize = fileSize != null ? fileSize : 0;
                  
                  files.add(file);
                  system.debug('Found Insurance file: ' + file.fileName + ' at path: ' + file.filePath);
                }
              }
              break; // Found Insurance folder, no need to check other folders
            }
          }
        }
        
        if (files.isEmpty()) {
          system.debug('No files found in Insurance folder for vendor: ' + vendorExternalId + ', client: ' + clientName);
        } else {
          system.debug('Found ' + files.size() + ' files in Insurance folder for vendor: ' + vendorExternalId);
        }
        
      } catch (Exception ex) {
        system.debug('Error getting vendor files from Lambda: ' + ex.getMessage());
        logError('Error getting vendor files from Lambda: ' + ex.getMessage(), 
                'checkS3ForCOIFiles', vendorExternalId + ', ' + clientName, ex);
      }
      
      return files;
    }
    
    /**
     * @description Downloads a file from S3 using existing Lambda API Gateway
     * @param key The S3 key path for the file
     * @return Map containing the pre-signed URL
     */
    public Map<String, String> downloadFileFromS3(String key) {
      // Construct the API URL
      String url = String.format(
        YOUR_LAMBDA_API_GATEWAY_URL,
        new List<String>{ EncodingUtil.urlEncode(key, 'UTF-8') }
      );
      System.debug('API URL: ' + url);

      // Call the external API to download the file from S3
      String response = AWSAPIService.getAPICall(url);
      System.debug('### API Response: ' + response);

      // Parse the response to extract the pre-signed URL
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
        response
      );
      String presignedUrl = (String) responseMap.get('url');
      System.debug('Pre-signed URL: ' + presignedUrl);

      // Return the pre-signed URL
      return new Map<String, String>{ 'url' => presignedUrl };
    }
    
    /**
     * @description Downloads file content using pre-signed URL
     * @param presignedUrl The pre-signed URL from Lambda API
     * @return Blob content of the downloaded file
     */
    private Blob downloadFileContentFromPresignedUrl(String presignedUrl) {
      try {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(presignedUrl);
        req.setMethod('GET');
        req.setTimeout(60000); // 60 seconds for file download
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() == 200) {
          system.debug('File downloaded successfully from pre-signed URL');
          return res.getBodyAsBlob();
        } else {
          system.debug('Failed to download file from pre-signed URL. Status: ' + res.getStatusCode());
          return null;
        }
        
      } catch (Exception ex) {
        system.debug('Error downloading file from pre-signed URL: ' + ex.getMessage());
        logError('Error downloading file from pre-signed URL: ' + ex.getMessage(), 
                'downloadFileContentFromPresignedUrl', presignedUrl, ex);
        return null;
      }
    }
    
    /**
     * @description Logs errors with proper context and formatting
     * @param errorMessage The error message
     * @param methodName The method where error occurred
     * @param parameters The method parameters
     * @param ex The exception (optional)
     */
    private void logError(String errorMessage, String methodName, String parameters, Exception ex) {
      try {
        LogWrapper logWrapper = new LogWrapper();
        logWrapper.logType = 'Error Log';
        logWrapper.errorMessage = errorMessage;
        logWrapper.stackTrace = ex != null ? ex.getStackTraceString() : 'No stack trace available';
        logWrapper.module = 'Enroll Vendor';
        logWrapper.method = 'S3COIProcessorWrapper.' + methodName;
        logWrapper.parameters = parameters;
        LogService.addLog(logWrapper);
        LogService.persistLogs();
      } catch (Exception logEx) {
        system.debug('Error logging: ' + logEx.getMessage());
      }
    }
  }

  public static void sleep(Integer secs) {
    Long epochToDate = System.currentTimeMillis();
    Long epochStop = epochToDate + (secs * 1000);

    while (epochToDate <= epochStop) {
      epochToDate = System.currentTimeMillis();
    }
  }

  // Method to fetch template name on the basis of Agreement Type 
  public static Assessments__c riskAssessment;
  public static final String YOUR_LAMBDA_API_GATEWAY_URL = '/services/vendorFile/downloadVendorFiles?key={0}';
  public static final String GET_VENDOR_FILES_URL = '/services/vendorFile/getVendorFiles?vendorId={0}';
  
  public static Certificial_Enrollment_Template_Config__c getTemplateNameForVendorEnroll(String accountId) {
    String templateName;
    List<Contract> contracts = ContractSelector.newInstance()
      .selectByAccountIdForApproved(
        new Set<Id>{ accountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    if (contracts.isEmpty()) {
      throw new CustomException(
        'Approved Agreement is Missing. Please check your Contracts.'
      );
    }

    String agreementType = contracts[0].Vendor_Agreement_Type__c;
    String clientId = contracts[0].Account.Client_Account__c;

    // Retrieve account risk tier for comparison
    List<Account> accounts = AccountSelector.newInstance()
      .selectByIds(
        new Set<Id>{ accountId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    String accountRiskTier = accounts[0].Vendor_Risk_Tier__c;
    

    List<Certificial_Enrollment_Template_Config__c> certificalConfigs = [
      SELECT
        Template_Name__c,
        Aggrement_Type__c,
        Sequence__c,
        Drilling_Downhole_Underground_Work__c,
        Transport_Hazardous_Materials__c,
        Utilize_Contract_Employees_Temp_Agencie__c,
        Assessment_Type__c,
        Allowed_Additional_Policy_Types__c,
        Is_Default__c,
        Risk_Tier__c
      FROM Certificial_Enrollment_Template_Config__c
      WHERE
        Client__c = :clientId
        AND Aggrement_Type__c = :agreementType
        AND Is_Active__c = :true
        AND Risk_Tier__c = :accountRiskTier
    ];
    if (certificalConfigs.isEmpty()) {
      throw new CustomException(
        'Agreement Type Template Not Found for ' +
          agreementType +
          '. Please Contact Venlink Support'
      );
    }

    Certificial_Enrollment_Template_Config__c defaultConfigTemplate = null;

    // // Retrieve account risk tier for comparison
    // List<Account> accounts = AccountSelector.newInstance()
    //   .selectByIds(
    //     new Set<Id>{ accountId },
    //     VenlinkDatabase.getWithoutSharingInstance()
    //   );
    // String accountRiskTier = accounts[0].Vendor_Risk_Tier__c;
    

    Set<String> uniqueAssessmentTypes = new Set<String>();
    uniqueAssessmentTypes.add('Risk'); // we need risk type for additional limits
    for (Certificial_Enrollment_Template_Config__c config : certificalConfigs) {
      if (config.Assessment_Type__c != null) {
        String uniqueAssName = config.Assessment_Type__c;
        uniqueAssessmentTypes.add(uniqueAssName);
      }
    }

    List<Assessments__c> assessments = AssessmentSelector.newInstance()
      .getByVendorAndActiveAssessmentType(
        new Set<Id>{ accountId },
        uniqueAssessmentTypes,
        VenlinkDatabase.getWithoutSharingInstance()
      );
    
    String certificialRequestId = AccountSelector.newInstance()
      .selectByIds(
      new Set<Id>{ accountId },
      VenlinkDatabase.getWithoutSharingInstance()
      )[0]?.Certificial_Request_Id__c;

    map<String, Assessments__c> assessmentTypeMap = new Map<String, Assessments__c>();
    for (Assessments__c assessment : assessments) {
      assessmentTypeMap.put(assessment.RecordType.Name, assessment);
      if (assessment.RecordType.Name == 'Risk') {
        riskAssessment = assessment;
      }
    }

    if (certificalConfigs.size() == 1) {
      return certificalConfigs[0];
    } else if (certificalConfigs.size() > 1) {
      for (Certificial_Enrollment_Template_Config__c t : certificalConfigs) {
        String uniqueAssName = t.Assessment_Type__c;
        Assessments__c assessment = assessmentTypeMap.get(uniqueAssName);
        
        if (assessment == null) {
          continue;
        }
        if (t.Transport_Hazardous_Materials__c == null) {
          continue;
        }
        if (
          t.Transport_Hazardous_Materials__c !=
          assessment.Vendor_transport_hazardous_material__c
        ) {
          continue;
        }
        if (t.Drilling_Downhole_Underground_Work__c == null) {
          continue;
        }
        if (
          t.Drilling_Downhole_Underground_Work__c !=
          assessment.Drilling_Downhole_Underground_Work__c
        ) {
          continue;
        }
        if (t.Utilize_Contract_Employees_Temp_Agencie__c == null) {
          continue;
        }
        if (
          t.Utilize_Contract_Employees_Temp_Agencie__c !=
          assessment.Utilize_Contract_Employees_Temp_Agencie__c
        ) {
          continue;
        }
        return t;
      }
    }
    for (Certificial_Enrollment_Template_Config__c t : certificalConfigs) {
      if (t.Is_Default__c == true) {
        defaultConfigTemplate = t;
        break;
      }
    }
    if (defaultConfigTemplate != null) {
      return defaultConfigTemplate;
    }
    
    for (Certificial_Enrollment_Template_Config__c t : certificalConfigs) {
      if (t.Is_Default__c == true) {
        defaultConfigTemplate = t;
        break;
      }
    }
    if (defaultConfigTemplate != null) {
      return defaultConfigTemplate;
    }
    
    throw new CustomException(
      'Default Certificial Template not found. Please contact Venlink Support'
    ); 
    
  }

  public class EnrollmentStatusWrapper implements Queueable, Database.AllowsCallouts {
  String vendorId;
  String certificialRequestId;
  
    public EnrollmentStatusWrapper(String vendorId, String certificialRequestId) {
      this.vendorId = vendorId;
      this.certificialRequestId = certificialRequestId;
    }
    
    public void execute(System.QueueableContext ctx) {
      try {
        if (String.isNotBlank(certificialRequestId)) {
          String policyRequestId = CertficialAPIIntegrationService.getEnrollmentStatus(certificialRequestId);
          system.debug('policyRequestId from enrollment status: ' + policyRequestId);
          
          if (String.isNotBlank(policyRequestId) && policyRequestId.isNumeric()) {
            // Update account with PolicyRequestId
            Account accToUpdate = new Account(
              Id = vendorId,
              Policy_Request_ID__c = policyRequestId
            );
            update accToUpdate;
            
            Insurance__c coi = new Insurance__c(
              Account__c = vendorId,
              Policy_Request_Id__c = policyRequestId
            );
            upsert coi Policy_Request_Id__c;
            
            system.debug('PolicyRequestId updated successfully: ' + policyRequestId);
            System.enqueueJob(new S3COIProcessorWrapper(vendorId, policyRequestId, true)); // true indicates it should chain to AddAgent
          } 
        }
        
      } catch (Exception ex) {
        LogWrapper logWrapper = new LogWrapper();
        logWrapper.logType = 'Error Log';
        logWrapper.errorMessage = 'Error getting enrollment status: ' + ex.getMessage();
        logWrapper.stackTrace = ex.getStackTraceString();
        logWrapper.module = 'Enroll Vendor';
        logWrapper.method = 'EnrollmentStatusWrapper.execute';
        logWrapper.parameters = vendorId + ', ' + certificialRequestId;
        LogService.addLog(logWrapper);
        logService.persistLogs();
        
        // Still try to execute AddAgentWrapper even if enrollment status fails
        try {
          System.enqueueJob(new AddAgentWrapper(vendorId));
        } catch (Exception e) {
          system.debug('Error chaining AddAgentWrapper: ' + e.getMessage());
        }
      }
    }
  }

  /**
   * @description Wrapper class for S3 file information
   */
  public class S3FileWrapper {
    public String fileName { get; set; }
    public String filePath { get; set; }
    public DateTime lastModified { get; set; }
    public Long fileSize { get; set; }
    
    public S3FileWrapper() {
      this.fileName = '';
      this.filePath = '';
      this.lastModified = System.now();
      this.fileSize = 0;
    }
  }

  public class CustomException extends Exception {
  }

  public class EnrollResponse {
    public String message;
    public String status;
    public EnrollResponseData data;
  }

  public class EnrollResponseData {
    public String status;
    public Integer code;
    public String message;
    public Integer requestId;
  }

  // Added missing coiResponseWrapper class to resolve dependency error
  public class coiResponseWrapper {
    public String status;
    public Integer code;
    public String message;
    public Object data;
  }

}
