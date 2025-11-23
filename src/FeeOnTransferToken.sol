// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
// import {ERC20} from "@openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {console} from "forge-std/console.sol";

contract FeeOnTransferToken is ERC20 {
    address public feeRecipient;
    uint256 public feePercent; // e.g., 1 means 1%

    constructor(uint256 initialSupply) ERC20("FeeToken", "FEE") {
        _mint(msg.sender, initialSupply);
        feeRecipient = msg.sender;
        feePercent = 100; // 0.01%
    }

    function setFee(uint256 _percent) external {
        feePercent = _percent;
    }

    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        // Simulate fee on transfer tokena and charges 0.01%
        uint256 fee = amount * feePercent / 1000000;
        uint256 netAmount = amount - fee;
        super.transferFrom(from, to, netAmount); // Receiver gets less
        if (fee > 0) {
            super.transferFrom(from, feeRecipient, fee); // Fee goes to feeRecipient
        }
        return true;
    }
}
