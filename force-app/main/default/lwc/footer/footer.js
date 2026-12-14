import getVenlinkWebsiteAddress from "@salesforce/apex/Cust_KeyValueHelper.getTextValueForJS";
import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import { generateLogJs } from "c/logger";
import { NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import { LightningElement } from "lwc";

export default class VlFooter extends NavigationMixin(LightningElement) {
  venlinkWebsiteAddress;

  get currentYear() {
    return new Date().getFullYear();
  }

  async connectedCallback() {
    loadStyle(this, THIRD_PARTY_CSS).catch((error) => {
      generateLogJs(error, "VlFooter", "loadStyles", "LWC", "");
    });
    await this.fetchVenlinkWebsiteAddress();
  }

  async fetchVenlinkWebsiteAddress() {
    try {
      this.venlinkWebsiteAddress = await getVenlinkWebsiteAddress({
        key: "Venlink_Website_Address"
      });
      // console.log("venlinkWebsiteAddress fetched:", this.venlinkWebsiteAddress);
    } catch (error) {
      generateLogJs(error, "VlFooter", "fetchVenlinkWebsiteAddress", "");
    }
  }
  handleVenlink() {
    try {
      if (this.venlinkWebsiteAddress) {
        this[NavigationMixin.Navigate]({
          type: "standard__webPage",
          attributes: {
            url: this.venlinkWebsiteAddress
          }
        });
      }
    } catch (error) {
      generateLogJs(error, "VlFooter", "handleVenlink", "");
    }
  }
}
