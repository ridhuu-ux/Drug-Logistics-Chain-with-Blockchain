// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DrugSupplyChain {

    enum Role { None, Manufacturer, Supplier, Distributor, Pharmacy, Consumer }

    struct Drug {
        uint id;
        string name;
        string manufacturer;
        string expiryDate;
        address currentOwner;
        string status;
    }

    mapping(address => Role) public roles;
    mapping(uint => Drug) public drugs;
    uint public drugCount;

    event RoleAssigned(address user, Role role);
    event DrugRegistered(uint id, address owner);
    event DrugMoved(uint id, string status, address newOwner);

    // Assign roles (run once per account)
    function assignRole(address _user, Role _role) public {
        roles[_user] = _role;
        emit RoleAssigned(_user, _role);
    }

    // Manufacturer only
    function registerDrug(
        string memory _name,
        string memory _manufacturer,
        string memory _expiryDate
    ) public {
        require(roles[msg.sender] == Role.Manufacturer, "Only Manufacturer allowed");

        drugCount++;

        drugs[drugCount] = Drug(
            drugCount,
            _name,
            _manufacturer,
            _expiryDate,
            msg.sender,
            "Manufactured"
        );

        emit DrugRegistered(drugCount, msg.sender);
    }

    // Move drug across supply chain
    function moveDrug(
        uint _id,
        string memory _status,
        address _newOwner
    ) public {
        require(msg.sender == drugs[_id].currentOwner, "Not current owner");

        drugs[_id].status = _status;
        drugs[_id].currentOwner = _newOwner;

        emit DrugMoved(_id, _status, _newOwner);
    }

    // Consumer or anyone can verify
    function verifyDrug(uint _id) public view returns (
        string memory name,
        string memory manufacturer,
        string memory expiryDate,
        string memory status,
        address owner
    ) {
        Drug memory d = drugs[_id];
        return (d.name, d.manufacturer, d.expiryDate, d.status, d.currentOwner);
    }
}
