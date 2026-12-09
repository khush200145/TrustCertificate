pragma solidity ^0.8.39;
error NotUniversityAuthenticated();
contract certificateVerifier{
    address[] public students ;
    uint256 public totalCertificatesIssued;
    address public immutable universityAddress;
    mapping(address student=>bytes32 certificateHash) public certificateHashViewer;

    constructor(){
        universityAddress=msg.sender;
    }

 

    function registerCertificate(address student, string memory courseName) public onlyUniversity{
     bytes32 hash=keccak256(abi.encode(courseName,student));
     students.push(student);
     certificateHashViewer[student]=hash;
     totalCertificatesIssued+=1;
    }
    function verifyCertificate(address student, bytes32 certificateHash) public view returns (bool){
     bytes32 hashInDatabase = certificateHashViewer[student];
     if(hashInDatabase== certificateHash){
        return true;
     }else{
        return false;
     }
    }
    modifier onlyUniversity(){
    if(msg.sender!=universityAddress){
     revert NotUniversityAuthenticated();
    
    }
    _;
    }
}