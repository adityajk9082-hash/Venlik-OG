import CustomerPortalAdmin from "@salesforce/customPermission/Customer_Portal_Admin";
import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import img from "@salesforce/resourceUrl/venlinkLogo";
import { CurrentPageReference, NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import { api, LightningElement, track, wire } from "lwc";
// import communityBasePath from "@salesforce/community/basePath";
import Customer_Portal_Show_Action_Items from "@salesforce/customPermission/Customer_Portal_Show_Action_Items";

export default class Cust_sideBar extends NavigationMixin(LightningElement) {
  @track image = img;
  @track selectedTabName = "ActionItems";
  @api showSideBar = false;

  handleClickProducts(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToProducts();
  }

  navigateToProducts() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/product"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  handleClickLocations(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToLocations();
  }

  navigateToLocations() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/location-page"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  @wire(CurrentPageReference)
  pageRef;

  get showActionItems() {
    return Customer_Portal_Show_Action_Items;
  }

  get showUserTab() {
    return CustomerPortalAdmin;
  }

  connectedCallback() {
    loadStyle(this, THIRD_PARTY_CSS).catch((error) => {
      console.error("Unable to load component styles", error);
    });
    this.getCurrentPageReferance();
    console.log("Current Page Reference------------------++++++++++++++++++++++++", this.pageRef);
  }

  renderedCallback() {
    if (this.pageRef && this.pageRef.state.tabName === "action-items") {
      console.log("action-items tab--------------------");
      this.setFocusOnVendorTab();
    }
    this.getCurrentPageReferance();
  }

  getCurrentPageReferance() {
    const currentPage = this.pageRef;
    console.log("Current Page Reference------------------++++++++++++++++++++++++", currentPage);
    if (
      (currentPage && currentPage.attributes.objectApiName === "Account") ||
      currentPage.attributes.name === "Home"
    ) {
      this.setFocusOnVendorTab();
    } else if (
      currentPage &&
      currentPage.attributes.objectApiName === "Contract"
    ) {
      this.setFocusOnAgreementTab();
    } else if (
      currentPage &&
      currentPage.attributes.objectApiName === "Insurance__c"
    ) {
      this.setFocusOnInsuranceTab();
    } else if (currentPage && currentPage.attributes.objectApiName === "Task") {
      this.setFocusOnActionItemsTab();
    } else if (
      currentPage &&
      currentPage.attributes.objectApiName === "Vendor_Request__c"
    ) {
      // console.log("Vendor_Request__c");
      this.setFocusOnVendorRequestTab();
    } else if (currentPage && currentPage.attributes.name === "Dashboard__c") {
      this.setFocusOnDashboard();
    } else if (
      currentPage &&
      currentPage.attributes.name === "Dashboard-1"
    ) {
      this.setFocusOnDashboard();
    } else if (
      currentPage &&
      (currentPage.attributes.objectApiName === "Issue__c" ||
        (currentPage.attributes.name && currentPage.attributes.name.toLowerCase().includes("issue")))
    ) {
      this.setFocusOnIssueTab();
    } else if (currentPage && currentPage.state.tabName === "action-items") {
      //console.log("action-items tab--------------------");
      this.setFocusOnVendorTab();
    } else if (currentPage && currentPage.attributes.objectApiName === "Issue__c") {
      // console.log("issues refrence",currentPage && currentPage.attributes.name);
      this.setFocusOnIssueTab();
    } 
  }

  setFocusOnVendorTab() {
    const vendorTabs = this.template.querySelectorAll('[data-name="Vendors"]');
    vendorTabs.forEach((vendorTab) => {
      vendorTab.classList.add("bg-teal-500", "text-white");
    });
  }

  setFocusOnAgreementTab() {
    const agreementTab = this.template.querySelector(
      '[data-url="/customer/contract/Contract/Default"]'
    );
    if (agreementTab) {
      agreementTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnInsuranceTab() {
    const insuranceTab = this.template.querySelector(
      '[data-url="/customer/insurance/Insurance__c/Default"]'
    );
    if (insuranceTab) {
      insuranceTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnActionItemsTab() {
    const actionItemsTab = this.template.querySelector(
      '[data-url="/customer/task/Task/Default"]'
    );
    if (actionItemsTab) {
      actionItemsTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnVendorRequestTab() {
    const vendorRequestTab = this.template.querySelector(
      '[data-url="/customer/vendor-request/Vendor_Request__c/Default"]'
    );
    if (vendorRequestTab) {
      vendorRequestTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnDashboard() {
    const dashboardTab = this.template.querySelector(
      '[data-url="/analytics/s/dashboard"]'
    );
    if (dashboardTab) {
      dashboardTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnDashboard() {
    const dashboardTab = this.template.querySelector(
      '[data-url="/customer/dashboard"]'
    );
    if (dashboardTab) {
      dashboardTab.classList.add("bg-teal-500", "text-white");
    }
  }
  setFocusOnIssueTab() {
    const issueTab = this.template.querySelector(
      '[data-url="/customer/issue/Issue__c/default"]'
    );
    if (issueTab) { 
      issueTab.classList.add("bg-teal-500", "text-white");
    }
  }

  setFocusOnIssueTab() {
    const issueTab = this.template.querySelector(
      '[data-url="/customer/issue/Issue__c/default"]'
    );
    if (issueTab) {
      issueTab.classList.add("bg-teal-500", "text-white");
    }
  }

    handleClickDashboard1(event) {
      this.removeFocusClasses();
      this.addFocusClass(event.currentTarget);
      this.navigateToDashboard();
    }

    navigateToDashboard() {
      this[NavigationMixin.GenerateUrl]({
        type: "standard__webPage",
        attributes: {
          url: "/customer/dashboard"
        }
      }).then((url) => {
        window.location.href = url;
      });
    }

  /**
   * @description Handle click on Dashboard tab and navigate to the Dashboard page
   */
  // handleClickDashboard() {
  //   this[NavigationMixin.GenerateUrl]({
  //     type: "standard__webPage",
  //     attributes: {
  //       url: window.location.origin + "/analytics/s/dashboard" // Replace with the actual Aura page URL
  //     }
  //   }).then((url) => {
  //     window.location.href = url;
  //   });
  // }

  /**
   * @description Handle click on Account tab and navigate to the Vendor Account List page
   * @param {Event} event - The event object
   */
  handleClickAccount(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToVendorAccountList();
    console.log("navigateToVendorAccountList--------------------");
  }

  /**
   * @description Navigate to the Vendor Account List page
   */
  navigateToVendorAccountList() {
    this[NavigationMixin.Navigate]({
      type: "standard__objectPage",
      attributes: {
        objectApiName: "Account",
        actionName: "list"
      }
    });
  }

  /**
   * @description Handle click on Agreement tab and navigate to the Contract List page
   * @param {Event} event - The event object
   */
  handleClickAgreement(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToContractList();
  }

  /**
   * @description Navigate to the Contract List page
   */
  navigateToContractList() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/contract/Contract/Default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  /**
   * @description Handle click on Insurance tab and navigate to the Insurance List page
   * @param {Event} event - The event object
   */
  handleClickInsurance(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToInsuranceList();
  }

  /**
   * @description Navigate to the Insurance List page
   */
  navigateToInsuranceList() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/insurance/Insurance__c/Default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  /**
   * @description Handle click on Action Items tab and navigate to the Action Items List page
   * @param {Event} event - The event object
   */
  handleClickActionItems(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToActionItemsList();
  }

  /**
   * @description Navigate to the Action Items List page
   */
  navigateToActionItemsList() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/task/Task/Default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  /**
   * @description Handle click on Issue tab and navigate to the Issue List page
   * @param {Event} event - The event object
   */
  handleClickIssue(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToIssueList();
  }

  /**
   * @description Navigate to the Issue List page
   */
  navigateToIssueList() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/issue/Issue__c/default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  /**
   * @description Handle click on Vendor Request tab and navigate to the Vendor Request List page
   * @param {Event} event - The event object
   */
  handleClickRequest(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToVendorRequestList();
  }

  /**
   * @description Navigate to the Vendor Request List page
   */
  navigateToVendorRequestList() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/vendor-request/Vendor_Request__c/Default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }
  /**
   * @description Navigate to the Home Page
   */
  handleHomePage() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  handleClickUsers(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToUsers();
  }

  navigateToUsers() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/user/User/Default"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }
  /**
   * @description Handle tab change
   * @param {Event} event - The event object
   */
  handleTabChange(event) {
    this.selectedTabName = event.currentTarget.dataset.tab;
  }

  handleSupportPage(event) {
    this.removeFocusClasses();
    this.addFocusClass(event.currentTarget);
    this.navigateToSupport();
  }

  navigateToSupport() {
    this[NavigationMixin.GenerateUrl]({
      type: "standard__webPage",
      attributes: {
        url: "/customer/support"
      }
    }).then((url) => {
      window.location.href = url;
    });
  }

  /**
   * @description Handle search functionality
   * @param {Event} event - The event object
   */
  handleSearch(event) {
    const searchTerm = event.target.value.toLowerCase();
    const tabs = this.template.querySelectorAll(".focusable");

    tabs.forEach((tab) => {
      const tabName = tab.getAttribute("data-name").toLowerCase();
      tab.style.display = tabName.includes(searchTerm) ? "" : "none";
    });
  }

  /**
   * @description Remove focus classes from all focusable elements
   */
  removeFocusClasses() {
    this.template.querySelectorAll(".focusable").forEach((element) => {
      element.classList.remove("bg-teal-500", "text-white");
    });
  }

  /**
   * @description Add focus class to the clicked element
   * @param {HTMLElement} element - The element to add the focus class to
   */
  addFocusClass(element) {
    element.classList.add("bg-teal-500", "text-white");
  }
}