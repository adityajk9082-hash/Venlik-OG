import THIRD_PARTY_CSS from "@salesforce/resourceUrl/TailwindCSS";
import { loadStyle } from "lightning/platformResourceLoader";
import { LightningElement, track } from "lwc";
export default class VlThemeLayout extends LightningElement {
  @track showPage = false;
  @track items = "lg:col-span-2 hidden lg:block "
  @track isSidebarOpen = false; 
  constructor() {
    super();
    loadStyle(this, THIRD_PARTY_CSS)
      .then(() => {
        this.showPage = true;
        console.log("CSS loaded successfully----1");
      })
      .catch((error) => {
        console.error("Error loading CSS", error);
      });
  }
    toggleSidebar() {
      // console.log("toggleSidebar innn theme layout");
        this.isSidebarOpen = !this.isSidebarOpen;
        if (this.isSidebarOpen) { 
          this.items = "lg:col-span-2 z-50 w-2/3 shadow-2xl bg-white sm:block fixed top-0 sidebar ";
        }else{
          this.items = "lg:col-span-2 hidden lg:block"
        }
        // console.log("isSidebarOpen", this.isSidebarOpen);
    }


    
}
