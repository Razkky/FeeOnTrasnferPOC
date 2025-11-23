// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {SafeERC20, IERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract VulnerableStaker {
    using SafeERC20 for IERC20;
    IERC20 public token;
    mapping(address => uint256) public stakedAmount;

    constructor(address _token) {
        token = IERC20(_token);
    }

    function stake(uint256 amount) external {
        require(amount > 0, "ZeroStakeAmount");
        token.safeTransferFrom(msg.sender, address(this), amount);
        stakedAmount[msg.sender] += amount; // UNSAFE: assumes exact amount received
    }
}
