export const columnHeader = [
  "ID",
  "Name",
  "Account Status",
  "Created Date",
  "Overall Account Compliance",
  "Vendor Product",
  "Vendor Location Names"
];

export function getFormattedDateTime() {
  const today = new Date();
  const yyyy = today.getFullYear();
  const monthNames = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  const monthName = monthNames[today.getMonth()];
  const dd = String(today.getDate()).padStart(2, "0");
  const hh = String(today.getHours()).padStart(2, "0");
  const min = String(today.getMinutes()).padStart(2, "0");
  const ss = String(today.getSeconds()).padStart(2, "0");

  return `${dd}-${monthName}-${yyyy} ${hh}:${min}:${ss}`;
}

export function exportData(vendorData, accountName) {
  const formattedDate = getFormattedDateTime();
  const fileName = `${accountName}_Vendor_Data_${formattedDate}.xls`;

  let doc = "<table>";
  doc += "<style>";
  doc += "table, th, td {";
  doc += "    border: 1px solid black;";
  doc += "    border-collapse: collapse;";
  doc += "}";
  doc += "</style>";
  doc += "<tr>";
  columnHeader.forEach((element) => {
    doc += "<th>" + element + "</th>";
  });
  doc += "</tr>";
  vendorData.forEach((record) => {
    doc += "<tr>";
    doc += "<td>" + record.accountId + "</td>";
    doc += "<td>" + record.name + "</td>";
    doc += "<td>" + record.accountStatus + "</td>";
    doc += "<td>" + record.createdDate + "</td>";
    doc += "<td>" + record.overallAccountCompliance + "</td>";
    doc += "<td>" + record.vendorProduct + "</td>";
    doc += "<td>" + record.vendorLocationNames + "</td>";
    doc += "</tr>";
  });
  doc += "</table>";

  const element = "data:application/vnd.ms-excel," + encodeURIComponent(doc);
  let downloadElement = document.createElement("a");
  downloadElement.href = element;
  downloadElement.target = "_self";
  downloadElement.download = fileName;
  document.body.appendChild(downloadElement);
  downloadElement.click();
}

export function exportCsv(vendorData, accountName) {
  const formattedDate = getFormattedDateTime();
  const fileName = `${accountName}_Vendor_Data_${formattedDate}.csv`;

  let csvContent = columnHeader.join(",") + "\n";
  vendorData.forEach((record) => {
    let row = [
      record.accountId,
      record.name,
      record.accountStatus,
      record.createdDate,
      record.overallAccountCompliance,
      record.vendorProduct,
      record.vendorLocationNames
    ].join(",");
    csvContent += row + "\n";
  });

  const element =
    "data:text/csv;charset=utf-8," + encodeURIComponent(csvContent);
  let downloadElement = document.createElement("a");
  downloadElement.href = element;
  downloadElement.target = "_self";
  downloadElement.download = fileName;
  document.body.appendChild(downloadElement);
  downloadElement.click();
}

