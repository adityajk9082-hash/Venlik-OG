import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import { loadStyle } from "lightning/platformResourceLoader";
import { LightningElement, track } from "lwc";
export default class VlAuthenticationLayout extends LightningElement {
  @track rendernow = false;
  constructor() {
    super();
    loadStyle(this, THIRD_PARTY_CSS)
      .then(() => {
        console.log("CSS loaded successfully");
        this.rendernow = true;
      })
      .catch((error) => {
        console.error("Error loading CSS", error);
      });
  }
}
