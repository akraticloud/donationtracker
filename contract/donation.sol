// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CharityDonationTracker {

    address public owner;
    
    struct Donation {
        uint256 amount;
        address donor;
        uint256 timestamp;
    }
    
    Donation[] public donations;
    mapping(address => uint256) public donorBalances;

    // Event to log donations
    event DonationReceived(address indexed donor, uint256 amount, uint256 timestamp);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can call this function");
        _;
    }

    modifier validAmount(uint256 _amount) {
        require(_amount > 0, "Donation amount must be greater than 0");
        _;
    }

    // Constructor to initialize the contract owner
    constructor() {
        owner = msg.sender;
    }

    // Function to donate to the charity
    function donate() public payable validAmount(msg.value) {
        donations.push(Donation({
            amount: msg.value,
            donor: msg.sender,
            timestamp: block.timestamp
        }));
        donorBalances[msg.sender] += msg.value;

        emit DonationReceived(msg.sender, msg.value, block.timestamp);
    }

    // Function to view total donations received
    function getTotalDonations() public view returns (uint256) {
        uint256 total = 0;
        for (uint i = 0; i < donations.length; i++) {
            total += donations[i].amount;
        }
        return total;
    }

    // Function to withdraw charity funds (only by the owner)
    function withdrawFunds(uint256 _amount) public onlyOwner {
        require(address(this).balance >= _amount, "Insufficient balance");
        payable(owner).transfer(_amount);
    }

    // Function to view the total donations by a specific donor
    function getDonationsByDonor(address _donor) public view returns (uint256) {
        return donorBalances[_donor];
    }

    // Fallback function in case of direct Ether transfer to contract
    receive() external payable {
        donate();
    }
}
