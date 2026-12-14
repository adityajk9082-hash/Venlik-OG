import { LightningElement, track, api, wire } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { NavigationMixin, CurrentPageReference } from "lightning/navigation"; // Import NavigationMixin
import { generateLogJs, getErrorMessage, log, initLogger } from "c/logger";
import { fireEvent } from "c/pubsub";
import VendorRequest from "@salesforce/schema/Vendor_Request__c";
import VendorAffiliated from "@salesforce/schema/Vendor_Request__c.Vendor_Affiliated_or_Related__c";
import saveVendorRequest from "@salesforce/apex/Cust_RequestHistoryCtrl.saveVendorRequest";
import moveFile from "@salesforce/apex/Cust_RequestHistoryCtrl.moveFile";
import getVendorTypeForCustomers from "@salesforce/apex/Cust_ConfigCtrl.getVendorTypeForCustomers";
import deleteContentDocument from "@salesforce/apex/Cust_RequestHistoryCtrl.deleteContentDocument";
import getCurrentUserAccountId from "@salesforce/apex/Cust_RequestHistoryCtrl.getCurrentUserAccountId";
import getVendorRequestDocumentsByUserSession from "@salesforce/apex/Cust_RequestHistoryCtrl.getVendorRequestDocumentsByUserSession";
import getVendorRequestAgreementDocumentsByUserSession from "@salesforce/apex/Cust_RequestHistoryCtrl.getVendorRequestAgreementDocumentsByUserSession";
import deleteFileFromS3 from "@salesforce/apex/Cust_VendorCtrl.deleteFileFromS3";
import getDocumentURLToPriview from "@salesforce/apex/Cust_VendorCtrl.getDocumentURLToPriview";
import downloadFileFromS3 from "@salesforce/apex/Cust_VendorCtrl.downloadFileFromS3";
import checkDuplicateVendorName from "@salesforce/apex/Cust_RequestHistoryCtrl.checkDuplicateVendorName";
import getVendorTypeById from "@salesforce/apex/Cust_RequestHistoryCtrl.getVendorTypeById";
import getvendorIdbyVendorRequestId from "@salesforce/apex/Cust_RequestHistoryCtrl.getvendorIdbyVendorRequestId";
import getContentVersionRecord from "@salesforce/apex/Cust_VendorCtrl.getContentVersionRecord";
import Id from "@salesforce/user/Id";
import getAccepetedFileFormats from "@salesforce/apex/Cust_KeyValueHelper.getTextValueForJS";
import vendorRequestEmployeesListRequiredMessage from "@salesforce/label/c.Cust_Vendor_Request_Form_Affiliate_Or_Related_Employees";
import vendorRequestOnboardingDocument from "@salesforce/label/c.Cust_Vendor_Request_Form_Upload_Onboarding_Document";
import vendorRequestContractDocument from "@salesforce/label/c.Cust_Vendor_Request_Form_Upload_Contract_Document";
import vendorRequestFileSize from "@salesforce/label/c.Cust_Vendor_Request_Form_Upload_File_Size";
import VendorRequestSuccessMessage from "@salesforce/label/c.Cust_Vendor_Request_Submission_Success_Message";
import VendorPhoneNumberValidation from "@salesforce/label/c.Cust_Vendor_Detail_About_Vendor_Phone_Number_Validation";

