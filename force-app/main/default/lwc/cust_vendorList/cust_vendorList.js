import isFavAccountCheck from "@salesforce/apex/Cust_VendorCtrl.createOrDeleteFavouriteAccount";
import getAccounts from "@salesforce/apex/Cust_VendorCtrl.getVendors";
import BanIcon from "@salesforce/resourceUrl/BanIcon";
import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import { generateLogJs, initLogger, log } from "c/logger";
import { NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import { LightningElement, track, wire } from "lwc";
// import getVendorTypeForCustomers from "@salesforce/apex/Cust_ConfigCtrl.getVendorTypeForCustomers";
import getAccount from "@salesforce/apex/Cust_AccountProfileCtrl.getAccountProfile";
import getVendorTypeNames from "@salesforce/apex/Cust_RequestHistoryCtrl.getVendorTypeNames";
import Customer_Portal_Requester from "@salesforce/customPermission/Customer_Portal_Requester";
// import fetchVendorType from "@salesforce/apex/Cust_VendorCtrl.fetchVendorType";
import fetchAccountStatus from "@salesforce/apex/Cust_VendorCtrl.fetchAccountStatus";
import fetchRegisterStatus from "@salesforce/apex/Cust_VendorCtrl.fetchRegisterStatus";
import getIssuesByAccountId from "@salesforce/apex/Cust_VendorCtrl.getIssueByAccountId";
import getRelatedServicesLocations from "@salesforce/apex/Cust_VendorCtrl.getVenlinkProductsAndLocations";
import siteTitle from "@salesforce/label/c.Cust_Vendor_Page_Title";
import USER_ID from '@salesforce/user/Id';
import { CurrentPageReference } from "lightning/navigation";
import { exportCsv, exportData } from "./cust_vendorListExport";


export default class Cust_vendorList extends NavigationMixin(LightningElement) {
  // Apply NavigationMixin
  // Track the state of the view (grid or list)
   @track vendorTypeNames = [];
  vendorListTableView = false;
  vendorListCardView = true;
  openCloseDropDownLocation = false;
  openCloseDropDownService = false;
  openCloseDropDownVendorType = false;
  openCloseDropDownOnboardingStatus = false;
  openCloseDropDownAccountStatus = false;
  vendorTypeOptions = [];
  vendorAccountStatus = [];
  vendorRegisterStatus = [];
  newVenlinkProducts = [];
  @track value = [];
  venlinkProducts = [];
  relatedLocations = [];
  selectedValues = {};
  // Track the search term entered by the user
  @track searchTerm = "";
  @track searchService = "";
  // Track the visibility of the modal
  @track isNewVendorModalOpen = false;
  @track favoriteVendors = new Set();
  @track vendors = [];
  @track filteredVendors;
  @track venlinkProducts1;
  @track banIcon;
  @track vendorsRecords;
  @track showFilterModal = false;
  @track vendorFilter = 'All Vendors'; // Default selection
  vendorFilterOptions = [
  { label: 'All Vendors', value: 'All Vendors' },
  { label: 'My Favorite Vendors', value: 'My Favorite Vendors' },
  { label: 'A-Z', value: 'A-Z' }
];
  // Pagination properties
  @track currentPage = 1;
  @track pageSize = 60;
  @track allVendors = []; // Store all vendors data
   // Header shadow state
  @track isScrolled = false;
  @track selectedFilters = {
    onboardingStatus: [],
    vendorTypes: [],
    locations: [],
    services: [],
    accountStatus: [],
    servicesLabel: [],
    venlinkStatus: [],
    coiStatus: [],
    contractStatus: [],
    vendorRequestStatus: [],
      showOnlyFavoriteVendors: false
  };

  urlStateParameters = {};

  @track openCloseDropDownVenlinkStatus = false;
  @track vendorData = [];
  @track accountProfileData = [];
  @track conatctData = [];
  @track accountName = "";
  columnHeader = [
    "ID",
    "Name",
    "Account Status",
    "Created Date",
    "Overall Account Compliance",
    "Vendor Product",
    "Vendor Location Names"
  ];
  siteTitle = siteTitle;
  @wire(getAccount)
  wiredAccountData({ error, data }) {
    if (data) {
      this.accountProfileData = data;
      if (data[0]) {
        this.accountName = data[0].name;
      }
    } else if (error) {
      generateLogJs(error, "Cust_vendorList", "wiredAccountData", "LWC", "");
    }
  }

  @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            log('Record Id:', this.urlStateParameters);
            if (this.urlStateParameters.registrationStatus && !this.selectedFilters.onboardingStatus.includes(this.urlStateParameters.registrationStatus)) {
              this.selectedFilters.onboardingStatus.push(this.urlStateParameters.registrationStatus)
              log('Registration_Status__c:', JSON.stringify(this.selectedFilters));
            } else if (this.urlStateParameters.accountStatus && !this.selectedFilters.accountStatus.includes(this.urlStateParameters.accountStatus)) {
              if (this.urlStateParameters.accountStatus === "Submitted") {
                this.selectedFilters.vendorRequestStatus.push("Submitted")
              } else {
              log('vendorRequestStatus-----', JSON.stringify(this.selectedFilters.vendorRequestStatus));
              this.selectedFilters.accountStatus.push(this.urlStateParameters.accountStatus)
              }
              log('Account_Status__c:------', JSON.stringify(this.selectedFilters.accountStatus));
            }
        }
    }

    get selectedFiltersAccountStatus1(){
      const status = this.selectedFilters ?. accountStatus;
      if (Array.isArray(status)) {
        this.selectedFiltersAccountStatus = status
          .join(', ');
        return this.selectedFiltersAccountStatus;
      }
    }

    get selectedFiltersOnboardingStatus1() {
      const status = this.selectedFilters ?. onboardingStatus;
      if (Array.isArray(status)) {
        this.selectedFiltersOnboardingStatus = status
          .join(', ');
        return this.selectedFiltersOnboardingStatus;
      }
    }

  exportData() {
    exportData(this.vendorData, this.accountName);
  }

  exportCsv() {
    exportCsv(this.vendorData, this.accountName);
  }

  //Added Ban Icon If there is no records on the home page
  banIcon = BanIcon;

  get isAddedAccountFilters() {
    return this.selectedFilters.accountStatus.length > 0;
  }
  get isAddedOnboardingStatus() {
    return this.selectedFilters.onboardingStatus.length > 0;
  }
  get isAddedVendorTypeFilters() {
    return this.selectedFilters.vendorTypes.length > 0;
  }
  get isAddedLocationFilters() {
    return this.selectedFilters.locations.length > 0;
  }
  get isAddedServiceFilters() {
    return this.selectedFilters.services.length > 0;
  }
  get isAddedVenlinkStatusFilters() {
    return this.selectedFilters.venlinkStatus.length > 0;
  }
  get showNewVendorButton() {
    // console.log("customerPortalRequester" + Customer_Portal_Requester);
    return Customer_Portal_Requester;
  }

 handleVendorFilterChange(event) {
  this.vendorFilter = event.detail.value;
  this.selectedFilters.showOnlyFavoriteVendors = (this.vendorFilter === 'My Favourite Vendors');
  this.currentPage = 1; // Reset pagination if needed
  this.applySearchAndPagination(); // Apply filtering to existing data
}

  get noVendors() {
    return this.filteredVendors && this.filteredVendors.length === 0;
  }
  get filterCount() {
    try {
      return (Array.isArray(this.allVendors) ? this.allVendors : [])
        .length;
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "filterCount", "LWC", "");
    }
  }

  // Pagination getters
  get totalPages() {
    return Math.ceil(this.allVendors.length / this.pageSize);
  }

  get showPagination() {
    return this.allVendors.length > this.pageSize;
  }

  get hasPreviousPage() {
    return this.currentPage > 1;
  }

  get hasNextPage() {
    return this.currentPage < this.totalPages;
  }

  get startRecord() {
    return this.allVendors.length > 0 ? (this.currentPage - 1) * this.pageSize + 1 : 0;
  }

  get endRecord() {
    const end = this.currentPage * this.pageSize;
    return end > this.allVendors.length ? this.allVendors.length : end;
  }

  get pageNumbers() {
    const pages = [];
    const maxPagesToShow = 5;
    let startPage = Math.max(1, this.currentPage - Math.floor(maxPagesToShow / 2));
    let endPage = Math.min(this.totalPages, startPage + maxPagesToShow - 1);

    if (endPage - startPage + 1 < maxPagesToShow) {
      startPage = Math.max(1, endPage - maxPagesToShow + 1);
    }

    for (let i = startPage; i <= endPage; i++) {
      pages.push({
        number: i,
        isCurrentPage: i === this.currentPage,
        class: i === this.currentPage ? 
          'px-3 py-2 text-sm leading-tight text-teal-600 bg-teal-50 border border-teal-300 hover:bg-teal-100 hover:text-teal-700 focus:outline-none focus:ring-2 focus:ring-teal-500 focus:border-teal-500' :
          'px-3 py-2 text-sm leading-tight text-gray-500 bg-white border border-gray-300 hover:bg-gray-100 hover:text-gray-700 focus:outline-none focus:ring-2 focus:ring-teal-500 focus:border-teal-500'
      });
    }
    return pages;
  }

  get isAddedFilter() {
    return (
      (this.selectedFilters &&
        this.selectedFilters.onboardingStatus.length > 0) ||
      this.selectedFilters.vendorTypes.length > 0 ||
      this.selectedFilters.locations.length > 0 ||
      this.selectedFilters.services.length > 0 ||
      this.selectedFilters.accountStatus.length > 0 ||
      this.selectedFilters.venlinkStatus.length > 0 ||
      this.selectedFilters.vendorRequestStatus.length > 0
    );
  }
  get venlinkProduct() {
    return this.venlinkProducts && this.venlinkProducts.length > 0;
  }
  get relatedLocation() {
    return this.relatedLocations && this.relatedLocations.length > 0;
  }
  get vendorTypeOption() {
    return this.vendorTypeNames && this.vendorTypeNames.length > 0;
  }
  get registrationStatus() {
    return this.vendorRegisterStatus && this.vendorRegisterStatus.length > 0;
  }
  get isAccountStatus() {
    return this.vendorAccountStatus && this.vendorAccountStatus.length > 0;
  }

  venlinkStatusOptions = [
    { label: "Caution", value: "Caution" },
    { label: "Compliant", value: "Compliant" },
    { label: "High Risk", value: "High Risk" }
  ];
