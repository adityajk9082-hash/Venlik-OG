import { LightningElement, api } from "lwc";
import fetchRecords from "@salesforce/apex/ReusableLookupController.fetchRecords";

const DELAY = 500;

export default class ReusableLookup extends LightningElement {
  @api helpText = "custom search lookup";
  @api label = " Search Contact";
  @api required;
  @api selectedIconName = "standard:contact";
  @api objectLabel = "Contact";
  recordsList = [];
  selectedRecordName;
  @api availableCategories = [];
  @api venlinkValue = "";
  @api objectApiName = "Contact";
  @api fieldApiName = "Name";
  @api otherFieldApiName = "";
  @api otherFieldLabel = ""; // API property for toLabel alias
  @api otherFieldApiName1 = "City__c";
  @api searchString = "";
  @api selectedRecordId = "";
  @api parentRecordId;
  @api parentFieldApiName;
  @api isDisabled = false;
  @api filterClause = "";
  @api placeholder = "";
  preventClosingOfSerachPanel = false;
  selectedIndex = -1;
  
  // Properties to store computed values
  hasOtherField = false;
  optionClasses = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta';
  optionStyles = 'cursor: pointer;';
  dropdownStyles = 'max-height: 200px;';
  listStyles = '';

  get methodInput() {
    return {
      objectApiName: this.objectApiName,
      fieldApiName: this.fieldApiName,
      otherFieldApiName: this.otherFieldApiName,
      otherFieldLabel: this.otherFieldLabel, // Include otherFieldLabel in method input
      searchString: this.searchString,
      selectedRecordId: this.selectedRecordId,
      parentRecordId: this.parentRecordId,
      parentFieldApiName: this.parentFieldApiName,
      filterClause: this.filterClause
    };
  }



  get showRecentRecords() {
    if (!this.recordsList) {
      return false;
    }
    return this.recordsList.length > 0;
  }

  //getting the default selected record
  connectedCallback() {
    // Calculate hasOtherField and dependent styles once
    this.hasOtherField = this.otherFieldApiName && this.otherFieldApiName.trim() !== '';
    
    // Set styles based on hasOtherField
    if (this.hasOtherField) {
      this.optionStyles = 'padding: 6px 10px; border-bottom: 1px solid #f3f3f3; cursor: pointer; transition: background-color 0.2s ease-in-out;';
      this.dropdownStyles = 'border: 1px solid #d8dde6; border-radius: 6px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); max-height: 200px;';
      this.listStyles = 'padding: 0; margin: 0;';
    } else {
      this.optionStyles = 'cursor: pointer;';
      this.dropdownStyles = 'max-height: 200px;';
      this.listStyles = '';
    }
    
    if (this.selectedRecordId) {
      this.fetchSobjectRecords(true);
    }
  }

  //call the apex method
  fetchSobjectRecords(loadEvent) {
    fetchRecords({
      inputWrapper: this.methodInput
    })
      .then((result) => {
        if (loadEvent && result) {
          this.selectedRecordName = result[0].mainField;
        } else if (result) {
          this.recordsList = JSON.parse(JSON.stringify(result));
          result.sort((a, b) => a.mainField.localeCompare(b.mainField));

          const availableCategoryIds = this.availableCategories && Array.isArray(this.availableCategories) 
            ? this.availableCategories.map((item) => item.id)
            : [];

          // Filter records based on category id - no manual formatting needed when using toLabel()
          this.recordsList = result.filter(
            (record) => !availableCategoryIds.includes(record.id)
          );
          // The subField is already properly formatted by toLabel() when otherFieldLabel is specified
        } else {
          this.recordsList = [];
        }
      })
      .catch((error) => {
        console.log(error);
      });
  }

  get isValueSelected() {
    return this.selectedRecordId;
  }

  //handler for calling apex when user change the value in lookup
  handleChange(event) {
    this.searchString = event.target.value;
    // console.log("Search String: " , this.searchString);
    if (!this.searchString) {
      let selectedRecord = {
      mainField: '',
      id: ''
    };
    // Creates the event
    const deselectedEvent = new CustomEvent("valuedeselected" , {
      detail: selectedRecord
    });
    //dispatching the custom event
    this.dispatchEvent(deselectedEvent);
    }
    this.fetchSobjectRecords(false);
  }
  handleClick() {
    this.fetchSobjectRecords(false);
  }

