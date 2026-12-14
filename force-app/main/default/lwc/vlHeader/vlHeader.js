import { LightningElement, track } from "lwc";

export default class VlHeader extends LightningElement {
  @track checked = true;

  changeToggle(event) {
    this.checked = !this.checked;
  }
}
