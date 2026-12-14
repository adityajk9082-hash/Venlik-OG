import img from "@salesforce/resourceUrl/venlinkLogo";
import { generateLogJs } from "c/logger";
import { fireEvent } from "c/pubsub";
import { CurrentPageReference } from "lightning/navigation";
import { LightningElement, track, wire } from "lwc";

import SignInPasswordRequiredMessage from "@salesforce/label/c.Sign_In_Password_Required_Message";
import SignInUsernameRequiredMessage from "@salesforce/label/c.Sign_In_Username_Required_Message";
import SignInVenLinkTermRequiredMessage from "@salesforce/label/c.Sign_In_VenLink_Term_Required_Message";

import getTermsLink from "@salesforce/apex/Cust_KeyValueHelper.getTextValueForJS";
import login from "@salesforce/apex/SignInCtrl.login";
import { NavigationMixin } from "lightning/navigation";
export default class VlSignIn extends NavigationMixin(LightningElement) {
  @track image = img;
  @track username = "";
  @track password = "";
  @track remembermeCheckboxValue = false;
  @track termsConditionsCheckboxValue = false;
  @track isError = false;
  @track message = "";
  egdeAgent = false;
  isPasswordVisible = false;
  passwordInputType = "password";
  venlinkTermsLink;

  connectedCallback() {
    const savedUsername = localStorage.getItem("rememberedUsername");
    const savedPassword = localStorage.getItem("rememberedPassword");
    const isRemembered = localStorage.getItem("rememberMeCheckBox") === "true";

    if (isRemembered) {
      this.username = savedUsername || "";
      this.password = savedPassword || "";
      this.remembermeCheckboxValue = true;
    }
    const userAgent = navigator.userAgent;
    this.egdeAgent = userAgent.indexOf("Edg") > -1;
    this.getTermsLink();
  }

  handlePasswordChange(event) {
    this.password = event.target.value;
  }

  togglePasswordVisibility() {
    // console.log("test", navigator.userAgent);
    if (this.passwordInputType === "password") {
      this.isPasswordVisible = true;
      this.passwordInputType = "text";
    } else {
      this.passwordInputType = "password";
      this.isPasswordVisible = false;
    }
  }

  @wire(CurrentPageReference)
  setCurrentPageReference(localPg) {
    this.pageRef = localPg;
  }

  get disableSubmitButton() {
    // console.log("--this.username", this.username);
    // console.log("--this.password", this.password);
    // console.log(
    //   "--this.termsConditionsCheckboxValue",
    //   this.termsConditionsCheckboxValue
    // );
    return (
      !this.username || !this.password || !this.termsConditionsCheckboxValue
    );
  }

  startUrl = "/account/";

  handleUsernameChange(event) {
    this.username = event.target.value;
  }

  handleBackToWebsite() {
    window.location.href = "https://venlink.com/";
  }
  async getTermsLink() {
    try {
      this.venlinkTermsLink = await getTermsLink({
        key: "Venlink_Terms"
      });
      // console.log("Terms link:", this.venlinkTermsLink);
    } catch (error) {
      generateLogJs(error, "VlSignIn", "getTermsLink", "");
    }
  }
  handleTerms() {
    try {
      if (this.venlinkTermsLink) {
        this[NavigationMixin.Navigate]({
          type: "standard__webPage",
          attributes: {
            url: this.venlinkTermsLink
          }
        });
      }
    } catch (error) {
      generateLogJs(error, "VlSignIn", "handleTerms", "");
    }
  }

  handlePasswordChange(event) {
    this.password = event.target.value;
  }

  // async handleLogin() {
  //   try {
  //     console.log(' -----1')
  //     if (this.termsConditionsCheckboxValue) {
  //       console.log("----------2")
  //       const response = await login({
  //         username: this.username,
  //         password: this.password,
  //         startUrl: this.startUrl
  //       });

  //       console.log("Login response:", response);

  //       if (response) {
  //         console.log("Redirecting to:", response);
  //         window.location.href = response;
  //       }
  //     } else {
  //       fireEvent(this.pageRef, "showToastMessage", {
  //         message: SignInTermMessage,
  //         type: "error",
  //         timeout: 10
  //       });
  //     }
  //   } catch (error) {
  //     fireEvent(this.pageRef, "showToastMessage", {
  //       message: SignInEmailPasswordValidationMessage,
  //       type: "error",
  //       timeout: 10
  //     });

  //     generateLogJs(
  //       error,
  //       "Cust_vendorDetail",
  //       "getRecords",
  //       "Customer",
  //       "" + this.username + "--" + this.password
  //     );
  //   }
  // }


      async handleLogin() {
        console.log("LOGIN STARTED");

        try {
            console.log("USERNAME:", this.username);
            console.log("START URL:", this.startUrl);

            const response = await login({
                username: this.username,
                password: this.password,
                startUrl: this.startUrl
            });

            console.log("LOGIN SUCCESS:", response);

            if (response) {
                window.location.href = response;
            }

        } catch (error) {
            console.error("ACTUAL LOGIN ERROR:", error);
            console.error("ERROR BODY:", error?.body);
            console.error("ERROR MESSAGE:", error?.message);
        }
    }

  handleCheckbox(event) {
    const checkBoxName = event.target.name;
    const isChecked = event.target.checked;
    if (checkBoxName === "rememberMeCheckBox") {
      this.remembermeCheckboxValue = isChecked;
    } else if (checkBoxName === "termsConditionsCheckBox") {
      this.termsConditionsCheckboxValue = isChecked;
    }
    if (this.remembermeCheckboxValue) {
      // Save credentials in localStorage
      localStorage.setItem("rememberedUsername", this.username);
      localStorage.setItem("rememberedPassword", this.password);
      localStorage.setItem("rememberMeCheckBox", "true");
    }

    // console.log("Remember Me Checked:", this.remembermeCheckboxValue);
    // console.log(
    //   "Terms and Conditions Checked:",
    //   this.termsConditionsCheckboxValue
    // );
  }

  handleClose() {
    this.isError = false;
  }

  handleValidation() {
    if (!this.username) {
      fireEvent(this.pageRef, "showToastMessage", {
        message: SignInUsernameRequiredMessage,
        type: "error",
        timeout: 10
      });
      return;
    }
    if (!this.password) {
      fireEvent(this.pageRef, "showToastMessage", {
        message: SignInPasswordRequiredMessage,
        type: "error",
        timeout: 10
      });
      return;
    }
    if (!this.termsConditionsCheckboxValue) {
      fireEvent(this.pageRef, "showToastMessage", {
        message: SignInVenLinkTermRequiredMessage,
        type: "error",
        timeout: 10
      });
      return;
    }
  }
}