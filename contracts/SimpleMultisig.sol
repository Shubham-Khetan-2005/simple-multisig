// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SimpleMultisig {
    event SubmitTransaction(uint256 indexed txId, address indexed to, uint256 value, bytes data);
    event ApproveTransaction(address indexed owner, uint256 indexed txId);
    event ExecuteTransaction(uint256 indexed txId);

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 numApprovals;
    }

    address[] public owners;
    uint256 public threshold;
    mapping(uint256 => Transaction) public transactions;
    mapping(uint256 => mapping(address => bool)) public approved;
    uint256 public txCount;

    constructor(address[] memory _owners, uint256 _threshold) {
        owners = _owners;
        threshold = _threshold;
    }

    modifier onlyOwner() {
        bool isOwner = false;
        for (uint i=0; i<owners.length; i++) {
            if (owners[i] == msg.sender) {
                isOwner = true;
                break;
            }
        }
        require(isOwner, "Not an owner");
        _;
    }

    function submitTransaction(address to, uint256 value, bytes memory data) public onlyOwner returns (uint256) {
        uint256 txId = txCount;
        transactions[txId] = Transaction({
            to: to,
            value: value,
            data: data,
            executed: false,
            numApprovals: 0
        });
        txCount++;
        emit SubmitTransaction(txId, to, value, data); // ✅ This is critical
        return txId;
    }

    function approveTransaction(uint256 txId) public onlyOwner {
        Transaction storage txn = transactions[txId];
        require(!txn.executed, "Already executed");
        require(!approved[txId][msg.sender], "Already approved");

        approved[txId][msg.sender] = true;
        txn.numApprovals++;
        emit ApproveTransaction(msg.sender, txId);
    }

    function executeTransaction(uint256 txId) public onlyOwner {
        Transaction storage txn = transactions[txId];
        require(!txn.executed, "Already executed");
        require(txn.numApprovals >= threshold, "Not enough approvals");

        txn.executed = true;

        (bool success, ) = txn.to.call{value: txn.value}(txn.data);
        require(success, "Execution failed");

        emit ExecuteTransaction(txId);
    }

    receive() external payable {}
}
