// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureVault.sol";

contract VaultHandler is Test {
    SecureVault vault;
    uint256 public totalDeposited;
    uint256 public totalWithdrawn;

    constructor(SecureVault _vault) {
        vault = _vault;
    }

    function deposit(uint256 amount) public {
        amount = bound(amount, 1, 10 ether);
        vm.deal(address(this), amount);
        vault.deposit{value: amount}();
        totalDeposited += amount;
    }

    function withdraw() public {
        uint256 amount = vault.balances(address(this));
        if (amount == 0) return;
        vault.withdraw();
        totalWithdrawn += amount;
    }

    receive() external payable {}
}

contract InvariantTesting is Test {
    SecureVault vault;
    VaultHandler handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));
    }

    function invariant_solvency() public view {
        assertEq(address(vault).balance, handler.totalDeposited() - handler.totalWithdrawn());
    }
}
