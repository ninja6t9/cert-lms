pragma solidity ^0.8.19;

contract CertificateManager {
    struct Certificate {
        bytes32 certHash;      
        address studentWallet;  
        string courseId;        
        string courseName;      
        uint256 issueDate;  
        address issuer;         
        bool isRevoked;         
    }

    mapping(bytes32 => Certificate) public certificates;  
    address public admin;                                 

    event CertificateIssued(bytes32 indexed certHash, address indexed student, string courseId);
    event CertificateRevoked(bytes32 indexed certHash, address indexed issuer);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    
    function issueCertificate(
        bytes32 _certHash,
        address _studentWallet,
        string memory _courseId,
        string memory _courseName
    ) public onlyAdmin returns (bool) {
        require(certificates[_certHash].certHash == bytes32(0), "Certificate already exists");
        
        certificates[_certHash] = Certificate({
            certHash: _certHash,
            studentWallet: _studentWallet,
            courseId: _courseId,
            courseName: _courseName,
            issueDate: block.timestamp,
            issuer: msg.sender,
            isRevoked: false
        });

        emit CertificateIssued(_certHash, _studentWallet, _courseId);
        return true;
    }

    
    function verifyCertificate(bytes32 _certHash) public view returns (
        bool valid,
        address studentWallet,
        string memory courseId,
        string memory courseName,
        uint256 issueDate,
        address issuer,
        bool isRevoked
    ) {
        Certificate memory cert = certificates[_certHash];
        if (cert.certHash == bytes32(0)) {
            return (false, address(0), "", "", 0, address(0), false);
        }
        return (
            !cert.isRevoked,
            cert.studentWallet,
            cert.courseId,
            cert.courseName,
            cert.issueDate,
            cert.issuer,
            cert.isRevoked
        );
    }

    
    function revokeCertificate(bytes32 _certHash) public onlyAdmin {
        require(certificates[_certHash].certHash != bytes32(0), "Certificate does not exist");
        certificates[_certHash].isRevoked = true;
        emit CertificateRevoked(_certHash, msg.sender);
    }

    function getAllCertificates() public view returns (bytes32[] memory) {
        // Note: In production, use events or off-chain indexing for pagination
        // This is a simplified version; extend with events for full list
        bytes32[] memory hashes = new bytes32[](0);  // Placeholder; use event logs in frontend
        return hashes;
    }

    
    function transferAdmin(address _newAdmin) public onlyAdmin {
        admin = _newAdmin;
    }
}