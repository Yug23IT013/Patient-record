// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PatientRecord {
    address public admin;
    mapping(address => bool) public doctors;

    struct PatientData {
        string patient_id;
        string name;
        string diagnosis;
        string treatment;
        string doctor_id;
        uint256 timestamp;
        bytes32 recordHash;
    }

    mapping(string => PatientData) private records;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }

    modifier onlyDoctorOrAdmin() {
        require(msg.sender == admin || doctors[msg.sender], "Not authorized");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function addDoctor(address _doctor) external onlyAdmin {
        doctors[_doctor] = true;
    }

    function removeDoctor(address _doctor) external onlyAdmin {
        doctors[_doctor] = false;
    }

    function addRecord(
        string memory _patient_id,
        string memory _name,
        string memory _diagnosis,
        string memory _treatment,
        string memory _doctor_id
    ) external onlyDoctorOrAdmin {
        require(bytes(records[_patient_id].patient_id).length == 0, "Record exists");
        uint256 time = block.timestamp;
        bytes32 hash = keccak256(abi.encodePacked(_patient_id, _name, _diagnosis, _treatment, _doctor_id, time));
        records[_patient_id] = PatientData(_patient_id, _name, _diagnosis, _treatment, _doctor_id, time, hash);
    }

    function viewRecord(string memory _patient_id) external view onlyDoctorOrAdmin returns (
        string memory, string memory, string memory, string memory, string memory, uint256, bytes32
    ) {
        PatientData memory rec = records[_patient_id];
        require(bytes(rec.patient_id).length != 0, "No record");
        return (
            rec.patient_id,
            rec.name,
            rec.diagnosis,
            rec.treatment,
            rec.doctor_id,
            rec.timestamp,
            rec.recordHash
        );
    }

    function verifyRecordHash(string memory _patient_id, bytes32 hash) external view returns (bool) {
        return records[_patient_id].recordHash == hash;
    }
}
