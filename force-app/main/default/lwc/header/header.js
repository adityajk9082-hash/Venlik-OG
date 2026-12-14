import sitePrefix from "@salesforce/apex/Cust_KeyValueHelper.getTextValueForJS";
import getUserById from "@salesforce/apex/Cust_UsersListCtrl.getUserById";
import CustomerPortalAdmin from "@salesforce/customPermission/Customer_Portal_Admin";
import img from "@salesforce/resourceUrl/venlinkLogo";
import { LightningElement, track } from "lwc";
// import isGuest from "@salesforce/user/isGuest";
// import basePath from "@salesforce/community/basePath";
import userId from "@salesforce/user/Id";
import { generateLogJs, log } from "c/logger";
import { NavigationMixin } from "lightning/navigation";
export default class VlHeader extends NavigationMixin(LightningElement) {
  @track image;
  @track checked = true;
  @track isProfileOpen = false;
  currentUserId = userId;
  @track userDetails;
  @track userName;
  togglesidebar = false;

  image = img;

  async connectedCallback() {
    // await initLogger();
    this.getSitePrefix();
    console.log("img", this.image);
  }

  changeToggle(event) {
    this.checked = !this.checked;
  }

  handleOpenProfile() {
    this.isProfileOpen = !this.isProfileOpen;
  }

  async getSitePrefix() {
    this.sitePrefix = await sitePrefix({
      key: "SitePrefix"
    });
    this.getUserDetails();
  }

  async getUserDetails() {
    log("this.currentUserId-------", this.currentUserId);
    const result = await getUserById({
      userId: this.currentUserId
    });
    log("result-------", result);
    let initials = result.license
      .split(" ")
      .map((word) => word.charAt(0))
      .join("");
    let cpOnly = initials.charAt(0) + initials.charAt(1);

    if (initials.charAt(2) === "P") {
      cpOnly += "+";
    }

    this.userDetails = result.name ;
    this.userName = result.name;
    this.userName = result.username;

    log("this.userDetails-------", this.userDetails);
  }

  get isGuest() {
    return isGuest;
  }

  get logoutLink() {
    try {
      const sitePrefix = this.sitePrefix;
      console.log("sitePrefix", sitePrefix);
      console.log("logoutLink", "sitePrefix", sitePrefix);
      return `/${sitePrefix}/secur/logout.jsp?retUrl=/${sitePrefix}/login`;
    } catch (error) {
      generateLogJs(error, "VlHeader", "logoutLink", "LWC", {}, null);
    }
  }

  get showAccountProfile() {
    return CustomerPortalAdmin;
  }

  handleLogout() {
    // Redirects to the logout link
    window.location.href = this.logoutLink;
  }

  //It will navigate on the AccountProfile
  navigateToAccountProfile() {
    this[NavigationMixin.Navigate]({
      type: "standard__webPage",
      attributes: {
        url: window.location.origin + "/customer/account-profile"
      },
      state: {
        userId: this.currentUserId
      }
    });
  }
  handleAccountProfile() {
    this.isProfileOpen = false;
    this.navigateToAccountProfile();
  }

  //It will navigate on the Userprofile
  navigateToUserProfile() {
    this[NavigationMixin.Navigate]({
      type: "standard__webPage",
      attributes: {
        url: window.location.origin + "/customer/user-profile"
      },
      state: {
        userId: this.currentUserId
      }
    });
  }
  handleUserProfile() {
    this.isProfileOpen = false;
    this.navigateToUserProfile();
  }

  isProfileClose() {
    try {
      this.isProfileOpen = false;
    } catch (error) {
      generateLogJs(error, "VlHeader", "isProfileClose", "LWC", {}, null);
    }
  }
  handleSidebarToggle() {
    console.log("handleSidebarToggle triggered in child");
    this.dispatchEvent(
      new CustomEvent("togglesidebar", {
        detail: (this.togglesidebar = !this.togglesidebar)
      })
    );
  }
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
  isProfileOptionsClose(event) {
    try {
      // console.log("isProfileOptionsClose", event.target.value);
      if (event.relatedTarget && event.relatedTarget.dataset.ignoreBlur) {
        return;
      }
      this.isProfileOpen = false;
    } catch (error) {
      generateLogJs(
        error,
        "VlHeader",
        "isProfileOptionsClose",
        "LWC",
        {},
        null
      );
    }
  }
}
