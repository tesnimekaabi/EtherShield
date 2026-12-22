// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

contract SecureSignature is EIP712 {
    bytes32 private constant CLAIM_TYPEHASH =
        keccak256("Claim(address user,uint256 amount,uint256 nonce,uint256 deadline)");

    address public immutable signer;
    mapping(address => uint256) public nonces;

    constructor() EIP712("EtherShield", "1") {
        signer = msg.sender;
    }

    function hashClaim(address user, uint256 amount, uint256 nonce, uint256 deadline) public view returns (bytes32) {
        return _hashTypedDataV4(keccak256(abi.encode(CLAIM_TYPEHASH, user, amount, nonce, deadline)));
    }

    function claim(uint256 amount, uint256 deadline, bytes calldata signature) external {
        require(block.timestamp <= deadline, "Signature expired");
        bytes32 digest = hashClaim(msg.sender, amount, nonces[msg.sender]++, deadline);
        require(ECDSA.recover(digest, signature) == signer, "Invalid signature");
        (bool success,) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
    }

    receive() external payable {}
}
