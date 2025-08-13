// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CertificateRegistry {
    address public owner;

    struct Certificate {
        uint256 certId;
        string studentName;
        string courseName;
        string certHash; // SHA256 or keccak256 hash of the certificate file
        uint256 issueDate;
        bool isValid;
    }

    mapping(uint256 => Certificate) public certificates;

    event CertificateIssued(uint256 certId, string studentName, string courseName, string certHash);
    event CertificateRevoked(uint256 certId);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function issueCertificate(
        uint256 _certId,
        string memory _studentName,
        string memory _courseName,
        string memory _certHash
    ) public onlyOwner {
        require(certificates[_certId].certId == 0, "Certificate ID already exists");

        certificates[_certId] = Certificate(
            _certId,
            _studentName,
            _courseName,
            _certHash,
            block.timestamp,
            true
        );

        emit CertificateIssued(_certId, _studentName, _courseName, _certHash);
    }

    function revokeCertificate(uint256 _certId) public onlyOwner {
        require(certificates[_certId].isValid, "Certificate already revoked or does not exist");

        certificates[_certId].isValid = false;
        emit CertificateRevoked(_certId);
    }

    function verifyCertificate(uint256 _certId, string memory _certHash) public view returns (bool) {
        Certificate memory cert = certificates[_certId];
        return (cert.isValid && keccak256(abi.encodePacked(cert.certHash)) == keccak256(abi.encodePacked(_certHash)));
    }
}
