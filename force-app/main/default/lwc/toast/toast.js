import { LightningElement, api, wire } from "lwc";
// import { registerListener } from "c/pubsub";
import { CurrentPageReference } from "lightning/navigation";

export default class Toast extends LightningElement {
  @api message;
  @api messageType;

  @wire(CurrentPageReference) pageRef;

  get isSuccess() {
    return this.messageType && this.messageType.toLowerCase() == "success";
  }

  get isWarning() {
    return this.messageType && this.messageType.toLowerCase() == "warning";
  }

  get isError() {
    return this.messageType && this.messageType.toLowerCase() == "error";
  }

  async connectedCallback() {
    // registerListener("showToastMessage", this.showToastMessage, this);
  }

  showToastMessage(event) {
    this.message = event.message;
    this.messageType = event.type;

    if (event.timeout) {
      setTimeout(() => {
        this.hideToastMessage();
      }, event.timeout * 1000);
    }
  }

  handleClose() {
    this.isError = false;
  }
  handleCloseWarning() {
    this.isWarning = false;
  }
  handleCloseSuccess() {
    this.isSuccess = false;
  }

  hideToastMessage() {
    this.message = "";
    this.messageType = "";
  }
}
