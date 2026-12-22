// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

// Le changement de proprietaire passe par transferOwnership (protege par onlyOwner)
contract SecureBank is Ownable {
    constructor() Ownable(msg.sender) {}
}
