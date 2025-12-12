// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {ChainWatchCustomERC20} from "../src/ChainWatchCustomERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract ChainWatchCustomERC20Test is Test {
    // Contract instance
    ChainWatchCustomERC20 public token;

    // Test accounts
    address public OWNER;
    address public ALICE = vm.addr(1); // Non-owner
    address public BOB = vm.addr(2);
    
    // FIX: Define the custom error interface that OpenZeppelin's Ownable contract uses
    error OwnableUnauthorizedAccount(address account); 

    // Initial setup before each test
    function setUp() public {
        // Sets the test contract address as the owner for simplicity
        OWNER = address(this); 
        
        // Deploy the contract, passing the OWNER's address to the constructor
        token = new ChainWatchCustomERC20(OWNER);
    }

    // --- TEST 1: Deployment and Metadata Checks ---
    function testDeployment() public {
        assertEq(token.name(), "Chain Watch Custom Token", "Token name should be correct.");
        assertEq(token.symbol(), "CW-ERC20", "Token symbol should be correct.");
        assertEq(token.decimals(), 18, "Token decimals should be 18.");
        assertEq(token.owner(), OWNER, "The deployer should be the owner.");
    }

    // --- TEST 2: Only Owner Can Mint (Security Check) ---
    function testMint_RevertsIfNotOwner() public {
        uint256 amount = 100 * 10 ** 18;

        // Alice (non-owner) attempts to mint tokens to herself.
        vm.prank(ALICE);
        
        // FIX: Expect the transaction to revert with the custom error selector 
        // provided by OpenZeppelin's Ownable contract, encoding the non-owner's address (ALICE).
        vm.expectRevert(abi.encodeWithSelector(
            OwnableUnauthorizedAccount.selector, 
            ALICE
        ));
        
        token.mint(ALICE, amount);
    }

    // --- TEST 3: Owner Successfully Mints ---
    function testMint_Success() public {
        uint256 amount = 50 * 10 ** 18; // 50 tokens
        
        // Initial state check
        assertEq(token.totalSupply(), 0, "Initial supply should be zero.");
        assertEq(token.balanceOf(BOB), 0, "Initial Bob balance should be zero.");
        
        // Owner calls mint
        vm.prank(OWNER);
        token.mint(BOB, amount);
        
        // Final state checks
        assertEq(token.totalSupply(), amount, "Total supply should match minted amount.");
        assertEq(token.balanceOf(BOB), amount, "Bob's balance should match minted amount.");
    }

    // --- TEST 4: Standard ERC20 Transfer Functionality ---
    function testTransfer() public {
        uint256 initialMint = 100 * 10 ** 18;
        uint256 transferAmount = 10 * 10 ** 18;

        // 1. Owner mints initial supply to themselves
        vm.prank(OWNER);
        token.mint(OWNER, initialMint);
        
        // 2. Owner transfers tokens to Alice
        vm.prank(OWNER);
        token.transfer(ALICE, transferAmount);
        
        // Final state checks
        assertEq(token.balanceOf(OWNER), initialMint - transferAmount, "Owner balance reduced.");
        assertEq(token.balanceOf(ALICE), transferAmount, "Alice balance increased.");
    }
}
