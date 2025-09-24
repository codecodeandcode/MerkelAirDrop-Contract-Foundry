// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {HappyToken} from "../src/HappyToken.sol";
import {MerkleAirDrop} from "../src/MerkleAirDrop.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/contracts/token/ERC20/utils/SafeERC20.sol";

contract Deploy is Script {
    bytes32 private merkelRoot = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    uint256 public AMOUNT_TO_SEND = 25 * 4e18;
    uint256 public AMOUNT_TO_CLAIM = 25 * 1e18;

    function run() public returns (HappyToken hpt, MerkleAirDrop airdrop) {
        vm.startBroadcast();
        hpt = new HappyToken();
        airdrop = new MerkleAirDrop(merkelRoot, IERC20(address(hpt)));
        hpt.mint(hpt.owner(), AMOUNT_TO_SEND);
        hpt.transfer(address(airdrop), AMOUNT_TO_SEND);
        vm.stopBroadcast();
    }
}
