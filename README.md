TrustCertificate

A decentralized certificate verification system built with Solidity. This smart contract enables an authorized university to issue certificates on-chain and allows anyone to verify certificate authenticity using cryptographic hashes.

Features
University-only certificate issuance
Tamper-resistant certificate records
Cryptographic certificate hashing using Keccak-256
Public certificate verification
On-chain storage of issued certificates
Tracks total certificates issued
Smart Contract Overview

The contract stores:

University wallet address
List of registered students
Certificate hash associated with each student
Total certificates issued

Only the university address that deploys the contract can register new certificates.

How It Works
1. Deploy Contract

The contract deployer automatically becomes the university authority.

2. Issue Certificate
registerCertificate(
    studentAddress,
    "Blockchain Development"
);

The contract generates a unique certificate hash using:

keccak256(
    abi.encode(courseName, studentAddress)
);

3. Verify Certificate
verifyCertificate(
    studentAddress,
    certificateHash
);
 

Returns:

true

if the certificate is valid, otherwise:

false

Technology Stack
Solidity ^0.8.39
Ethereum Compatible Blockchain
Remix IDE
Keccak256 Hashing
Security

The contract uses an access-control modifier:

onlyUniversity

to ensure that only the university can issue certificates. Unauthorized calls revert with:

NotUniversityAuthenticated()

Future Improvements
Support multiple certificates per student
Add course IDs and certificate metadata
Store issue timestamps
NFT-based certificates
Frontend integration using Ethers.js
Deployment on Sepolia Testnet
Author

Kushal Gupta

Blockchain Developer | Solidity Enthusiast

License

MIT License