get headerClass() {
    if(this.isScrolled && this.showFilterModal){
      return 'sticky top-0 z-30 bg-white shadow-sm transition-shadow duration-300 ease-in-out t-10';
    } else if (this.isScrolled && !this.showFilterModal) {
      return 'sticky top-0 z-20 bg-white shadow-sm transition-shadow duration-300 ease-in-out t-10';
    } else if (!this.isScrolled && this.showFilterModal) {
      return 'sticky top-0 z-30 bg-white transition-shadow duration-300 ease-in-out';
    } else {
      return 'sticky top-0 z-20 bg-white transition-shadow duration-300 ease-in-out';
    }
  }
  hoverBoxTimeouts = {};

  async connectedCallback() {
    try {
      loadStyle(this, THIRD_PARTY_CSS).catch((error) => {
        generateLogJs(error, "Cust_vendorList", "loadStyles", "LWC", "");
      });
       const savedFilters = sessionStorage.getItem('vendorFilters');

    if (savedFilters) {
        this.selectedFilters = JSON.parse(savedFilters);
    }
      await initLogger();
      document.title = siteTitle;
      this.getVendorTypeNamesData();
      this.fetchVenlinkProductsLocations();
      await this.getVendors(this.selectedFilters);
      await this.checkFavVendors();
       // Add scroll event listener for header shadow
      this.handleScroll = this.handleScroll.bind(this);
      window.addEventListener('scroll', this.handleScroll);
    } catch (error) {
      // Log any errors that occur during the fetch
      generateLogJs(error, "Cust_vendorList", "connectedCallback", "LWC", "");
    }
  }
 disconnectedCallback() {
    // Clean up scroll event listener
    if (this.handleScroll) {
      window.removeEventListener('scroll', this.handleScroll);
    }
  }

  handleScroll() {
    try {
      const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
      this.isScrolled = scrollTop > 0;
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleScroll", "LWC", "");
    }
  }
  async getVendorTypeNamesData() {
  try {
    let data = await getVendorTypeNames();
    this.vendorTypeNames = data
      .filter(item => item.isActive)
      .sort((a, b) => a.name.localeCompare(b.name))
      .map(item => ({
        label: item.name,
        value: item.vendorTypeId
      }));
  } catch (error) {
    generateLogJs(error, "Cust_vendorList", "getVendorTypeNamesData", "LWC", "");
  }
}


  // Toggle the modal visibility
  handleNewVendorModalToggle() {
    try {
      this.isNewVendorModalOpen = !this.isNewVendorModalOpen;
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleNewVendorModalToggle",
        "LWC",
        ""
      );
    }
  }

  // Switch to grid view
  handleGridViewClick() {
    try {
      this.vendorListCardView = true;
      this.vendorListTableView = false;
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleGridViewClick", "LWC", "");
    }
  }

  // Switch to list view
  handleListViewClick() {
    try {
      this.vendorListTableView = true;
      this.vendorListCardView = false;
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleListViewClick", "LWC", "");
    }
  }

  // Close the modal
  handleVendorModalClose() {
    try {
      this.isNewVendorModalOpen = false;
      this.isModalOpen = false;
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleVendorModalClose",
        "LWC",
        ""
      );
    }
  }

  // Apply current search term to vendorData and update pagination
  applySearchAndPagination() {
    try {
      let filteredData = [...this.vendorData];
      // Apply favorite vendor filter first
      if (this.vendorFilter === 'My Favorite Vendors') {
        filteredData = filteredData.filter(vendor => vendor.isFavorite === true);
        
        // Update displayIndex for favorite vendors to start from 1 sequentially
        filteredData = filteredData.map((vendor, index) => ({
          ...vendor,
          displayIndex: index + 1
        }));
      }
        // Apply alphabetical sorting
      if (this.vendorFilter === 'A-Z') {
        filteredData = filteredData.sort((a, b) => {
          // Active first
         
            // If same status, sort by Name (case-insensitive)
            const nameA = (a.name || '').toLowerCase();
            const nameB = (b.name || '').toLowerCase();
            if (nameA < nameB) return -1;
            if (nameA > nameB) return 1;
            return 0;
          
         
        });
        
        // Update displayIndex for alphabetically sorted vendors
        filteredData = filteredData.map((vendor, index) => ({
          ...vendor,
          displayIndex: index + 1
        }));
      }
            if (this.searchTerm && this.searchTerm !== "") {
        filteredData = filteredData
          .filter((vendor) => vendor.name && vendor.name.toLowerCase().includes(this.searchTerm));
        
        // If we're showing favorites and have a search term, reindex again
        if (this.vendorFilter === 'My Favorite Vendors') {
          filteredData = filteredData.map((vendor, index) => ({
            ...vendor,
            displayIndex: index + 1
          }));
        }
      }
      
      this.allVendors = filteredData;
      
      // Apply pagination to the filtered results
      this.paginateVendors();
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "applySearchAndPagination", "LWC", "");
    }
  }

  // Handle search input change
  handleSearchInput(event) {
    try {
      this.searchTerm = event.target.value.toLowerCase();
      this.currentPage = 1; // Reset to first page when searching
      
      // Apply search and pagination
      this.applySearchAndPagination();
      log("filtered and paginated vendors", JSON.stringify(this.filteredVendors));
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleSearchInput", "LWC", "");
    }
  }

  handleSearchServiceInput(event) {
    try {
      this.searchService = event.target.value.toLowerCase();
      if (!this.searchService) {
        this.venlinkProducts = [...this.originalVenlinkProducts];
        return;
      }
      const filteredProducts = this.originalVenlinkProducts.filter((vendor) =>
        vendor.label.toLowerCase().includes(this.searchService)
      );
      const selectedServices = this.selectedFilters.services.map((serviceId) =>
        this.originalVenlinkProducts.find(
          (product) => product.value === serviceId
        )
      );
      this.venlinkProducts = [
        ...new Set([...filteredProducts, ...selectedServices])
      ];
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleSearchServiceInput",
        "LWC",
        ""
      );
    }
  }

  // Handle search button click
  handleSearchClick() {
    try {
      const childComponent = this.template.querySelector(
        "c-vendor-list-card-view"
      );
      if (childComponent) {
        childComponent.updateMessage(this.searchTerm);
      }
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleSearchClick", "LWC", "");
    }
  }

  // Method to fetch records from the server
  async getVendors() {
    try {
      console.log('Fetching vendors with filters:', JSON.stringify(this.selectedFilters));
      const result = await getAccounts({
        requestStr: JSON.stringify(this.selectedFilters)
      });
      console.log('Fetched Vendors:', JSON.stringify(result));
      // Sort the vendors first
      const sortedVendors = result
        .sort((a, b) => new Date(b.createdDate) - new Date(a.createdDate));
      
      // Process each vendor without async operations first (for immediate UI rendering)
      const processedVendors = sortedVendors.map((account, index) => {
        const updatedAccountCompliance =
          account.accountStatus === "Submitted"
            ? ""
            : account.overallAccountCompliance;
// High Risk
        // Derive onboarding stage from any available source on the account
        const OnboardingStage =
          account.onboardingStage ||
          account.Registration_Status__c ||
          account.registrationStatus;

        return {
          ...account,
          displayIndex: index + 1,
          accountStatus:
            account.accountStatus === "Submitted"
              ? "Requested"
              : account.accountStatus, // Map Submitted to Requested
          dynamicClassStatus: this.getDynamicClassStatus(
            account.accountStatus
          ), // Add dynamic CSS class based on account status
          initials: this.getInitials(account.name), // Add initials based on account name
          updatedAccountCompliance,
          dynamicClassCompliance: this.getDynamicClassCompliance(
            updatedAccountCompliance
          ),
          showOnboardingStage: account.accountStatus === "Onboarding In Process", // Show onboarding stage if status is "Onboarding In Process"
          onboardingStage: OnboardingStage ? this.getDisplayAccountRegistrationStatus(OnboardingStage) : "Not Specified", // Transform onboarding stage with fallback
          displayAccountRegistrationStatus: OnboardingStage ? this.getDisplayAccountRegistrationStatus(OnboardingStage) : "Not Specified", // Same as action items component
          isIssuePresent: 0, // Initialize with 0, will be loaded async
          hasOverriddenIssue: false, // Initialize overridden status
          hasAnyIssue: false, // Initialize combined issue status
          hasAnyVisibleIssues: false, // Initialize visible issue status
          isHoverVisible: false, // Initialize hover visibility
          hoverBoxStyle: "", // Initialize hover box style
          issueList: null, // Initialize issue list
          vendorProduct: Array.isArray(account.vendorProduct)
            ? account.vendorProduct.join(", ") // Join array elements with a comma and a space
            : "",
          vendorLocationNames: Array.isArray(account.vendorLocationNames)
            ? account.vendorLocationNames.join(", ") // Join array elements with a comma and a space
            : "",
          linearGradient: this.dynamicLinearGradient(
            account.overallAccountCompliance
          ),
          dynamicBorderColor: this.getDynamicBorder(
            account.overallAccountCompliance
          ),
          isFavorite: account.isFavAccount // Add favorite status
        };
      });
      
      // Store all vendors and apply search if needed
      this.vendorData = processedVendors;
      this.applySearchAndPagination();
      log("Fetched Accounts-----------------------------", JSON.stringify(this.allVendors));
      
      // Load issue counts for each vendor
      processedVendors.forEach(vendor => {
        this.isIssuePresent(vendor)
          .then(issueData => {
            this.updateVendorIssueCount(vendor.accountId, issueData.issueCount, issueData.hasOverridden, issueData.hasAnyVisibleIssues);
          })
          .catch(error => {
            generateLogJs(
              error,
              "Cust_vendorList",
              "getVendorIssues",
              "LWC",
              { accountId: vendor.accountId }
            );
            // Keep the default value of 0 if there's an error
          });
      });
      
      this.newAccounts = this.vendorData; // Initialize newAccounts with the fetched accounts
    } catch (error) {
      // Log any errors that occur during the fetch
      generateLogJs(
        error,
        "VlVendorListCardView",
        "getRecord",
        "LWC",
        {},
        null
      );
    }
  }

  // Helper method to update issue count for a specific vendor
  updateVendorIssueCount(accountId, issueCount) {
    // Update allVendors
    const allVendorIndex = this.allVendors.findIndex(v => v.accountId === accountId);
    if (allVendorIndex !== -1) {
      this.allVendors[allVendorIndex].isIssuePresent = issueCount;
    }
    
    // Update vendorData
    const vendorDataIndex = this.vendorData.findIndex(v => v.accountId === accountId);
    if (vendorDataIndex !== -1) {
      this.vendorData[vendorDataIndex].isIssuePresent = issueCount;
    }
    
    // Update filteredVendors
    const filteredVendorIndex = this.filteredVendors.findIndex(v => v.accountId === accountId);
    if (filteredVendorIndex !== -1) {
      this.filteredVendors[filteredVendorIndex].isIssuePresent = issueCount;
    }
  }

  // Pagination method to slice data for current page
  paginateVendors() {
    const startIndex = (this.currentPage - 1) * this.pageSize;
    const endIndex = startIndex + this.pageSize;
    this.filteredVendors = this.allVendors.slice(startIndex, endIndex);
  }

  async isIssuePresent(account) {
    const accountId = account.accountId;
    try {
      const issues = await getIssuesByAccountId({ accountId: accountId });
      // Filter for only open issues
      const openIssues = issues.filter(issue => issue.issueStatus === 'Open');
      // Check for overridden issues
      const overriddenIssues = issues.filter(issue => issue.issueStatus === 'Overridden');
      log("Open Issues for accountId-----------------------------", accountId, openIssues);
      log("Open Issues Length for accountId-----------------------------", accountId, openIssues.length);
      log("Overridden Issues for accountId-----------------------------", accountId, overriddenIssues);
      return {
        issueCount: openIssues.length,
        hasOverridden: overriddenIssues.length > 0 && openIssues.length === 0,
        hasAnyVisibleIssues: openIssues.length > 0 // Only show icon if there are open issues
      };
      
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "isIssuePresent",
        "LWC",
        { accountId }
      );
      return {
        issueCount: 0,
        hasOverridden: false,
        hasAnyVisibleIssues: false
      };
    }
  }

  getDynamicBorder(overallAccountCompliance) {
    if (overallAccountCompliance === "High Risk") {
      return "border border-red-200 rounded-lg px-6 py-4 grid gap-2 cursor-pointer";
    } else if (overallAccountCompliance === "Compliant") {
      return "border border-green-200 rounded-lg px-6 py-4 grid gap-2 cursor-pointer";
    } else if (overallAccountCompliance === "Caution") {
      return "border border-yellow-400 rounded-lg px-6 py-4 grid gap-2 cursor-pointer";
    } else if (overallAccountCompliance === "Canceled") {
      return "border border-gray-400 rounded-lg px-6 py-4 grid gap-2 cursor-pointer";
    }else {
      return "border border-gray-400 rounded-lg px-6 py-4 grid gap-2 cursor-pointer";
    }
  }

  getDisplayAccountRegistrationStatus(status) {
    if (!status) return 'Not Specified';
    return status === "Submitted" ? "New Vendor Request" : status;
  }

  dynamicLinearGradient(overallAccountCompliance) {
    if (overallAccountCompliance === "High Risk") {
      return "background: linear-gradient(90deg, rgba(252,242,242,1) 0%, rgba(254,254,254,1) 35%)";
    } else if (overallAccountCompliance === "Compliant") {
      return "background: linear-gradient(90deg, #f3faf7 0%, #ffffff 99.91%)";
    } else if (overallAccountCompliance === "Caution") {
      return "background: linear-gradient(90deg,rgb(250, 250, 243) 0%, #ffffff 99.91%);";
    } else if (overallAccountCompliance === "Canceled") {
      return "background: linear-gradient(90deg, #f0f0f0 0%, #ffffff 99.91%);";
    } else {
      return "background: linear-gradient(90deg, #f9f9f9 0%, #ffffff 99.91%);";
    }
  }

  // Method to determine CSS class based on status
  getDynamicClassStatus(status) {
    if (status === "Created" || status === "Submitted") {
      return "bg-gray-200 text-gray-900 rounded text-xs font-medium text-sm px-2";
    } else if (status === "Onboarding In Process") {
      return "bg-yellow-200 text-yellow-900 rounded text-xs font-medium text-sm px-2";
    } else if (status === "Active") {
      return "bg-green-200 text-green-900 rounded text-xs font-medium text-sm px-2";
    } else if (status === "Canceled") {
      return "bg-gray-300 text-gray-900 rounded text-xs font-medium text-sm px-2";
    } else if (
      status === "No Vendor Response" ||
      status === "On Hold" ||
      status === "Do Not Use" ||
      status === "Inactivated" ||
      status === "Unapproved" 
      // status === "Canceled"
    ) {
      return "bg-red-200 text-red-900 rounded text-xs font-medium text-sm px-2";
    }
    return "";
  }

  // Method to determine CSS class based on status
  getDynamicClassCompliance(status) {
    if (status === "Caution") {
      return "w-3 h-3 inline-flex items-center justify-center rounded-full dark:bg-yellow-600 bg-yellow-600 text-white flex-shrink-0";
    } else if (status === "Compliant") {
      return "w-3 h-3 inline-flex items-center justify-center rounded-full dark:bg-green-600 bg-green-600 text-white flex-shrink-0";
    } else if (status === "High Risk") {
      return "w-3 h-3 inline-flex items-center justify-center rounded-full dark:bg-red-600 bg-red-600 text-white flex-shrink-0";
    }
    else if (status === "Canceled") {
      return "w-3 h-3 inline-flex items-center justify-center rounded-full dark:bg-gray-600 bg-gray-600 text-white flex-shrink-0";
    }
    return "";
  }

  handleVenlinkStatus(event) {
  try {
    // ✅ 1. Update filter state FIRST
    this.selectedFilters.venlinkStatus = event.target.value;

    this.selectedFilters.venlinkStatusLabel = this.venlinkStatusOptions
      .filter(status =>
        this.selectedFilters.venlinkStatus.includes(status.value)
      )
      .map(status => status.label)
      .join(", ");

    log(
      'Venlink Status Labels:',
      this.selectedFilters.venlinkStatusLabel
    );

    // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();

  } catch (error) {
    generateLogJs(error, "Cust_vendorList", "handleVenlinkStatus", "LWC", {});
  }
}


  // Method to get initials of the first two words of the account name
  getInitials(name) {
    // Split the name into words
    const words = name.split(" ");

    // Take the first two words and map them to their initials
    const initials = words
      .slice(0, 2)
      .map((word) => word[0])
      .join("")
      .toUpperCase();

    return initials;
  }

  // Method to navigate to a record detail page
  navigateToVendorDetailPage(event) {
    try {
      const recordId = event.currentTarget.dataset.id;
      let objectName = "Vendor_Request__c";
      if (recordId.startsWith("001")) {
        objectName = "Account";
      }
      this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
          recordId: recordId,
          objectApiName: objectName,
          actionName: "view"
        }
      });
    } catch (error) {
      // Log any errors that occur during navigation
      generateLogJs(
        error,
        "VlVendorListCardView1",
        "navigateToRecord",
        "LWC",
        {},
        null
      );
    }
  }



  handleCancel() {
    this.isNewVendorModalOpen = false;
  }

  // Handle successful vendor creation
  async handleVendorSuccess(event) {
    try {
      this.isNewVendorModalOpen = false;
      const { vendorRequestId, accountName } = event.detail;
      // Refresh the vendor list to include the new vendor
      await this.getVendors();
      
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleVendorSuccess",
        "LWC",
        ""
      );
    }
  }

  async checkFavVendors() {
    try {
      const favVendors = this.vendorData.filter(vendor => vendor.isFavAccount === true);
      return favVendors;
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "checkFavVendors", "LWC", "");
      return [];
    }
  }

  // Handle favorite toggle
  async handleFavoriteToggle(event) {
    try {
      event.stopPropagation(); // Prevent navigation when clicking favorite
      const accountId = event.currentTarget.dataset.id;
      const isFavAccount = event.currentTarget.dataset.val;
      const bool1 = (isFavAccount === "true");
       const result = await isFavAccountCheck({
        isFavAccount: bool1,      // Current favorite state
        accountId: accountId,     // Use lowercase 'a'
        userId: USER_ID   
      });
      
      // Update the favorite status locally without refreshing all data
      this.updateLocalFavoriteStatus(accountId, !bool1);
      
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleFavoriteToggle",
        "LWC",
        ""
      );
    }
  }

  // Update favorite status locally without server call
  updateLocalFavoriteStatus(accountId, isFavorite) {
    try {
      // Update in vendorData (main data array)
      if (this.vendorData) {
        const vendorIndex = this.vendorData.findIndex(vendor => vendor.accountId === accountId);
        if (vendorIndex !== -1) {
          this.vendorData[vendorIndex].isFavorite = isFavorite;
        }
      }

      // Update in newAccounts if it exists
      if (this.newAccounts) {
        const newAccountIndex = this.newAccounts.findIndex(vendor => vendor.accountId === accountId);
        if (newAccountIndex !== -1) {
          this.newAccounts[newAccountIndex].isFavorite = isFavorite;
        }
      }

      // Reapply search and pagination to reflect the change in case user is filtering by favorites
      this.applySearchAndPagination();
      
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "updateLocalFavoriteStatus",
        "LWC",
        ""
      );
    }
  }

  handleOpenFilter() {
    this.showFilterModal = !this.showFilterModal;
  }

  closeFilterModal() {
    this.showFilterModal = false;
    this.closeAllFilterSections();
    this.searchService = "";
    this.fetchVenlinkProductsLocations();
  }

  closeAllFilterSections() {
    this.openCloseDropDownService = false;
    this.openCloseDropDownLocation = false;
    this.openCloseDropDownVendorType = false;
    this.openCloseDropDownOnboardingStatus = false;
    this.openCloseDropDownAccountStatus = false;
    this.openCloseDropDownVenlinkStatus = false;
  }
  handleServiceCategory() {
    const wasOpen = this.openCloseDropDownService;
    this.closeAllFilterSections();
    this.openCloseDropDownService = !wasOpen;
  }
  handleOpenLocations() {
    const wasOpen = this.openCloseDropDownLocation;
    this.closeAllFilterSections();
    this.openCloseDropDownLocation = !wasOpen;
  }
  handleOpenVendorType() {
    const wasOpen = this.openCloseDropDownVendorType;
    this.closeAllFilterSections();
    this.openCloseDropDownVendorType = !wasOpen;
  }
  handleOpenOnboardingStatus() {
    const wasOpen = this.openCloseDropDownOnboardingStatus;
    this.closeAllFilterSections();
    this.openCloseDropDownOnboardingStatus = !wasOpen;
  }
  handleOpenAccountOpen() {
    const wasOpen = this.openCloseDropDownAccountStatus;
    this.closeAllFilterSections();
    this.openCloseDropDownAccountStatus = !wasOpen;
  }
  // filter styles- border box
  getFilterStyle(isOpen, hasData) {
    if (isOpen && hasData) {
      return "flex items-center justify-between p-2 cursor-pointer border-b border-gray-300 rounded-t-lg";
    } else {
      return "flex items-center justify-between p-2 cursor-pointer rounded-lg";
    }
  }

  // Location
  get customStyleLocation() {
    return this.getFilterStyle(
      this.openCloseDropDownLocation,
      this.relatedLocations?.length > 0
    );
  }

  // Service
  get customStyleService() {
    return this.getFilterStyle(
      this.openCloseDropDownService,
      this.venlinkProduct?.length > 0
    );
  }

  // Vendor Type
  get customStyleVendorType() {
    return this.getFilterStyle(
      this.openCloseDropDownVendorType,
      this.vendorTypeNames?.length > 0
    );
  }

  // Onboarding Status
  get customStyleOnboardingStatus() {
    return this.getFilterStyle(
      this.openCloseDropDownOnboardingStatus,
      this.registrationStatus
    );
  }

  // vendor Account Status
  get customStyleVendorAccountStatus() {
    return this.getFilterStyle(
      this.openCloseDropDownAccountStatus,
      this.isAccountStatus
    );
  }


  // Venlink Status
  get customStyleVenlinkStatus() {
    return this.getFilterStyle(
      this.openCloseDropDownVenlinkStatus,
      true // Always true to ensure the style applies when the dropdown is expanded
    );
  }

  // // get vendor type picklist
  // @wire(fetchVendorType)
  // wiredVendorTypes({ error, data }) {
  //   if (data) {
  //     try {
  //       this.vendorTypeOptions = Object.entries(data)
  //         .map(([value, label]) => ({
  //           value,
  //           label
  //         }))
  //         .sort((a, b) => a.label.localeCompare(b.label));
  //     } catch (error) {
  //       generateLogJs(error, "Cust_vendorList", "wiredVendorTypes", "LWC", {});
  //       this.error = error;
  //     }
  //   }
  // }

  // get account status picklist
  @wire(fetchAccountStatus)
  wiredAccountStatus({ error, data }) {
    if (data) {
      try {
        this.vendorAccountStatus = Object.entries(data)
          .map(([value, label]) => ({
            value,
            label
          }))
          .sort((a, b) => a.label.localeCompare(b.label));
      } catch (error) {
        generateLogJs(
          error,
          "Cust_vendorList",
          "wiredAccountStatus",
          "LWC",
          {}
        );
        this.error = error;
      }
    }
  }

  // get register status picklist
  @wire(fetchRegisterStatus)
  wiredRegisterStatus({ error, data }) {
    if (data) {
      try {
        this.vendorRegisterStatus = Object.entries(data).map(
          ([value, label]) => ({
            value,
            label
          })
        );
      } catch (error) {
        generateLogJs(
          error,
          "Cust_vendorList",
          "wiredRegisterStatus",
          "LWC",
          {}
        );
        this.error = error;
      }
    }
  }

  handleOpenVenlinkStatus() {
    const wasOpen = this.openCloseDropDownVenlinkStatus;
    this.closeAllFilterSections();
    this.openCloseDropDownVenlinkStatus = !wasOpen;
  }

  handleAccountStatus(event) {
    try {
      this.selectedFilters.accountStatus = event.target.value;
      this.selectedFiltersAccountStatus = Array.isArray(
        this.selectedFilters.accountStatus
      )
        ? this.selectedFilters.accountStatus.join(", ")
        : this.selectedFilters.accountStatus;
      // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleChange", "LWC", {});
    }
  }

   updateVendorIssueCount(accountId, issueCount, hasOverridden, hasAnyVisibleIssues) {
    // Update vendorData
    const vendorDataIndex = this.vendorData.findIndex(v => v.accountId === accountId);
    if (vendorDataIndex !== -1) {
      this.vendorData[vendorDataIndex].isIssuePresent = issueCount;
      this.vendorData[vendorDataIndex].hasOverriddenIssue = hasOverridden;
      this.vendorData[vendorDataIndex].hasAnyIssue = hasAnyVisibleIssues; // Use hasAnyVisibleIssues instead
      this.vendorData[vendorDataIndex].hasAnyVisibleIssues = hasAnyVisibleIssues;
    }
    
    // Update filteredVendors
    const filteredVendorIndex = this.filteredVendors.findIndex(v => v.accountId === accountId);
    if (filteredVendorIndex !== -1) {
      this.filteredVendors[filteredVendorIndex].isIssuePresent = issueCount;
      this.filteredVendors[filteredVendorIndex].hasOverriddenIssue = hasOverridden;
      this.filteredVendors[filteredVendorIndex].hasAnyIssue = hasAnyVisibleIssues; // Use hasAnyVisibleIssues instead
      this.filteredVendors[filteredVendorIndex].hasAnyVisibleIssues = hasAnyVisibleIssues;
    }
  }

  handleOnboardingStatus(event) {
    try {
      this.selectedFilters.onboardingStatus = event.target.value;
      this.selectedFiltersOnboardingStatus = Array.isArray(
        this.selectedFilters.onboardingStatus
      )
        ? this.selectedFilters.onboardingStatus.join(", ")
        : this.selectedFilters.onboardingStatus;
      // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "handleOnboardingStatus",
        "LWC",
        {}
      );
    }
  }

  handleVendorType(event) {
  try {
    this.selectedFilters.vendorTypes = event.detail.value;
    const selectedLabels = this.vendorTypeNames
      .filter(opt => this.selectedFilters.vendorTypes.includes(opt.value))
      .map(opt => opt.label);
    this.selectedFiltersVendorTypes = selectedLabels.join(", ");
     // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();
  } catch (error) {
    generateLogJs(error, "Cust_vendorList", "handleVendorType", "LWC", {});
  }
}


  handleLocations(event) {
    try {
      this.selectedFilters.locations = event.target.value;
      this.selectedFilters.locationsLabel = this.relatedLocations
        .filter((location) =>
          this.selectedFilters.locations.includes(location.value)
        )
        .map((location) => location.label)
        .join(", "); // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleLocations", "LWC", {});
    }
  }

  handleServices(event) {
    try {
      const selectedValues = event.target.value;
      this.selectedFilters.services = selectedValues;
      this.selectedFilters.servicesLabel = this.originalVenlinkProducts
        .filter((product) =>
          this.selectedFilters.services.includes(product.value)
        )
        .map((product) => product.label)
        .join(", ");
      // console.log("selectedFilters", JSON.stringify(this.selectedFilters));
      // ✅ 2. Persist updated filters
    this.saveFilters();

    // ✅ 3. Reset pagination and refresh list
    this.currentPage = 1;
    this.getVendors();
    } catch (error) {
      generateLogJs(error, "Cust_vendorList", "handleServices", "LWC", {});
    }
  }
 saveFilters() {
    sessionStorage.setItem(
        'vendorFilters',
        JSON.stringify(this.selectedFilters)
    );
}

  handleClearFilters() {
     sessionStorage.removeItem('vendorFilters');
    this.selectedFilters = {
      onboardingStatus: [],
      vendorTypes: [],
      locations: [],
      services: [],
      accountStatus: [],
      servicesLabel: [],
      venlinkStatus: [],
      vendorRequestStatus: [],
      coiStatus: [],
      contractStatus: [],
          showOnlyFavoriteVendors: (this.vendorFilter === 'My Favourite Vendor') // <-- keep the flag!

    };
    this.searchService = "";
    this.searchTerm = "";
    this.currentPage = 1; // Reset to first page
    this.closeAllFilterSections();
    this.fetchVenlinkProductsLocations();
    this.getVendors();
    this.showFilterModal = true;
  }

  handleClearAccountFilter() {
    this.selectedFilters.accountStatus = [];
    this.currentPage = 1; // Reset to first page
    this.getVendors();
  }
  handleClearOnboardingFilter() {
    this.selectedFilters.onboardingStatus = [];
    this.currentPage = 1; // Reset to first page
    this.getVendors();
  }
  handleClearVendorTypeFilter() {
    this.selectedFilters.vendorTypes = [];
    this.getVendors();
  }
  handleClearLocationFilter() {
    this.selectedFilters.locations = [];
    this.getVendors();
  }
  handleClearServiceFilter() {
    this.selectedFilters.services = [];
    this.getVendors();
  }

  handleClearVenlinkStatusFilter() {
    this.selectedFilters.venlinkStatus = [];
    this.selectedFilters.venlinkStatusLabel = "";
    this.getVendors();
  }

  async fetchVenlinkProductsLocations() {
    try {
      const result = await getRelatedServicesLocations();
      this.relatedLocations = result.Location.map((location) => ({
        label: location.Name,
        value: location.Id
      }));
      this.venlinkProducts = result.Venlink_Product__c.map((product) => ({
        label: product.Name,
        value: product.Id
      })).sort((a, b) => a.label.localeCompare(b.label));
      this.originalVenlinkProducts = this.venlinkProducts;
    } catch (error) {
      generateLogJs(
        error,
        "Cust_vendorList",
        "fetchVenlinkProducts",
        "LWC",
        {}
      );
    }
  }

  get joinedVenlinkStatus() {
    return this.selectedFilters.venlinkStatus.length > 0
      ? this.selectedFilters.venlinkStatus.join(", ")
      : "";
  }

  showHoverBox(event) {
    const accountId = event.currentTarget.dataset.id;
    const recordIndex = this.filteredVendors.findIndex(r => r.accountId === accountId);
    if (recordIndex === -1) return;

    
    if (this.hoverBoxTimeouts[accountId]) {
      clearTimeout(this.hoverBoxTimeouts[accountId]);
      delete this.hoverBoxTimeouts[accountId];
    }

    
    if (!this.filteredVendors[recordIndex].isHoverVisible) {
      const mouseEvent = event;
      let top = 0, left = 0;
      if (mouseEvent && mouseEvent.clientX && mouseEvent.clientY) {
        const tooltipWidth = 400; // Approximate or actual tooltip width in px
        const screenWidth = window.innerWidth;
        top = mouseEvent.clientY + 16;
        left = mouseEvent.clientX + 16;
        if (left + tooltipWidth > screenWidth) {
          left = mouseEvent.clientX - tooltipWidth - 18;
          if (left < 8) left = 8;
        }
      }
      this.filteredVendors[recordIndex].hoverBoxStyle = `top:${top}px;left:${left}px`;
    }

    // Fetch issues if not already loaded
    if (!this.filteredVendors[recordIndex].issueList) {
      getIssuesByAccountId({ accountId })
        .then(result => {
          // Show both Overridden and Open issues
          const issuesToShow = result.filter(item => item.issueStatus === 'Open');
          this.filteredVendors[recordIndex].issueList = issuesToShow.map((item, idx) => ({
            ...item,
            index: idx + 1,
            rowClass: idx % 2 !== 0
              ? "bg-gray-100 cursor-pointer border-b hover:bg-gray-300"
              : "bg-white cursor-pointer border-b hover:bg-gray-300",
            statusClass: this.getIssueStatusClass(item.issueStatus)
          }));
          this.filteredVendors[recordIndex].isHoverVisible = true;
          this.filteredVendors = [...this.filteredVendors];
        })
        .catch((error) => {
          generateLogJs(error, "Cust_vendorList", "showHoverBox", "LWC", { accountId });
        });
    } else {
      // Only show Open issues on hover
      const issuesToShow = this.filteredVendors[recordIndex].issueList.filter(item => item.issueStatus === 'Open');
      this.filteredVendors[recordIndex].issueList = issuesToShow.map((item, idx) => ({
        ...item,
        rowClass: idx % 2 !== 0
          ? "bg-gray-100 cursor-pointer border-b hover:bg-gray-300"
          : "bg-white cursor-pointer border-b hover:bg-gray-300",
        statusClass: this.getIssueStatusClass(item.issueStatus)
      }));
      this.filteredVendors[recordIndex].isHoverVisible = true;
      this.filteredVendors = [...this.filteredVendors];
    }
  }

  hideHoverBox(event) {
    const accountId = event.currentTarget.dataset.id;
    const recordIndex = this.filteredVendors.findIndex(r => r.accountId === accountId);
    if (recordIndex === -1) return;

    // Set a timeout to hide the hover box after 500ms
    this.hoverBoxTimeouts[accountId] = setTimeout(() => {
      this.filteredVendors[recordIndex].isHoverVisible = false;
      this.filteredVendors = [...this.filteredVendors];
      delete this.hoverBoxTimeouts[accountId];
    }, 500);
  }

  getIssueStatusClass(status) {
    if (status === "Open") {
      return "text-xs font-medium text-center truncate text-green-800 px-2 rounded-lg bg-green-200";
    } else if (status === "Close") {
      return "text-xs font-medium text-center truncate text-red-800 px-2 rounded-lg bg-red-200";
    } else if (status === "On Hold") {
      return "text-xs font-medium text-center truncate text-yellow-800 px-2 rounded-lg bg-yellow-200";
    } else if (status === "Overridden") {
      return "text-xs font-medium text-center truncate text-gray-900 px-2 rounded-lg bg-gray-200";
    }
    return "bg-gray-300 text-gray-900 px-2 py-1 rounded";
  }

  // Dynamic status styling for hover box
  dynamicStatus(issueStatus) {
    if (issueStatus === "Open") {
      return "text-xs font-medium text-center truncate text-green-800 px-4 rounded-lg bg-green-200";
    } else if (issueStatus === "On Hold") {
      return "text-xs font-medium text-center truncate text-yellow-800 px-4 rounded-lg bg-yellow-200";
    } else if (issueStatus === "Close") {
      return "text-xs font-medium text-center truncate text-red-800 px-4 rounded-lg bg-red-200";
    } else if (issueStatus === "Overridden") {
      return "text-xs font-medium text-center truncate text-gray-900 px-4 rounded-lg bg-gray-200";
    }
    return "bg-gray-300 text-gray-900 px-4 py-1 rounded";
  }

  // Pagination navigation methods
  handleFirstPage() {
    if (this.currentPage !== 1) {
      this.currentPage = 1;
      this.paginateVendors();
    }
  }

  handlePreviousPage() {
    if (this.hasPreviousPage) {
      this.currentPage--;
      this.paginateVendors();
    }
  }

  handleNextPage() {
    if (this.hasNextPage) {
      this.currentPage++;
      this.paginateVendors();
    }
  }

  handleLastPage() {
    if (this.currentPage !== this.totalPages) {
      this.currentPage = this.totalPages;
      this.paginateVendors();
    }
  }

  handlePageClick(event) {
    const pageNumber = parseInt(event.target.dataset.page, 10);
    if (pageNumber !== this.currentPage && pageNumber >= 1 && pageNumber <= this.totalPages) {
      this.currentPage = pageNumber;
      this.paginateVendors();
    }
  }
}