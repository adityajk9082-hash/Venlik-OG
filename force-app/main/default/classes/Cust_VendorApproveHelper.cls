/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 12-09-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class Cust_VendorApproveHelper{
  public Id updateVendorOnboardingToApproved(String vendorId){
    System.debug('Vendor Id: ' + vendorId);
    Account vendorAccount = AccountSelector.newInstance().selectByIds(new Set<Id>{ vendorId }, VenlinkDatabase.getWithoutSharingInstance())[0];
    checkUserPermission(vendorAccount);
    closeOnboardingTask(vendorAccount);
     List<Insurance__c> insurancesList = InsuranceSelector.newInstance()
      .selectByAccountId(
        new Set<Id>{ vendorId },
        VenlinkDatabase.getWithoutSharingInstance()
            );
    if (vendorAccount.Account_Status__c == 'Active'){
      throw new CustomException('Vendor is already approved.');
    }
    // Call assessments based on Vendor Type requirements if Registration_Status__c is 'Vendor Registration'
    if (vendorAccount.Registration_Status__c == 'Vendor Registration' && vendorAccount.Vendor_Type__r != null) {
      // If parent account already has both H&S and Cyber Security assessments, skip sending emails to this child account
      Boolean skipAssessmentEmails = parentHasBothAssessments(vendorAccount);
     
      // Health & Safety Assessment
      if (vendorAccount.Vendor_Type__r.Health_Safety_Verification_Required__c == 'Yes' && !skipAssessmentEmails ) {
       // processForHealthAndSafetyAssessment(vendorAccount);
      }
      // Cyber Security Assessment
      if (vendorAccount.Vendor_Type__r.Cyber_Security_Verification_Required__c == 'Yes' && !skipAssessmentEmails ) {
       // processForCyberSecurityAssessment(vendorAccount);
      }
      // Comprehensive Due Diligence Assessment
      if (vendorAccount.Vendor_Type__r.Comprehensive_Due_Diligence_Required__c == 'Yes') {
        processForComprehensiveDueDiligence(vendorAccount);
      }
    }
    if (vendorAccount.Registration_Status__c == 'Vendor Registration' && vendorAccount.Answer_2__c == 'Yes'){
      vendorAccount.Registration_Status__c = 'Due Diligence';
      // // Send Business Verification only if Comprehensive Due Diligence is NOT required
      // if (vendorAccount.Vendor_Type__r?.Comprehensive_Due_Diligence_Required__c != 'Yes') {
      //   processForBusinessVerification(vendorAccount);
      // }
    } else if (vendorAccount.Registration_Status__c == 'Vendor Registration' && vendorAccount.Answer_2__c == 'No'){
      // Skip Due Diligence, check if Contract Negotiation is required
      if (vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c == 'Yes' || 
          String.isBlank(vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c)) {
        vendorAccount.Registration_Status__c = 'Contract Negotiation';
        processForContractNegotitation(vendorAccount);
      } else {
        // Skip Contract Negotiation and move to Insurance logic
        processPostContractNegotiationFlow(vendorAccount, insurancesList);
      }
      // } else if (vendorAccount.Registration_Status__c == 'Business Verification'){
    } else if (vendorAccount.Registration_Status__c == 'Due Diligence'){
      // From Due Diligence, check if Contract Negotiation is required
      if (vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c == 'Yes' || 
          String.isBlank(vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c)) {
        vendorAccount.Registration_Status__c = 'Contract Negotiation';
        processForContractNegotitation(vendorAccount);
      } else {
        // Skip Contract Negotiation and move to Insurance logic
        processPostContractNegotiationFlow(vendorAccount, insurancesList);
      }
    } else if (vendorAccount.Registration_Status__c == 'Contract Negotiation' && vendorAccount.Answer_4__c == 'Yes'){
      vendorAccount.Registration_Status__c = 'Insurance Verification';
      // contractNegotiationAPPermissionNotification(vendorAccount);
      processForInsuranceVerification(vendorAccount);
    } else if (vendorAccount.Registration_Status__c == 'Contract Negotiation' && vendorAccount.Answer_4__c == 'No' && insurancesList.isEmpty()){
      //createCase(vendorAccount.Id, 'Complete Onboarding', 'Vendor Onboarding');
      processForInsuranceVerification(vendorAccount);
    vendorAccount.Registration_Status__c = 'Onboarding Complete';
      processForOnboardingComplete(vendorAccount);
    } else if (vendorAccount.Registration_Status__c == 'Insurance Verification'){
      //createCase(vendorAccount.Id, 'Complete Onboarding', 'Vendor Onboarding');
      vendorAccount.Registration_Status__c = 'Onboarding Complete';
      processForOnboardingComplete(vendorAccount);
    } else if (vendorAccount.Registration_Status__c == 'Onboarding Complete' && vendorAccount.Answer_2__c == 'No'){
      vendorAccount.Account_Status__c = 'Active';
      processForOnboardingCompleted(vendorAccount);
    } else if (vendorAccount.Registration_Status__c == 'Contract Negotiation' && vendorAccount.Answer_4__c == 'No' && insurancesList.size() > 0){
      vendorAccount.Registration_Status__c = 'Insurance Verification';
      processForInsuranceVerification(vendorAccount);
    } else if (vendorAccount.Registration_Status__c == 'Onboarding Complete'){
      vendorAccount.Account_Status__c = 'Active';      
    } else{
      throw new CustomException('Vendor status cannot progress further.');
    }
    update vendorAccount;
    
    Account updatedVendorAccount = AccountSelector.newInstance()
    .selectByIds(new Set<Id>{ vendorAccount.Id }, VenlinkDatabase.getWithoutSharingInstance())[0];
    
    if (updatedVendorAccount.Account_Status__c == 'Active' && updatedVendorAccount.Status__c == 'High Risk'){
      sendHighRiskOnboardingCompletedNotification(updatedVendorAccount);
    }
    return vendorAccount.Id;
  }

  private void closeOnboardingTask(Account vendorAccount){
    // close open task if any related to onboarding
    List<Task> openTasks = TaskSelector.newInstance().selectOpenTaskByWhatIdAndType(new Set<Id>{ vendorAccount.Id }, new Set<String>{ 'Onboarding' }, VenlinkDatabase.getWithoutSharingInstance());
    for (Task openTask : openTasks){
      //openTask.Status = 'Completed';
      openTask.Completed_By__c = UserInfo.getUserId();
      openTask.Completed_On__c = System.now();

    }
    update openTasks;
  }

  private void checkUserPermission(Account vendorAccount){
    if (vendorAccount.Registration_Status__c == 'Vendor Registration'){
      Boolean hasPermission = FeatureManagement.checkPermission('Customer_Portal_Accounting');
      if (!hasPermission){
        throw new CustomException('User is not part of Accouting team so not able to approve it.');
      }
      if (vendorAccount.Vendor_Type__r.Customer_Provides_Onboarding_Docs__c == 'No') {

        if (vendorAccount.Create_Username_and_Password_Completed__c != true ||
            vendorAccount.Company_Profile_Completed__c != true ||
            vendorAccount.Upload_Onboarding_Documents_Completed__c != true ||
            vendorAccount.Vendor_Account_Registration_Completed__c != true ||
            vendorAccount.Provide_Contact_Information_Completed__c != true) {

            throw new CustomException('Vendor approval cannot be completed because the vendor registration is incomplete.');
          }
      }
      // } else if (vendorAccount.Registration_Status__c == 'Business Verification'){
    } else if (vendorAccount.Registration_Status__c == 'Due Diligence'){
      Boolean hasPermission = FeatureManagement.checkPermission('Customer_Portal_Security');
      if (!hasPermission){
        throw new CustomException('User is not part of Security team so not able to approve it.');
      }
    } else if (vendorAccount.Registration_Status__c == 'Contract Negotiation'){
      // Only check Legal permission if Contract Negotiation is actually required
    if (vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c == 'Yes' || 
        String.isBlank(vendorAccount.Vendor_Type__r?.Does_Vendor_Require_Agreement__c)) {
      Boolean hasPermission = FeatureManagement.checkPermission('Customer_Portal_Legal');
      if (!hasPermission){
        throw new CustomException('User is not part of Legal team so not able to approve it.');
      }
    }
    } else if (vendorAccount.Registration_Status__c == 'Insurance Verification'){
      Boolean hasPermission = FeatureManagement.checkPermission('Customer_Portal_Insurance');
      if (!hasPermission){
        throw new CustomException('User is not part of Insurance team so not able to approve it.');
      }
    }
  }

  private void processForBusinessVerification(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.businessVerificationNotification(vendorAccount.Id);
  }

  // private void processForHealthAndSafetyAssessment(Account vendorAccount){
  //   Id taskWhatId = vendorAccount.ParentId != null ? vendorAccount.ParentId : vendorAccount.Id;
  //   String existingStatus = getAssessmentTaskStatus(taskWhatId, 'Conduct Health and Safety Assessment');
  //   if (existingStatus == 'Completed') {
  //     return;
  //   }
  //   Cust_NotificationService.conductHealthAndSafetyAssessmentNotification(vendorAccount.Id);
  //   if (existingStatus == null) {
  //     Task taskToCreate = new Task();
  //     taskToCreate.WhatId = taskWhatId;
  //     taskToCreate.Subject = 'Conduct Health and Safety Assessment';
  //     taskToCreate.Priority = 'Normal';
  //     taskToCreate.Status = 'Not Started';
  //     taskToCreate.ActivityDate = Date.today();
  //     taskToCreate.Description = 'Conduct Health and Safety Assessment';
  //     taskToCreate.Requester_Email__c = vendorAccount.Vendor_Request__r.CreatedBy.Email;
  //     taskToCreate.Requester_Name__c = vendorAccount.Vendor_Request__r.CreatedBy.Name;
  //     taskToCreate.Onboarding_Stage__c = 'Due Diligence';
  //     taskToCreate.Type = 'Onboarding';
  //     insert taskToCreate;
  //   }
  // }

  // private void processForCyberSecurityAssessment(Account vendorAccount){
  //   Id taskWhatId = vendorAccount.ParentId != null ? vendorAccount.ParentId : vendorAccount.Id;
  //   String existingStatus = getAssessmentTaskStatus(taskWhatId, 'Conduct Cyber Security Assessment');
  //   if (existingStatus == 'Completed') {
  //     return;
  //   }
  //   Cust_NotificationService.conductCyberSecurityAssessmentNotification(vendorAccount.Id);
  //   if (existingStatus == null) {
  //     Task taskToCreate = new Task();
  //     taskToCreate.WhatId = taskWhatId;
  //     taskToCreate.Subject = 'Conduct Cyber Security Assessment';
  //     taskToCreate.Priority = 'Normal';
  //     taskToCreate.Status = 'Not Started';
  //     taskToCreate.ActivityDate = Date.today();
  //     taskToCreate.Description = 'Conduct Cyber Security Assessment';
  //     taskToCreate.Requester_Email__c = vendorAccount.Vendor_Request__r.CreatedBy.Email;
  //     taskToCreate.Requester_Name__c = vendorAccount.Vendor_Request__r.CreatedBy.Name;
  //     taskToCreate.Onboarding_Stage__c = 'Due Diligence';
  //     taskToCreate.Type = 'Onboarding';
  //     insert taskToCreate;
  //   }
  // }

  private String getAssessmentTaskStatus(Id whatId, String subject) {
    List<Task> existing = TaskSelector.newInstance()
      .selectByWhatIdAndSubject(whatId, subject, VenlinkDatabase.getWithoutSharingInstance());
    return existing.isEmpty() ? null : existing[0].Status;
  }

  private void processForComprehensiveDueDiligence(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.conductComprehensiveDueDiligenceNotification(vendorAccount.Id);
  }

  private void processForContractNegotitation(Account vendorAccount){
    // send notification via mail and bellInsurance Verification
    Cust_NotificationService.ContractNegotiationNotification(vendorAccount.Id);
    // validate for approved contract record
  }

  private void sendHighRiskOnboardingCompletedNotification(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.sendHighRiskOnboardingCompletedNotification(vendorAccount.Id);
  }

  private void processForOnboardingCompleted(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.onboardingCompletedNotification(vendorAccount.Id);

    // validate for approved contract record
  }
private void processForInsuranceVerification(Account vendorAccount) {

    // Only validate for approved contracts if agreements are required
    if (
        vendorAccount.Vendor_Type__r != null &&
        (
            vendorAccount.Vendor_Type__r.Does_Vendor_Require_Agreement__c == 'Yes' ||
            String.isBlank(vendorAccount.Vendor_Type__r.Does_Vendor_Require_Agreement__c)
        )
    ) {
        List<Contract> approvedContracts =
            ContractSelector.newInstance()
                .selectByAccountIdForApproved(
                    new Set<Id>{ vendorAccount.Id },
                    VenlinkDatabase.getWithoutSharingInstance()
                );

        if (approvedContracts.isEmpty()) {
            throw new CustomException('No active agreement found.');
        }
    }

    // Send notification via mail and bell
    Cust_NotificationService.InsuranceVerificationNotification(vendorAccount.Id);
}


  private void processForOnboardingComplete(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.OnboardingCompleteNotification(vendorAccount.Id);
  }

  /**
   * Handles the flow when Contract Negotiation is skipped
   * This method determines the next step based on Answer_4__c and insurance records
   */
  private void processPostContractNegotiationFlow(Account vendorAccount, List<Insurance__c> insurancesList) {
    if (vendorAccount.Answer_4__c == 'Yes') {
      vendorAccount.Registration_Status__c = 'Insurance Verification';
      processForInsuranceVerification(vendorAccount);
    } else if (vendorAccount.Answer_4__c == 'No' && insurancesList.isEmpty()) {
      vendorAccount.Registration_Status__c = 'Onboarding Complete';
      processForOnboardingComplete(vendorAccount);
    } else if (vendorAccount.Answer_4__c == 'No' && insurancesList.size() > 0) {
      vendorAccount.Registration_Status__c = 'Insurance Verification';
      processForInsuranceVerification(vendorAccount);
    } else {
      // Default to Insurance Verification if Answer_4__c is not set
      vendorAccount.Registration_Status__c = 'Insurance Verification';
      processForInsuranceVerification(vendorAccount);
    }
  }

  /**
   * Returns true if the vendor's parent account already has both
   * Health & Safety and Cyber Security assessments present.
   * When true, assessment emails should NOT be sent to the child vendor account.
   */
  private Boolean parentHasBothAssessments(Account vendorAccount) {
    if (vendorAccount.ParentId == null) {
      return false;
    }
    List<Assessments__c> parentAssessments = AssessmentSelector.newInstance()
      .getByVendorWithFixedAssessmentTypes(
        new Set<Id>{ vendorAccount.ParentId },
        VenlinkDatabase.getWithoutSharingInstance()
      );
    Boolean hasHealthSafety = false;
    Boolean hasCyberSecurity = false;
    for (Assessments__c assessment : parentAssessments) {
      if (assessment.RecordType != null) {
        if (assessment.RecordType.DeveloperName == 'Health_and_Safety') {
          hasHealthSafety = true;
        } else if (assessment.RecordType.DeveloperName == 'Cyber_Security') {
          hasCyberSecurity = true;
        }
      }
    }
    return hasHealthSafety && hasCyberSecurity;
  }

  public class CustomException extends Exception{
  }

  private void contractNegotiationAPPermissionNotification(Account vendorAccount){
    // send notification via mail and bell
    Cust_NotificationService.contractNegotiationAPPermissionNotification(vendorAccount.Id);
    // validate for approved contract record
  }

}