import generateLog from "@salesforce/apex/LogController.createLog";
import isLoggingEnabled from '@salesforce/apex/LoggingSettingController.isLoggingEnabled';

let loggingEnabled = false;

export function getErrorMessage(error) {
  let msg = error;
  if (error && error.body && error.body.message) {
    msg = error.body.message;
  } else if (error && error.message) {
    msg = error.message;
  }

  try {
    if (msg) {
      const parseMsg = JSON.parse(msg);
      if (parseMsg.message) {
        msg = parseMsg.message;
      }
    }
  } catch (e) {
    console.log("--- Error is not JSON--", msg);
  }
  return msg;
}
export function generateLogJs(
  error,
  module,
  method,
  platform,
  parameters,
  pageRef
) {
  console.log("error", JSON.stringify(error));
  let obj = {};
  obj.logType = "Error Log";
  let msg = error;
  if (error && error.body && error.body.message) {
    msg = error.body.message;
  } else if (error && error.message) {
    msg = error.message;
  }

  try {
    if (msg) {
      const parseMsg = JSON.parse(msg);
      if (parseMsg.message) {
        msg = parseMsg.message;
      }
    }
  } catch (e) {
    console.log("--- Error is not JSON--", msg);
  }
  obj.errorMessage = msg;
  obj.stackTrace = JSON.stringify(error);
  obj.pageUrl = window.location.href;
  obj.module = module;
  obj.method = method;
  obj.platform = platform;
  obj.parameters = parameters;
  if (pageRef) {
    obj.pageRef = JSON.stringify(pageRef);
  }
  console.log("----", JSON.stringify(obj));
  return generateLog({ log: obj });
}

export function generateLogForInfoJs(
  message,
  module,
  method,
  platform,
  parameters,
  pageRef
) {
  console.log("infojs");
  let obj = {};
  obj.logType = "Info Log";
  obj.errorMessage = message;
  obj.stackTrace = message;
  obj.pageUrl = window.location.href;
  obj.module = module;
  obj.method = method;
  obj.platform = platform;
  obj.parameters = parameters;
  if (pageRef) {
    obj.pageRef = JSON.stringify(pageRef);
  }
  return generateLog({ log: obj });
}

export async function initLogger() {
  try {
    loggingEnabled = await isLoggingEnabled();
  } catch (error) {
    console.error('Logger init error', error);
  }
}

export function log(...args) {
  if (loggingEnabled) {
    console.log(...args);
  }
}