// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract HostelComplaintSystem {

    // Warden Address (Aditi)
    address public warden = 0x60D71d2A566E29fC5E1Cf0Bb446c102a27090ED2;

    uint256 public nextComplaintId = 1;

    enum Status { Pending, InProgress, Resolved, Closed }

    struct Complaint {
        uint256 complaintId;
        string studentName;
        string roomNumber;
        string description;
        address studentWallet;
        Status status;
        address assignedStaff;
        uint256 createdAt;
        uint256 resolvedAt;
    }

    Complaint[] public complaints;

    mapping(address => bool) public maintenanceStaff;

    event ComplaintRegistered(uint256 complaintId, string studentName, string roomNumber, address indexed studentWallet, uint256 createdAt);
    event StaffAssigned(uint256 complaintId, address indexed staff);
    event StatusUpdated(uint256 complaintId, Status newStatus);
    event ComplaintClosed(uint256 complaintId, address indexed studentWallet, uint256 closedAt);

    modifier onlyWarden() {
        require(msg.sender == warden, "Only warden allowed");
        _;
    }

    modifier onlyAssignedStaff(uint256 _complaintId) {
        Complaint storage c = complaints[_complaintId - 1];
        require(msg.sender == c.assignedStaff, "Not assigned staff");
        _;
    }

    modifier onlyStudent(uint256 _complaintId) {
        Complaint storage c = complaints[_complaintId - 1];
        require(msg.sender == c.studentWallet, "Only student allowed");
        _;
    }

    constructor() {
        maintenanceStaff[0xDC09c7aF0721F42b5eA5363d19f07A10d4b81dd6] = true; // Bhanu
        maintenanceStaff[0x03aeABDA710dc3BA5f343726160Aea8D74bcDa2d] = true; // Muskan
    }

    function registerComplaint(string memory _studentName, string memory _roomNumber, string memory _description) external {
        complaints.push(
            Complaint(
                nextComplaintId,
                _studentName,
                _roomNumber,
                _description,
                msg.sender,
                Status.Pending,
                address(0),
                block.timestamp,
                0
            )
        );
        emit ComplaintRegistered(nextComplaintId, _studentName, _roomNumber, msg.sender, block.timestamp);
        nextComplaintId++;
    }

    function addMaintenanceStaff(address _staff) external onlyWarden {
        maintenanceStaff[_staff] = true;
    }

    function assignStaff(uint256 _id, address _staff) external onlyWarden {
        require(maintenanceStaff[_staff], "Not a registered staff");
        Complaint storage c = complaints[_id - 1];
        c.assignedStaff = _staff;
        c.status = Status.InProgress;
        emit StaffAssigned(_id, _staff);
        emit StatusUpdated(_id, Status.InProgress);
    }

    function markResolved(uint256 _id) external onlyAssignedStaff(_id) {
        Complaint storage c = complaints[_id - 1];
        require(c.status == Status.InProgress, "Not in progress");
        c.status = Status.Resolved;
        emit StatusUpdated(_id, Status.Resolved);
    }

    function confirmAndClose(uint256 _id) external onlyStudent(_id) {
        Complaint storage c = complaints[_id - 1];
        require(c.status == Status.Resolved, "Not resolved yet");
        c.status = Status.Closed;
        c.resolvedAt = block.timestamp;
        emit ComplaintClosed(_id, msg.sender, block.timestamp);
        emit StatusUpdated(_id, Status.Closed);
    }

    function getAllComplaints() external view returns (Complaint[] memory) {
        return complaints;
    }
}
