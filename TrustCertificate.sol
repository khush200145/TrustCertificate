pragma solidity ^0.8.39;
error NotUniversityAuthenticated();
contract TrustCertificate{
  
    uint256 public totalCertificatesIssued;
    address public immutable universityAddress;
    mapping(address student=>Certificate[]) public Certificates;
    mapping(bytes32=>bool)  certificateExists;
    mapping(address=> Student) studentDetails;
    mapping(uint256 certID=>bool) OfficialCertID; 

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
    uint256 timestamp;

 }

 struct Student{
    address studentAddress;
    string studentName;
    uint256 totalCertificates;
 }
 
 function addCertificate(uint256 certID) public onlyUniversity{
    OfficialCertID[certID]=true;
 }

    function registerCertificate(address studentAddress, string memory courseName,uint256 certID,string memory studentName) public onlyUniversity{
     require(OfficialCertID[certID]==true,"Invalid certification ID");
     bytes32 hash=keccak256(abi.encode(courseName,studentAddress,certID));
     Certificate[] storage certs= Certificates[studentAddress];
     for(uint256 i=0;i<certs.length;i++){
      if(certs[i].certID==certID){
        revert("Certificate with same certID already added");
      }
     }


     studentDetails[studentAddress].studentAddress=studentAddress;
      studentDetails[studentAddress].studentName=studentName;
       studentDetails[studentAddress].totalCertificates++;
     Certificates[studentAddress].push(Certificate({
       courseName:courseName,
        certHash:hash,
        certID:certID,
        status:CertificateStatus.Active,
        timestamp:block.timestamp
      
     }));
     totalCertificatesIssued+=1;
     certificateExists[hash]=true;
    }
    function verifyCertificate(address student,uint256 certID) public view returns (bool){
    Certificate[] storage certs=Certificates[student];
    uint256 curr_time=block.timestamp;
    for(uint256 i=0;i<certs.length;i++){
      if(certs[i].certID==certID){
         if(curr_time-certs[i].timestamp>=180 days){
            return false;
         }
         if(certs[i].status==CertificateStatus.Revoked){
            return false;
         }
         return certificateExists[certs[i].certHash];
      }
    }
    
    }
    function updateCertificateStatus(address student, uint256 certID) public {
      Certificate[] storage certs=Certificates[student];
      uint256 curr_time=block.timestamp;
      for(uint256 i=0;i<certs.length;i++){
         if(certs[i].certID==certID){
            if(certs[i].status==CertificateStatus.Expired){
               return;
            }
         if(curr_time-certs[i].timestamp>=180 days){
         certs[i].status=CertificateStatus.Expired;
         certificateExists[certs[i].certHash]=false;
         return;
         }
         }
      }
    }


    function certificateDetails(address student, uint256 certID ) public view returns(string memory courseName, bytes32 certHash, string memory status) {
     Certificate[] storage certs= Certificates[student];

     for(uint256 i=0;i<certs.length;i++){
        if(certs[i].certID==certID){
         string memory status;
          if( certs[i].status==CertificateStatus.Active){
    status="Active";
    return(
                certs[i].courseName,
                certs[i].certHash,
                status
                
            ) ;
  }
   if( certs[i].status==CertificateStatus.Revoked){
    status= "Revoked";
    return(
                certs[i].courseName,
                certs[i].certHash,
                status
                
            ) ;
  }
   if( certs[i].status==CertificateStatus.Expired){
    status= "Expired";
            return(
                certs[i].courseName,
                certs[i].certHash,
                status
                
            ) ;
        }
     }
     revert ("Certificate Not Found");

    }
    }

    function viewStudentAllCertDetails(address student) public view returns(Certificate[] memory){
        return Certificates[student];
    }
    
    function viewCertificateStatus(address student, uint256 certID) public view returns(string memory status){
    Certificate[] storage cert=Certificates[student];
    for(uint256 i=0;i<cert.length;i++){
   if(cert[i].certID==certID){
  if( cert[i].status==CertificateStatus.Active){
    return "Active";
  }
   if( cert[i].status==CertificateStatus.Revoked){
    return "Revoked";
  }
   if( cert[i].status==CertificateStatus.Expired){
    return "Expired";
  }
   }
    }
    }
    function revokeCertificate(address student, uint256 certID) public onlyUniversity{
    Certificate[] storage certs=Certificates[student];
 for(uint256 i=0;i<certs.length;i++){
    if(certs[i].certID==certID){
        require(certs[i].status==CertificateStatus.Active,"Certificate is not Active");
        
        certs[i].status=CertificateStatus.Revoked;
        return;
    }
 }
 revert("Certificate Not Found");
    }
    


    modifier onlyUniversity(){
    if(msg.sender!=universityAddress){
     revert NotUniversityAuthenticated();
    
    }
    _;
    }
}