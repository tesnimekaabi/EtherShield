// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureSignature.sol";

contract SecureSignatureTest is Test {
    SecureSignature secure;
    uint256 key = 0xA11CE;
    address alice = makeAddr("alice");

    function setUp() public {
        vm.prank(vm.addr(key));
        secure = new SecureSignature();
        vm.deal(address(secure), 10 ether);
    }

    function _sign(uint256 deadline) internal view returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, secure.hashClaim(alice, 1 ether, 0, deadline));
        return abi.encodePacked(r, s, v);
    }

    function testReplayAttackBlocked() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _sign(deadline);
        vm.startPrank(alice);
        secure.claim(1 ether, deadline, sig);
        vm.expectRevert(bytes("Invalid signature"));
        secure.claim(1 ether, deadline, sig);
        vm.stopPrank();
        assertEq(alice.balance, 1 ether);
    }

    function testExpiredSignatureRejected() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _sign(deadline);
        vm.warp(deadline + 1);
        vm.expectRevert(bytes("Signature expired"));
        vm.prank(alice);
        secure.claim(1 ether, deadline, sig);
    }
}
