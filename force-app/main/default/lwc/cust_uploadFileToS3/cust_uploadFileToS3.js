import { LightningElement, api, wire } from "lwc";
import { CurrentPageReference } from "lightning/navigation";

import { generateLogJs, getErrorMessage, log, initLogger } from "c/logger";
import { fireEvent } from "c/pubsub";
import AllowedFileFormats from "@salesforce/label/c.AllowedFileFormats";

import getURLToUploadFileForVendor from "@salesforce/apex/Cust_VendorCtrl.getURLToUploadFileForVendor";
import isGuest from "@salesforce/user/isGuest";

export default class Cust_uploadFileToS3 extends LightningElement {
  @api basePath;
  showLoading;
  isGuestUser = isGuest;
  fileName = "No file chosen";
  pageRef;
  dropZoneClass = "drop-zone";
  label = {
    AllowedFileFormats
  };
  uploadedFiles = new Set(); // Track uploaded files to prevent duplicates

  async connectedCallback() {
    await initLogger().then(() => {
      log("cust_uploadFileToS3 logger initialized");
    });
  }

  @wire(CurrentPageReference)
  setCurrentPageReference(localPg) {
    this.pageRef = localPg;
  }

  handleDragOver(event) {
    event.preventDefault();
    this.dropZoneClass = "drop-zone drag-over";
  }

  handleDragLeave(event) {
    this.dropZoneClass = "drop-zone";
  }

  async handleDrop(event) {
    event.preventDefault();
    this.dropZoneClass = "drop-zone";
    const files = event.dataTransfer.files;
    if (files && files.length > 0) {
      this.fileName = files[0].name;
      await this.uploadFile(files[0]);
      // Reset after upload to allow re-uploading
      this.resetFileInput();
    }
  }

  async handleFileUpload(event) {
    const file = event.target.files[0];
    if (file) {
      this.fileName = file.name;
      await this.uploadFile(file);
      // Reset the file input to allow re-uploading the same file
      this.resetFileInput();
    }
  }

  // Method to reset file input
  resetFileInput() {
    try {
      const fileInput = this.template.querySelector('input[type="file"]');
      if (fileInput) {
        fileInput.value = '';
        this.fileName = "No file chosen";
      }
    } catch (error) {
      console.warn('Unable to reset file input:', error);
    }
  }

  // Public method to reset component state (can be called by parent)
  @api
  resetComponent() {
    this.resetFileInput();
    this.uploadedFiles.clear();
    this.showLoading = false;
    this.dropZoneClass = "drop-zone";
  }

  async uploadFile(file) {
    let filePath = "";
    try {
      this.showLoading = true;
      const originalFileName = file.name.replace(/[^\x20-\x7E]/g, " ");
      const dateTimeStamp = new Date().toISOString().replace(/[-:.]/g, "");
      const uniqueFileName = `${originalFileName.split(".").slice(0, -1).join(".")}_${dateTimeStamp}.${originalFileName.split(".").pop()}`;
      filePath = `${this.basePath}/${uniqueFileName}`;

      const uploadMeta = {
        originalFileName,
        dateTimeStamp,
        uniqueFileName,
        filePath,
        fileType: file.type,
        basePath: this.basePath
      };

      log("uploadMeta", JSON.stringify(uploadMeta, null, 2));

      const presignedUrl = await getURLToUploadFileForVendor({
        fileName: uploadMeta.filePath
      });

      const s3Response = await fetch(presignedUrl, {
        method: "PUT",
        body: file,
        headers: { "Content-Type": uploadMeta.fileType }
      });
      if (!s3Response.ok) {
        const errorText = await s3Response.text();
        console.error("S3 upload failed:", s3Response.status, errorText);
        throw new Error(`S3 upload failed with status ${s3Response.status}: ${errorText}`);
      }

      // Add to uploaded files tracking
      this.uploadedFiles.add(uploadMeta.filePath);
      
      this.dispatchEvent(new CustomEvent("uploaded", { detail: uploadMeta }));
    } catch (error) {
      generateLogJs(error, "file", "uploadFile", "", filePath);
      fireEvent(this.pageRef, "showToastMessage", {
        message: getErrorMessage(error),
        type: "error",
        timeout: 20
      });
      // Reset on error to allow retry
      this.resetFileInput();
    } finally {
      this.showLoading = false;
    }
  }
}
