// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/FeeOnTransferToken.sol";
import "../src/VulnerableStaker.sol";

contract StakingFeePoC is Test {
    FeeOnTransferToken feeToken;
    VulnerableStaker staker;
    address alice = address(1);

    // Set up initial test state: mint tokens, deploy contracts, approve staking contract.
    function setUp() public {
        feeToken = new FeeOnTransferToken(100000e18);
        staker = new VulnerableStaker(address(feeToken));
        // Alice gets 100,000 tokens for staking.
        feeToken.transfer(alice, 100000e18);
        // Alice approves max amount for staking contract.
        vm.prank(alice);
        feeToken.approve(address(staker), type(uint256).max);
    }

    function testFeeOnTransferBreaksStaker() public {
        // Simulate Alice interacting with staking contract.
        vm.prank(alice);
        // Alice stakes 100 tokens. Fee-on-transfer token deducts a fee.
        staker.stake(100e18);

        // Retrieve actual balance of tokens received by staking contract.
        uint256 contractBal = feeToken.balanceOf(address(staker));
        // Retrieve the recorded staked amount in the contract's mapping for Alice.
        uint256 userStake = staker.stakedAmount(alice);

        // Log actual and recorded values for review.
        emit log_named_uint("VulnerableStaker contract token balance", contractBal);
        emit log_named_uint("stakedAmount mapping for Alice", userStake);

        // Assert: the real token balance of the contract is less than the accounting (mapping) value,
        // showing unsafe accounting due to assuming amount received equals amount staked.
        assertLt(contractBal, userStake, "Overstated stakedAmount due to fee-on-transfer!");
    }
}
