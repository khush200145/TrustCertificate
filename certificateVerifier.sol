pragma solidity ^0.8.39;
error NotUniversityAuthenticated();
contract certificateVerifier{
    address[] public students ;
    uint256 public totalCertificatesIssued;
    address public immutable universityAddress;
    mapping(address student=>Certificate[]) public Certificates;
    mapping(bytes32=>bool)  certificateExists;

    constructor(){
        universityAddress=msg.sender;
    }
 struct Certificate{
    uint256 certID;
    string courseName;
    bytes32 certHash;
 }
 

    function registerCertificate(address student, string memory courseName,uint256 certID) public onlyUniversity{
     bytes32 hash=keccak256(abi.encode(courseName,student,certID));
     students.push(student);
     Certificates[student].push(Certificate({
        courseName:courseName,
        certHash:hash,
        certID:certID
     }));
     totalCertificatesIssued+=1;
     certificateExists[hash]=true;
    }
    function verifyCertificate(bytes32 certificateHash) public view returns (bool){
    return certificateExists[certificateHash];
    }
    modifier onlyUniversity(){
    if(msg.sender!=universityAddress){
     revert NotUniversityAuthenticated();
    
    }
    _;
    }
}