export default class CustVendorRequestForm extends NavigationMixin(
  LightningElement
) {
  @track showLoading = false;
  currentUserId = Id;
  currentUserAccountId = "";
  @track affiliatedList = [];
  @track vendorTypePicklistOptions = [];
  @track uploadedFileInfo = {};
  @track openDocumentPreviewModal = false;
  documentPreviewUrl;
  // selectedCategoriesList = [];
  @track vendorRequest = {
    accountName: "",
    phone: "",
    email: "",
    lastName: "",
    firstName: "",
    serviceBeingProvided: "",
    vendorType: "",
    vendorAffiliatedOrRelated: "",
    affiliateOrRelatedEmployees: "",
    selectedCategories: [],
    selectedVenlinkProducts: [],
    selectedLocations: [],
    onboardingFiles: [],
    contractFiles: [],
    files: []
  };
  @track selectedVendorTypeId;
  @track selectedVendorTypeName;
  uploadS3File = [];
  uploadOnboardingS3File = [];
  s3Documents = [];
  fileName = [];
  value = "";
  isStep1 = true;
  isStep2 = false;
  isStep3 = false;
  isExistAccountNameStep2 = false;
  userAcknowledgedDuplicates = false;
  isProcessingNext = false; // Flag to prevent multiple rapid clicks
  @track existRecords = [];
  @track exist1 = "";
  showQuestion3FileUpload = false;
  showQuestion1FileUpload = false;
  selectedContractFileType = "Agreements";
  selectedOnboardingFileType = "Tax";
  acceptedFormats = [];
  s3FolderName= "";
  tempVendorRequestAgreementDocuments = [];
  tempVendorRequestDocument = [];
  getvendorRequestDocumentFOrQuestion1 = [];

  @wire(CurrentPageReference)
  setCurrentPageReference(localPg) {
    this.pageRef = localPg;
  }

     handleRecordClick(event) {
        const vendorId = event.currentTarget.dataset.type;
        if (vendorId && vendorId.startsWith("001")) {
          // If vendorId is an Account ID, navigate to Account detail page
          this[NavigationMixin.GenerateUrl]({
            type: "standard__recordPage",
            attributes: {
              recordId: vendorId,
              objectApiName: "Account",
              actionName: "view"
            }
          })
          .then(url => {
            window.open(url, '_blank');
          });
        } else {
          // Otherwise, navigate to Vendor Request detail page
          this[NavigationMixin.GenerateUrl]({
            type: "standard__recordPage",
            attributes: {
              recordId: vendorId,
              objectApiName: "Vendor_Request__c",
              actionName: "view"
            }
          })
          .then(url => {
            window.open(url, '_blank');
          });
        }
      }

  handleEmailClick(event) {
    try {
      event.stopPropagation(); // Prevent row click event
      const email = event.currentTarget.dataset.email;
      if (email) {
        window.open(`mailto:${email}`, '_self');
      }
    } catch (error) {
      generateLogJs(
        error,
        "CustVendorRequestForm",
        "handleEmailClick",
        "LWC",
        ""
      );
    }
  }

  async connectedCallback() {
    await initLogger();
    this.getFileFormats();
    try {
      this.currentUserAccountId = await getCurrentUserAccountId();
      const vendorTypes = await getVendorTypeForCustomers();
      this.vendorTypePicklistOptions = vendorTypes.map((type) => ({
        label: type,
        value: type
      }));
      const timestamp = Date.now();
      this.s3FolderName = `${this.currentUserId}_${timestamp}`;
      this.updateServiceIndexes();
    } catch (error) {
      generateLogJs(
        error,
        "CustVendorRequestForm",
        "connectedCallback",
        "LWC",
        ""
      );
    }
  }

  get basePathToUploadOnboardingFileType() {
    return (
      "vendor_request/temp/" +
      this.s3FolderName +
      "/" +
      this.selectedOnboardingFileType
    );
  }

  handleOnboardingFileTypeChange(event) {
    this.selectedOnboardingFileType = event.target.value;
  }

  get basePathToUploadContractFile() {
    return (
      "vendor_request/temp/" +
      this.s3FolderName +
      "/" +
      this.selectedContractFileType
    );
  }

  handleCloseDocumentPreview() {
    this.openDocumentPreviewModal = false;
    this.documentPreviewUrl = "";
  }

    async getDocumentURLToPriview1(event) {
    const key = event.currentTarget.dataset.key;
    log("key", key);

    // Extract file extension
    const extension = key.split(".").pop().toLowerCase();

    // Handle .docx and .csv differently: skip modal and trigger download
    if (extension === "docx" || extension === "csv") {
      try {
        const result = await getDocumentURLToPriview({ objectKey: key });
        if (result) {
          // Open the result URL in a new tab to trigger download or native view
          window.open(result, "_blank");
        }
      } catch (error) {
        generateLogJs(
          error,
          "Cust_vendorDetailFiles",
          `getDocumentURLToPriview (.${extension})`,
          "LWC",
          "" + this.recordId
        );
      }
      return;
    }

    // For other file types, open preview modal
    this.openDocumentPreviewModal = true;
    try {
      const result = await getDocumentURLToPriview({ objectKey: key });
      this.documentPreviewUrl = result;
      log("Document URL to preview:", this.documentPreviewUrl);
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorDetailFiles",
        "getDocumentURLToPriview (Preview)",
        "LWC",
        "" + this.recordId
      );
    }
  }

  handleContractFileTypeChange(event) {
    this.selectedContractFileType = event.target.value;
  }

  async handleUploaded(event) {
    log("Received from child:", event.detail.uniqueFileName); // Log the received uniqueFileName
    this.uploadedFileName = event.detail.uniqueFileName; // Assign the value to this.uploadedFileName
    log("ggggggggggggg", this.uploadedFileName);

    const uploadedFileMeta = event.detail;
    log("Received uploaded file JSON from child:", uploadedFileMeta);

    // You can now use the metadata for further processing
    const { originalFileName, filePath, fileType, dateTimeStamp } =
      uploadedFileMeta;

    // Example: store it in a tracked property for UI rendering
    this.uploadedFileInfo = uploadedFileMeta;

    log("this.uploadedFileInfo", this.uploadedFileInfo);

    log(
      "this.uploadedFileInfo",
      JSON.stringify(this.uploadedFileInfo, null, 2)
    );
    log("this.uploadedFileName", this.uploadedFileName);
    this.getVendorRequestDocumentsTempS3();
    this.getVendorRequestAgreementDocumentsTempS3();
  }

  async getVendorRequestDocumentsTempS3() {
    try {
      const tempFolderPath = "vendor_request/temp/" + this.s3FolderName + "/";
      log("tempFolderPath", tempFolderPath);
      this.tempVendorRequestDocument =
        await getVendorRequestDocumentsByUserSession({
          userTempFolder: tempFolderPath
        });
      log(
        "tempVendorRequestDocument",
        JSON.stringify(this.tempVendorRequestDocument)
      );

      this.getvendorRequestDocumentFOrQuestion1 =
        this.tempVendorRequestDocument[0].files.filter(
          (file) => file.folderName != "Agreements"
        );

      log(
        "getvendorRequestDocumentFOrQuestion1",
        JSON.stringify(this.getvendorRequestDocumentFOrQuestion1)
      );
    } catch (error) {
      generateLogJs(
        error,
        "cust_vendorRequestForm",
        "getVendorRequestDocumentsTempS3",
        "LWC",
        ""
      );
    }
  }
  async getVendorRequestAgreementDocumentsTempS3() {
    try {
      const tempAgreementFolderPath =
        "vendor_request/temp/" + this.s3FolderName + "/Agreements/";
      log("tempFolderPath", tempAgreementFolderPath);
      this.tempVendorRequestAgreementDocuments =
        await getVendorRequestAgreementDocumentsByUserSession({
          userTempFolder: tempAgreementFolderPath
        });
      log(
        "tempVendorRequestAgreementDocuments",
        JSON.stringify(this.tempVendorRequestAgreementDocuments)
      );
    } catch (error) {
      generateLogJs(
        error,
        "cust_vendorRequestForm",
        "getVendorRequestDocumentsTempS3",
        "LWC",
        ""
      );
    }
  }

  async getFileFormats() {
    try {
      const result = await getAccepetedFileFormats({
        key: "Venlink_Upload_File_Types"
      });
      // console.log("---------result", result);
      if (result) {
        this.acceptedFormats = result.split(",").map((format) => format.trim());
      }
      // console.log("Accepted Formats:", JSON.stringify(this.acceptedFormats));
    } catch (error) {
      generateLogJs(
        error,
        "CustVendorRequestForm",
        "getAccepetedFileFormats",
        "LWC",
        ""
      );
    }
  }

  get options() {
    return [
      { label: "Yes", value: "option1" },
      { label: "No", value: "option2" }
    ];
  }

  affiliatedList = [
    { label: "Yes", value: "Yes" },
    { label: "No", value: "No" }
  ];

  yesNoOptions = [
    { label: "Yes", value: "Yes" },
    { label: "No", value: "No" }
  ];

  get showAffiliatedTextarea() {
    return this.vendorRequest.vendorAffiliatedOrRelated === "Yes";
  }

  get locationLookupfilterclause() {
    return `Client_Account__c = '${this.currentUserAccountId}' AND ParentLocation__c != NULL AND Is_Active__c = true`;
  }

  get serviceLookupfilterclause() {
    return `Customer__c = '${this.currentUserAccountId}' AND Is_Active__c = true` + " ORDER BY Name ASC";
  }

  get vendorTypeLookupfilterclause() {
    return `Client_Account__c = '${this.currentUserAccountId}' AND Is_Active__c = true`;
  }

  get displayVenlinkProducts() {
    return this.vendorRequest.selectedVenlinkProducts.map((product, index) => {
      return {
        ...product,
        displayName: product.displayName || product.name,
        formattedRiskTier: product.formattedRiskTier || '', 
        index: index
      };
    });
  }

  handleInputChange(event) {
    const field = event.target.dataset.field;
    this.vendorRequest[field] = event.target.value;
  }

  get showStep1Active() {
    return this.isStep1 || this.isExistAccountNameStep2;
  }

  // Dynamic class calculation for Step 2
  get step2Classes() {
    return (this.isStep2 || this.isStep3) && !this.isExistAccountNameStep2
      ? "w-5 h-5 border border-teal-500 rounded-full text-xs flex items-center justify-center"
      : "w-5 h-5 border border-gray-500 rounded-full text-xs flex items-center justify-center";
  }

  // Dynamic class calculation for Step 3
  get step3Classes() {
    return this.isStep3 && !this.isExistAccountNameStep2
      ? "w-5 h-5 border border-teal-500 rounded-full text-xs flex items-center justify-center"
      : "w-5 h-5 border border-gray-500 rounded-full text-xs flex items-center justify-center";
  }

  get step2IconClasses() {
    return (this.isStep2 || this.isStep3) && !this.isExistAccountNameStep2
      ? "w-4 h-4 text-teal-400 dark:text-white"
      : "w-4 h-4 text-gray-600 dark:text-white";
  }

  get step3IconClasses() {
    return this.isStep3 && !this.isExistAccountNameStep2
      ? "w-4 h-4 text-teal-400 dark:text-white"
      : "w-4 h-4 text-gray-600 dark:text-white";
  }

  @wire(getObjectInfo, { objectApiName: VendorRequest })
  vendorRequestMetadata;

  @wire(getPicklistValues, {
    recordTypeId: "$vendorRequestMetadata.data.defaultRecordTypeId",
    fieldApiName: VendorAffiliated
  })
  wiredAffiliatedValues({ error, data }) {
    if (data) {
      this.affiliatedList = data.values.map((result) => ({
        label: result.label,
        value: result.value
      }));
    } else if (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "wiredAffiliatedValues",
        "LWC",
        ""
      );
    }
  }

  handleInputChange(event) {
    try {
      const fieldName = event.target.name;
      let value = event.target.value.trim();
      this.vendorRequest[fieldName] = value;
      log("Field Name:", fieldName, "Value:", value);
      if (fieldName === "email") {
        const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
        if (!emailPattern.test(value)) {
          event.target.setCustomValidity("Please enter a valid email address.");
        } else {
          event.target.setCustomValidity("");
        }
        event.target.reportValidity();
      }

      if (fieldName === "phone") {
        let phone = value.replace("+1", "");
        let rawPhone = phone.replace(/\D/g, "");
        this.rawPhone = rawPhone.length;
        if (/^\d+$/.test(rawPhone)) {
          if (rawPhone.length === 10) {
            const formattedPhone = `+1(${rawPhone.slice(0, 3)}) ${rawPhone.slice(3, 6)}-${rawPhone.slice(6)}`;
            event.target.value = formattedPhone;
            this.vendorRequest[fieldName] = formattedPhone;
            event.target.setCustomValidity("");
          } else if (rawPhone.length === 0) {
            event.target.setCustomValidity("");
            this.vendorRequest[fieldName] = "";
          } else {
            event.target.setCustomValidity(
              "Phone number must be exactly 10 digits."
            );
            this.vendorRequest[fieldName] = rawPhone;
          }
        } else {
          event.target.setCustomValidity(
            "Phone number must contain only digits."
          );
          this.vendorRequest[fieldName] = rawPhone;
        }
        event.target.reportValidity();
      } else {
        this.vendorRequest[fieldName] = value;
      }

      if (fieldName === "accountName") {
        this.vendorRequest.accountName = value;
        if (value === "") {
          event.target.setCustomValidity("Complete this field.");
        } else {
          event.target.setCustomValidity("");
        }
        event.target.reportValidity();
      }

      if (fieldName === "firstName") {
        this.vendorRequest.firstName = value;
        if (value === "") {
          event.target.setCustomValidity("Complete this field.");
        } else {
          event.target.setCustomValidity("");
        }
        event.target.reportValidity();
      }

      if (fieldName === "lastName") {
        this.vendorRequest.lastName = value;
        if (value === "") {
          event.target.setCustomValidity("Complete this field.");
        } else {
          event.target.setCustomValidity("");
        }
        event.target.reportValidity();
      }

      log(
        "this.vendorRequest--------------",
        JSON.stringify(this.vendorRequest)
      );

      this.toggleFileUploadVisibility(fieldName, value);
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleInputChange",
        "LWC",
        ""
      );
    }
  }

  toggleFileUploadVisibility(fieldName, value) {
    if (fieldName === "hasW9PricingDepositSlip") {
      this.showQuestion1FileUpload = value === "Yes";
    } else if (fieldName === "hasAgreementOnFile") {
      this.showQuestion3FileUpload = value === "Yes";
    }
  }

  // handleCategorySelected(event) {
  //   try {
  //     const selectedCategory = {
  //       id: event.detail.id,
  //       name: event.detail.mainField
  //     };
  //     this.selectedCategoriesList.push(selectedCategory);
  //     const isDuplicate = this.vendorRequest.selectedCategories.some(
  //       (category) => category.id === selectedCategory.id
  //     );
  //     if (!isDuplicate) {
  //       this.vendorRequest.selectedCategories.push(selectedCategory);
  //     }
  //   } catch (error) {
  //     generateLogJs(
  //       error,
  //       "VlVendorRequestForm",
  //       "handleCategorySelected",
  //       "LWC",
  //       ""
  //     );
  //   }
  // }
  handleVenlinkProductSelected(event) {
    try {
      const currentIndex = this.vendorRequest.selectedVenlinkProducts.length;
      const riskTierFromDatabase = event.detail.subField || '';      
      const selectedVenlinkProduct = {
        id: event.detail.id,
        name: event.detail.mainField,
        riskTier: riskTierFromDatabase,
        formattedRiskTier: riskTierFromDatabase, 
        displayName: event.detail.mainField,
        index: currentIndex
      };      
      const isDuplicate = this.vendorRequest.selectedVenlinkProducts.some(
        (product) => product.id === selectedVenlinkProduct.id
      );
      if (!isDuplicate) {
        this.vendorRequest.selectedVenlinkProducts.push(selectedVenlinkProduct);
        this.updateServiceIndexes();
      }
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleVenlinkProductSelected",
        "LWC",
        ""
      );
    }
  }
  handleLocationSelected(event) {
    try {
      const selectedLocation = {
        id: event.detail.id,
        name: event.detail.mainField
      };
      // this.selectedCategoriesList.push(selectedLocation);
      const isDuplicate = this.vendorRequest.selectedLocations.some(
        (location) => location.name === selectedLocation.name
      );
      if (!isDuplicate) {
        this.vendorRequest.selectedLocations.push(selectedLocation);
      }
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleLocationSelected",
        "LWC",
        ""
      );
    }
  }

  async handleNext() {
    try {
      // Prevent multiple rapid clicks
      if (this.isProcessingNext) {
        return;
      }
      
      this.isProcessingNext = true;

      const allInputs = this.template.querySelectorAll(
        "lightning-input, lightning-textarea"
      );
      let isPhoneValid = true;
      const phoneInput = this.template.querySelector(
        "lightning-input[data-field='phone']"
      );
      if (phoneInput) {
        let phoneValue = phoneInput.value.replace(/\D/g, "");
        if (phoneValue.length > 10) {
          phoneValue = phoneValue.slice(0, 10);
        }
        if (phoneValue.length !== 10 && phoneValue.length !== 0) {
          fireEvent(this.pageRef, "showToastMessage", {
            message: VendorPhoneNumberValidation,
            type: "error",
            timeout: 10
          });
          isPhoneValid = false;
        }
      }
      let allValid = [...allInputs].reduce((validSoFar, inputCmp) => {
        inputCmp.reportValidity();
        return validSoFar && inputCmp.checkValidity();
      }, true);
        if (this.isStep1) {
            if (this.vendorRequest.vendorType == 0) {
              this.template.querySelector(".vendor-type-input-lookup").setValidityError("Please select at least one Vendor Type.");
                allValid = false;
            } else {
                this.template.querySelector(".vendor-type-input-lookup").setValidityError("");
            }
        }
      if(this.isStep2) {
        if(this.vendorRequest.selectedLocations.length == 0) {
          this.template.querySelector(".location-input-lookup").setValidityError('Please select at least one location.');
          allValid = false;
        } else {
          this.template.querySelector(".location-input-lookup").setValidityError("");
        }

        if(this.vendorRequest.selectedVenlinkProducts.length == 0) {
          this.template.querySelector(".service-input-lookup").setValidityError('Please select at least one service.');
          allValid = false;
        } else {
          this.template.querySelector(".service-input-lookup").setValidityError("");
        }
      }
      
      if (allValid && isPhoneValid) {
        // Only check for duplicates if we're on step 1 AND user hasn't already acknowledged duplicates
        if (this.isStep1) {
          // 🔄 Check for duplicates BEFORE advancing
          const result = await checkDuplicateVendorName({ vendorRequest: this.vendorRequest });
          this.existRecords = result.map((rec, idx) => ({
              ...rec,
              index: idx + 1  // 👈 This must match the template's {record.index}
            }));
          if (result && result.length > 0 ) {
            this.isValid = false;
            this.isStep2 = false; // 🚫 set flag to false if duplicate found
            this.isStep1 = false; // 🚫 set flag to false if duplicate found
            this.isStep3 = false; // 🚫 set flag to false if duplicate found
            this.isExistAccountNameStep2 = true; // 🚫 set flag to true if duplicate found
            this.isProcessingNext = false; // Reset the flag
            return; // 🚫 stop here if duplicate found
          }
        }
        
        this.isValid = true;
        if (this.isStep1) {
          this.isStep1 = false;
          this.isStep2 = true;
        } else if (this.isStep2 && !this.isExistAccountNameStep2) {
          this.isStep2 = false;
          this.isExistAccountNameStep2 = false;
          this.isStep3 = true;
        }
      } else {
        this.isValid = false;
        this.isProcessingNext = false; // Reset the flag
        return; // 🚫 Exit early when validation fails
      }
      
      // Reset the processing flag after successful navigation
      setTimeout(() => {
        this.isProcessingNext = false;
      }, 500); // Add small delay to prevent rapid successive clicks
      
    } catch (error) {
      this.isProcessingNext = false; // Reset the flag on error
      generateLogJs(error, "VlVendorRequestForm", "handleNext", "LWC", "");
    }
  }
  handleYes(event) {
    try {
      this.exist1 = event.currentTarget.dataset.type;
      if(this.exist1 == "yes") {
        this.userAcknowledgedDuplicates = true; // Mark that user has acknowledged duplicates
        this.isExistAccountNameStep2 = false;
        this.isStep1 = false;
        this.isStep2 = true;
        this.isProcessingNext = false; // Reset the flag when proceeding from duplicate screen
      }
    } catch (error) {
      generateLogJs(error, "VlVendorRequestForm", "handleYes", "LWC", "");
    }
  }

  handleNo() {
    try{
      this.userAcknowledgedDuplicates = false; // Reset the flag when user goes back
      this.isExistAccountNameStep2 = false;
      this.isStep1 = true;
      this.isStep2 = false;
      this.isStep3 = false;
      this.isProcessingNext = false; // Reset the flag when going back
    } catch (error) {
      generateLogJs(error, "VlVendorRequestForm", "handleNo", "LWC", "");
    }
  }

  handlePrevious() {
    try {
      if (this.isStep3) {
        this.isStep3 = false;
        this.isStep2 = true;
      } else if (this.isStep2) {
        this.isStep2 = false;
        this.isStep1 = true;
      } else if (this.isStep3) {
        this.isStep2 = false;
        this.isStep3 = true;
      }
    } catch (error) {
      generateLogJs(error, "VlVendorRequestForm", "handlePrevious", "LWC", "");
    }
  }

  handleRemoveCategory(event) {
    try {
      const categoryId = event.currentTarget.dataset.id;
      this.vendorRequest.selectedCategories =
        this.vendorRequest.selectedCategories.filter(
          (category) => category.id !== categoryId
        );
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleRemoveCategory",
        "LWC",
        ""
      );
    }
  }

  handleRemoveServices(event) {
    try {
      const serviceId = event.currentTarget.dataset.id;
      const index = event.currentTarget.dataset.index;
      // this.vendorRequest.selectedVenlinkProducts.splice(index, 1);

      this.vendorRequest.selectedVenlinkProducts =
        this.vendorRequest.selectedVenlinkProducts.filter(
          (service) => service.id !== serviceId
        );
        
      this.updateServiceIndexes();
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleRemoveServices",
        "LWC",
        ""
      );
    }
  }

  updateServiceIndexes() {
    try {
      this.vendorRequest.selectedVenlinkProducts = this.vendorRequest.selectedVenlinkProducts.map((product, index) => ({
        ...product,
        index: index,
        displayName: `${product.name}` 
      }));
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "updateServiceIndexes",
        "LWC",
        ""
      );
    }
  }

  handleRemoveLocations(event) {
    try {
      const serviceId = event.currentTarget.dataset.id;
      this.vendorRequest.selectedLocations =
        this.vendorRequest.selectedLocations.filter(
          (service) => service.id !== serviceId
        );
    } catch (error) {
      generateLogJs(
        error,
        "VlVendorRequestForm",
        "handleRemoveServices",
        "LWC",
        ""
      );
    }
  }

  handleVendorTypeSelected(event) {
      try {
          this.selectedVendorTypeId = event.detail.id;
          this.selectedVendorTypeName = event.detail.mainField;
          this.vendorRequest.vendorType = this.selectedVendorTypeId;
          log("Selected Vendor Type ID:", this.selectedVendorTypeId);
          log("Selected Vendor Type Name:", this.selectedVendorTypeName);
      } catch (error) {
          console.error(error);
      }
  }

  handleVendorTypeDeselected(event) {
      try {
          const deselectedVendorType = event.detail;
          if (deselectedVendorType) {
              this.selectedVendorTypeId = null;
              this.selectedVendorTypeName = null;
              this.vendorRequest.vendorType = null;
          }
      } catch (error) {
          generateLogJs(error, "VlVendorRequestForm", "handleVendorTypeDeselected", "LWC", "");
      }
  }

  handleModalClose() {
    const cancelEvent = new CustomEvent("cancel");
    this.dispatchEvent(cancelEvent);
  }

  async handleSaveVendorRequest() {
    try {
      const allInputs = this.template.querySelectorAll(
        "lightning-input,lightning-radio-group,lightning-textarea,lightning-combobox"
      );
      const allValid = [...allInputs].reduce((validSoFar, inputCmp) => {
        inputCmp.reportValidity();
        return validSoFar && inputCmp.checkValidity();
      }, true);
      if (!allValid) {
        return;
      }

      if (
        this.vendorRequest.vendorAffiliatedOrRelated === "Yes" &&
        (!this.vendorRequest.affiliateOrRelatedEmployees ||
          this.vendorRequest.affiliateOrRelatedEmployees.trim() === "")
      ) {
        // console.log(
        //   "vendorRequestEmployeesListRequiredMessage",
        //   vendorRequestEmployeesListRequiredMessage
        // );
        fireEvent(this.pageRef, "showToastMessage", {
          message: vendorRequestEmployeesListRequiredMessage,
          type: "error",
          timeout: 10
        });
        return;
      }

      if (
        this.vendorRequest.hasW9PricingDepositSlip == "Yes" &&
        this.tempVendorRequestDocument.length === 0
      ) {
        fireEvent(this.pageRef, "showToastMessage", {
          message: vendorRequestOnboardingDocument,
          type: "error",
          timeout: 10
        });
        return;
      }
      if (
        this.vendorRequest.hasAgreementOnFile == "Yes" &&
        this.tempVendorRequestAgreementDocuments.length === 0
      ) {
        fireEvent(this.pageRef, "showToastMessage", {
          message: vendorRequestContractDocument,
          type: "error",
          timeout: 10
        });
        return;
      }
      log("this.vendorRequest:", JSON.stringify(this.vendorRequest));

      this.showLoading = true;
      const vendorRequestId = await saveVendorRequest({
        vendorRequest: this.vendorRequest
      });

      // console.log("vendorRequestId:", vendorRequestId);
      fireEvent(this.pageRef, "showToastMessage", {
        message: VendorRequestSuccessMessage,
        type: "success",
        timeout: 10
      });


      if (
        this.tempVendorRequestDocument.length > 0 &&
        this.tempVendorRequestDocument[0].files?.length > 0
      ) {
        for (
          let i = 0;
          i < this.tempVendorRequestDocument[0].files.length;
          i++
        ) {
          // console.log(this.agreementDocuments[0].files[i].key);
          const moveAgrementFiles = await moveFile({
            sourceKey: this.tempVendorRequestDocument[0].files[i].key,
            destinationKey: `vendor_request/${vendorRequestId[0].vendorRequestName}/${this.tempVendorRequestDocument[0].files[i].folderName}/${this.tempVendorRequestDocument[0].files[i].fileName}`
          });
        }
      }
      let shouldNavigateToAccount = false;
      if (this.selectedVendorTypeId) {
        try {
          const vendorTypeDetails = await getVendorTypeById({
            vendorTypeId: this.selectedVendorTypeId
          });
          
          if (vendorTypeDetails && vendorTypeDetails.length > 0) {
            shouldNavigateToAccount = vendorTypeDetails[0].skipVendorRequestApproval;
          }
        } catch (error) {
          console.error('Error getting vendor type details:', error);
          shouldNavigateToAccount = false;
        }
      }
      
      if (shouldNavigateToAccount) {
        this.navigateToAccountPage(vendorRequestId[0].vendorRequestId);
      } else {
        this.navigateToVendorDetailPage(vendorRequestId[0].vendorRequestId);
      }
      this.showLoading = false;
    } catch (error) {
      fireEvent(this.pageRef, "showToastMessage", {
        message: getErrorMessage(error),
        type: "error",
        timeout: 10
      });

      generateLogJs(
        error,
        "cust_vendorRequestForm",
        "handleSaveVendorRequest",
        "LWC",
        "",
        null
      );
    }

    this.showLoading = false;
  }

  navigateToVendorDetailPage(recordId) {
    try {
      this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
          recordId: recordId,
          objectApiName: "Vendor_Request__c",
          actionName: "view"
        }
      });
    } catch (error) {
      generateLogJs(
        error,
        "cust_VendorRequestForm",
        "navigateToVendorDetailPage",
        "LWC",
        {},
        null
      );
    }
  }

  async navigateToAccountPage(vendorRequestId) {
    try {
      this.showLoading = true;
      const intervalId = setInterval(async () => {
        try {
          const vendorId = await getvendorIdbyVendorRequestId({
            vendorRequestId: vendorRequestId
          });
          
          if (vendorId != null && vendorId !== undefined) {
            clearInterval(intervalId);
            this.showLoading = false;
            
            this[NavigationMixin.Navigate]({
              type: "standard__recordPage",
              attributes: {
                recordId: vendorId,
                objectApiName: "Account",
                actionName: "view"
              }
            });
          }
        } catch (pollingError) {
          console.error('Error during polling for account:', pollingError);
        }
      }, 3000);

      setTimeout(() => {
        clearInterval(intervalId);
        if (this.showLoading) {
          this.showLoading = false;
          this.navigateToVendorDetailPage(vendorRequestId);
        }
      }, 30000);
      
    } catch (error) {
      console.error('Error in navigateToAccountPage:', error);
      this.showLoading = false;
      // Fallback to vendor request detail page on error
      this.navigateToVendorDetailPage(vendorRequestId);
      
      generateLogJs(
        error,
        "cust_VendorRequestForm",
        "navigateToAccountPage",
        "LWC",
        { vendorRequestId },
        null
      );
    }
  }

  async handleFileDownload(event) {
    const key = event.currentTarget.dataset.key;
    // log("key====", key);
    try {
      const result = await downloadFileFromS3({ key });
      // log("Downloaded file with key:", result);

      const presignedUrl = result.url;

      // Navigate to the pre-signed URL to download the file
      this[NavigationMixin.Navigate]({
        type: "standard__webPage",
        attributes: {
          url: presignedUrl
        }
      });
    } catch (error) {
      generateLogJs(
        error,
        "cust_VendorRequestForm",
        "handleFileDownload",
        "LWC",
        {},
        null
      );
    }
  }

  async handleDeleteDocument(event) {
    const key = event.currentTarget.dataset.key;
    const index = event.currentTarget.dataset.index;
    try {
      this.showLoading = true;
      const result = await deleteFileFromS3({
        key: key
      });
      this.showLoading = false;
      log("result", result);
      if (result) {
        fireEvent(this.pageRef, "showToastMessage", {
          message: "File deleted successfully",
          type: "success",
          timeout: 10
        });
      }
      const updatedFiles = [...this.getvendorRequestDocumentFOrQuestion1]; // Create a shallow copy of the files array
      updatedFiles.splice(index, 1); // Remove the file at the specified index
      this.getvendorRequestDocumentFOrQuestion1 = updatedFiles; // Update the state with the new array

      const AgreementFiles = [
        ...this.tempVendorRequestAgreementDocuments[0].files
      ]; // Create a shallow copy of the files array
      AgreementFiles.splice(index, 1); // Remove the file at the specified index
      this.tempVendorRequestAgreementDocuments[0].files = AgreementFiles; // Update the state with the new array

      this.getVendorRequestDocumentsTempS3();
      this.getVendorRequestAgreementDocumentsTempS3();
    } catch (error) {
      generateLogJs(
        error,
        "cust_vendorRequestForm",
        "handleDeleteDocument",
        "LWC",
        "" + this.recordId
      );
    }
  }

  /** old code */
  get isStep1False() {
    return (!this.isStep1 && !this.isStep2) && !this.isExistAccountNameStep2;
  }
  get affiliateOrRelatedEmployees() {
    return this.vendorRequest?.affiliateOrRelatedEmployees || "";
  }

  get isAnswer4Yes() {
    return this.vendorRequest?.answer4 === "Yes";
  }

  get isAnswer4No() {
    return this.vendorRequest?.answer4 === "No";
  }
  get isAnswer3Yes() {
    return this.vendorRequest?.answer3 === "Yes";
  }

  get isAnswer3No() {
    return this.vendorRequest?.answer3 === "No";
  }
  get isAnswer2Yes() {
    return this.vendorRequest?.answer2 === "Yes";
  }

  get isAnswer2No() {
    return this.vendorRequest?.answer2 === "No";
  }

  // get isAnswer1Yes() {
  //   return this.vendorRequest?.answer1 === "Yes";
  // }

  // get isAnswer1No() {
  //   return this.vendorRequest?.answer1 === "No";
  // }

  get OnboardingFileTypeToUpload() {
    return [
      {
        label: "Other",
        value: "Other"
      },
      {
        label: "Bank Information",
        value: "Bank Information"
      },
      {
        label: "Insurance",
        value: "Insurance"
      },
      {
        label: "Pricing",
        value: "Pricing"
      },
      {
        label: "Tax",
        value: "Tax"
      }
    ];
  }
  get ContractFileTypeToUpload() {
    return [
      {
        label: "Agreements",
        value: "Agreements"
      }
    ];
  }
}
