// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/contracts/access/Ownable.sol";

contract HappyToken is ERC20, Ownable {
    constructor() ERC20("HappyToken", "HT") Ownable(msg.sender) {}

    function mint(address _to, uint256 amount) public onlyOwner {
        _mint(_to, amount);
    }
}
