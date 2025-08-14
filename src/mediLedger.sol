// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * hospital management system
             simple worflow 
 1. patient registers, every patient has a unique id
 2. hospital register, every hospital has a unique id
 3. hospital can make requests for patients previous medical history
 4. patients can approve or deny requests
 5. hospital can update patient records
 6. patients can view their records
 7. hospital can view patient records
 8. records can be stored on IPFS or any other decentralized storage
 */
contract mediLedger{
    // structs to hold patient and hospital information
    struct Patient {
        string uuid;
        string name;
        address patientAddress;
        string[] medicalHistoryHashes; // IPFS CIDs (encrypted payloads)
    }

    struct Hospital {
        string uuid; 
        string name;
        address hospitalAddress;
    }

    uint256 public immutable accessRequestLimit; // Limit for access requests per hospital
    uint256 public immutable subscriptionFee; // Subscription fee for hospitals

    // ID -> entity mapping
    mapping(string => Patient) public patients;
    mapping(string => Hospital) public hospitals;

   // Fast lookups (O(1)) — address -> ID
    mapping(address => string) public patientIdOf;
    mapping(address => string) public hospitalIdOf;
    
    mapping(string => mapping(string => bool)) public hospitalPatientAccess; // hospitalId => patientId => access granted
    mapping(string => uint256) public hospitalAccessRequests; // hospitalId => number of access requests
    mapping(address => uint256) public hospitalBalances; // hospital address => balance


    event PatientRegistered(string patientId);
    event HospitalRegistered(string hospitalId);
    event PatientRecordAdded(string indexed patientId, string indexed hospitalId, string ipfsHash, uint256 indexed timestamp);
    event AccessRequested(string indexed hospitalId, string indexed patientId, uint256 indexed timestamp);
    event AccessGranted(string indexed hospitalId, string indexed patientId, uint256 indexed timestamp);
    event AccessRevoked(string indexed hospitalId, string indexed patientId, uint256 indexed timestamp);

    constructor(uint256 _accessRequestLimit, uint256 _subscriptionFee) {
        // Initialize the contract with some default values if needed
        accessRequestLimit = _accessRequestLimit;
        subscriptionFee = _subscriptionFee;
    }
    
    function registerPatient(string memory _name, string memory uuid) public {
        require(bytes(uuid).length > 0, "UUID cannot be empty");
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(patients[uuid].patientAddress == address(0), "Patient already registered");
        require(bytes(patientIdOf[msg.sender]).length == 0, "Patient already registered with this address");
        
        patients[uuid] = Patient({
            uuid: uuid,
            name: _name,
            patientAddress: msg.sender,
            medicalHistoryHashes: new string[](0) // Initialize with empty array
        });
        patientIdOf[msg.sender] = uuid;
        emit PatientRegistered(uuid);
    }

    function registerHospital(string memory uuid, string memory _hospitalName) external {
        require(bytes(uuid).length > 0, "UUID empty");
        require(bytes(_hospitalName).length > 0, "Name empty");
        require(hospitals[uuid].hospitalAddress == address(0), "Hospital UUID exists");
        require(bytes(hospitalIdOf[msg.sender]).length == 0, "Address already hospital");

        hospitals[uuid] = Hospital({
            uuid: uuid,
            name: _hospitalName,
            hospitalAddress: msg.sender
        });
        hospitalIdOf[msg.sender] = uuid;

        emit HospitalRegistered(uuid);
    }    

    // -------- Write: Append records (Hospitals only, with access) --------

    /// Hospital appends a new IPFS CID to the patient's record history
    function addRecord(string memory patientId, string memory ipfsHash) public {
        require(bytes(ipfsHash).length > 0, "Invalid IPFS hash");
        require(verifyPatient(patientId), "Patient not found");

        string memory hospitalId = hospitalIdOf[msg.sender];
        require(hospitals[hospitalId].hospitalAddress == msg.sender, "Doctor does not exist");
        require(hospitalPatientAccess[hospitalId][patientId], "Access not granted");

        patients[patientId].medicalHistoryHashes.push(ipfsHash);
        emit PatientRecordAdded(patientId, hospitalId, ipfsHash, block.timestamp);
    }

     /// Returns all CIDs for a patient (patient or authorized hospital)
    function getRecords(string memory patientId) external view returns (string[] memory) {
        address patientAddr = patients[patientId].patientAddress;
        require(patientAddr != address(0), "Patient not found");

        if (msg.sender == patientAddr) {
            return patients[patientId].medicalHistoryHashes;
        }

        string memory hospitalId = hospitalIdOf[msg.sender];
        require(bytes(hospitalId).length > 0, "Hospital not registered");
        require(hospitalPatientAccess[hospitalId][patientId], "Not authorized");

        return patients[patientId].medicalHistoryHashes;
    }

   function requestAccess(string memory patientId) external payable {
        string memory hospitalId = hospitalIdOf[msg.sender];
        require(bytes(hospitalId).length > 0, "Hospital not registered");
        require(patients[patientId].patientAddress != address(0), "Patient not found");

        // If hospital has reached limit, require payment for subscription
        if (hospitalAccessRequests[hospitalId] >= accessRequestLimit) {
            require(msg.value >= subscriptionFee, "Subscription fee required");
            hospitalBalances[msg.sender] += msg.value;
            hospitalAccessRequests[hospitalId] = 0; // reset counter after subscription
        }

        hospitalAccessRequests[hospitalId] += 1; // count this request

        emit AccessRequested(hospitalId, patientId, block.timestamp);
    }


    // Patients can grant or revoke access to their records for hospitals
    function grantAccess(string memory hospitalId, string memory patientId) public {
        require(patients[patientId].patientAddress == msg.sender, "Only patient can grant access");
        require(hospitals[hospitalId].hospitalAddress != address(0), "Doctor not found");

        hospitalPatientAccess[hospitalId][patientId] = true;
        emit AccessGranted(hospitalId, patientId, block.timestamp);
    }

    function revokeAccess(string memory hospitalId, string memory patientId) public {
        require(patients[patientId].patientAddress == msg.sender, "Only patient can revoke access");
        require(hospitals[hospitalId].hospitalAddress != address(0), "Doctor not found");

        hospitalPatientAccess[hospitalId][patientId] = false;
        emit AccessRevoked(hospitalId, patientId, block.timestamp);
    }


    // getter functions to retrieve hospital and patient IDs

    function verifyPatient(string memory patientId) public view returns (bool) {
        return patients[patientId].patientAddress != address(0);
    }

    function verifyHospital(string memory hospitalId) public view returns (bool) {
        return hospitals[hospitalId].hospitalAddress != address(0);
    }


}