  //handler for clicking outside the selection panel
  handleBlur() {
    this.recordsList = [];
    this.preventClosingOfSerachPanel = false;
  }

  //handle the click inside the search panel to prevent it getting closed
  handleDivClick() {
    this.preventClosingOfSerachPanel = true;
  }

  //handler for deselection of the selected item
  handleCommit() {
    this.selectedRecordId = "";
    this.selectedRecordName = "";

    // Creates the event
    const deselectedEvent = new CustomEvent("valuedeselected");
    //dispatching the custom event
    this.dispatchEvent(deselectedEvent);
  }

  //handler for selection of records from lookup result list
  handleSelect(event) {
    let selectedRecord = {
      mainField: event.currentTarget.dataset.mainfield,
      subField: event.currentTarget.dataset.subfield,
      id: event.currentTarget.dataset.id
    };
    this.selectedRecordId = selectedRecord.id;
    this.selectedRecordName = selectedRecord.mainField;
    this.recordsList = [];
    // Creates the event
    const selectedEvent = new CustomEvent("valueselected", {
      detail: selectedRecord
    });
    //dispatching the custom event
    this.dispatchEvent(selectedEvent);
    const input = this.template.querySelector("lightning-input");
    input.setCustomValidity("");
    input.reportValidity();
  }

  //to close the search panel when clicked outside of search input
  handleInputBlur(event) {
    // Debouncing this method: Do not actually invoke the Apex call as long as this function is
    // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
    window.clearTimeout(this.delayTimeout);
    // eslint-disable-next-line @lwc/lwc/no-async-operation
    this.delayTimeout = setTimeout(() => {
      if (!this.preventClosingOfSerachPanel) {
        this.recordsList = [];
      }
      this.preventClosingOfSerachPanel = false;
    }, DELAY);
  }

  handleKeyDown(event) {
    if (this.recordsList.length > 0) {
      if (event.key === "ArrowDown") {
        this.selectedIndex = (this.selectedIndex + 1) % this.recordsList.length;
        this.highlightSelectedItem();
      } else if (event.key === "ArrowUp") {
        this.selectedIndex =
          (this.selectedIndex - 1 + this.recordsList.length) %
          this.recordsList.length;
        this.highlightSelectedItem();
      } else if (event.key === "Enter") {
        this.selectHighlightedItem();
      }
    }
  }

  highlightSelectedItem() {
    const items = this.template.querySelectorAll(".slds-listbox__option");
    items.forEach((item, index) => {
      if (index === this.selectedIndex) {
        if (this.hasOtherField) {
          item.style.backgroundColor = "#e9ecef";
          item.style.outline = "2px solid #0176d3";
          item.style.outlineOffset = "-2px";
        } else {
          item.classList.add("bg-gray-300", "text-black");
        }
      } else {
        if (this.hasOtherField) {
          item.style.backgroundColor = "";
          item.style.outline = "";
          item.style.outlineOffset = "";
        } else {
          item.classList.remove("bg-gray-300", "text-black");
        }
      }
    });
  }

  selectHighlightedItem() {
    if (
      this.selectedIndex >= 0 &&
      this.selectedIndex < this.recordsList.length
    ) {
      const selectedRecord = this.recordsList[this.selectedIndex];
      this.selectedRecordId = selectedRecord.id;
      this.selectedRecordName = selectedRecord.mainField;
      this.recordsList = [];
      const selectedEvent = new CustomEvent("valueselected", {
        detail: selectedRecord
      });
      this.dispatchEvent(selectedEvent);
    }
  }

  handleOptionHover(event) {
    // Only apply hover effects for enhanced options
    if (this.hasOtherField) {
      const items = this.template.querySelectorAll(".slds-listbox__option");
      const currentIndex = Array.from(items).indexOf(event.currentTarget);
      if (currentIndex !== this.selectedIndex) {
        event.currentTarget.style.backgroundColor = '#f8f9fa';
      }
    }
  }

  handleOptionLeave(event) {
    // Only remove hover effects for enhanced options
    if (this.hasOtherField) {
      const items = this.template.querySelectorAll(".slds-listbox__option");
      const currentIndex = Array.from(items).indexOf(event.currentTarget);
      if (currentIndex !== this.selectedIndex) {
        event.currentTarget.style.backgroundColor = '';
      }
    }
  }

  @api
  setValidityError(validityMsg) {
    const input = this.template.querySelector("lightning-input");
    input.setCustomValidity(validityMsg);
    input.reportValidity();
  }
}
