import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import { loadStyle } from "lightning/platformResourceLoader";
import { LightningElement } from "lwc";
export default class VlThemeLayout extends LightningElement {
  connectedCallback() {
    loadStyle(this, THIRD_PARTY_CSS);
  }
}
