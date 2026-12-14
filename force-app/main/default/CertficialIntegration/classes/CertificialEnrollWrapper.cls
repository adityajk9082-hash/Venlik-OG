/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-06-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class CertificialEnrollWrapper {
  public String requestedTemplateName;
  public List<Integer> addOnPolicyType = new List<Integer>();
  public String requestorId;
  public String supplierId;
  public Boolean isEvidenceRequest;
  public String instructionText;
  public String projectName;
  public Vendor vendor;

  public CertificialEnrollWrapper(
    String requestedTemplateName,
    String requestorId,
    String supplierId,
    Boolean isEvidenceRequest,
    String instructionText,
    String projectName,
    Vendor vendor
  ) {
    this.requestedTemplateName = requestedTemplateName;
    this.requestorId = requestorId;
    this.supplierId = supplierId;
    this.isEvidenceRequest = isEvidenceRequest;
    this.instructionText = instructionText;
    this.projectName = projectName;
    this.vendor = vendor;
  }
  public class Vendor {
    public String firstName; //Test 15-03-20
    public String lastName; //Vendor2
    public String email; //488399239@yahoo.com
    public String addressLine1; //111Mainst
    public String addressLine2; //
    public String city; //Westminster
    public String state; //CA
    public String country; //US
    public String companyAddressLine1; //111Mainst
    public String companyAddressLine2; //
    public String postCode; //92684
    public String companyCity; //Westminster
    public String companyName; //TestOnly23
    public String companyPostalCode; //92683
    public String companyState; //CA
    public String companyCountry; //US
    public String taxId; //48-8399248
  }
}
