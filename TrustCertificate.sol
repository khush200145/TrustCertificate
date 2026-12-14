pragma solidity ^0.8.39;
error NotUniversityAuthenticated();
contract TrustCertificate{
  
    uint256 public totalCertificatesIssued;
    address public immutable universityAddress;
    mapping(address student=>Certificate[]) public Certificates;
    mapping(bytes32=>bool)  certificateExists;
    mapping(address=> Student) studentDetails;

    constructor(){
        universityAddress=msg.sender;
    }
 enum CertificateStatus{
    Active,
    Revoked,
    Expired
 }


 struct Certificate{
    uint256 certID;
    string courseName;
    bytes32 certHash;
    CertificateStatus status;

 }

 struct Student{
    address studentAddress;
    string studentName;
    uint256 totalCertificates;
 }
 

    function registerCertificate(address studentAddress, string memory courseName,uint256 certID,string memory studentName) public onlyUniversity{
     bytes32 hash=keccak256(abi.encode(courseName,studentAddress,certID));
     studentDetails[studentAddress].studentAddress=studentAddress;
      studentDetails[studentAddress].studentName=studentName;
       studentDetails[studentAddress].totalCertificates++;
     Certificates[studentAddress].push(Certificate({
       courseName:courseName,
        certHash:hash,
        certID:certID,
        status:CertificateStatus.Active
      
     }));
     totalCertificatesIssued+=1;
     certificateExists[hash]=true;
    }
    function verifyCertificate(bytes32 certificateHash) public view returns (bool){
    return certificateExists[certificateHash];
    }

    function certificateDetails(address student, uint256 certID ) public view returns(string memory courseName, bytes32 certHash, CertificateStatus status) {
     Certificate[] storage certs= Certificates[student];

     for(uint256 i=0;i<certs.length;i++){
        if(certs[i].certID==certID){
            return(
                certs[i].courseName,
                certs[i].certHash,
                certs[i].status
                
            ) ;
        }
     }
     revert ("Certificate Not Found");

    }

    function viewStudentAllCertDetails(address student) public view returns(Certificate[] memory){
        return Certificates[student];
    }
    
    function viewCertificateStatus(address student, uint256 certID) public view returns(CertificateStatus status){
    Certificate[] storage cert=Certificates[student];
    for(uint256 i=0;i<cert.length;i++){
   if(cert[i].certID==certID){
  return cert[i].status;
   }
    }
    }
    


    modifier onlyUniversity(){
    if(msg.sender!=universityAddress){
     revert NotUniversityAuthenticated();
    
    }
    _;
    }
}