// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleVault
/// @notice Minimal ETH yield vault. Users deposit, accrue a balance, and
///         withdraw subject to a configurable withdrawal fee. Single-owner
///         governance, pausable in emergencies.
contract SimpleVault {
    address public immutable owner;

    mapping(address => uint256) public balances;
    uint256 public totalDeposited;

    uint256 public withdrawalFeeBips;          // basis points (e.g., 50 = 0.50%)
    uint256 public constant MAX_FEE_BIPS = 1000; // hard cap: 10%

    bool public paused;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount, uint256 fee);
    event FeeUpdated(uint256 newFeeBips);
    event PausedSet(bool paused);

    error NotOwner();
    error WhenPaused();
    error InsufficientBalance();
    error TransferFailed();
    error FeeTooHigh();
    error ZeroAmount();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert WhenPaused();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Deposit ETH into the vault.
    function deposit() external payable whenNotPaused {
        if (msg.value == 0) revert ZeroAmount();

        balances[msg.sender] += msg.value;
        totalDeposited += msg.value;

        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Withdraw `amount` of your balance, minus the withdrawal fee.
    /// @dev Follows checks-effects-interactions: balance is decremented BEFORE
    ///      the external call, eliminating any reentrancy surface.
    function withdraw(uint256 amount) external whenNotPaused {
        if (amount == 0) revert ZeroAmount();
        if (balances[msg.sender] < amount) revert InsufficientBalance();

        uint256 fee = (amount * withdrawalFeeBips) / 10_000;
        uint256 payout = amount - fee;

        // Effects (before any external call)
        balances[msg.sender] -= amount;
        totalDeposited -= amount;

        // Interaction
        (bool ok,) = msg.sender.call{value: payout}("");
        if (!ok) revert TransferFailed();

        emit Withdraw(msg.sender, payout, fee);
    }

    /// @notice Owner sets the withdrawal fee, capped at MAX_FEE_BIPS.
    function setFee(uint256 newFeeBips) external onlyOwner {
        if (newFeeBips > MAX_FEE_BIPS) revert FeeTooHigh();
        withdrawalFeeBips = newFeeBips;
        emit FeeUpdated(newFeeBips);
    }

    /// @notice Owner pauses deposits and withdrawals.
    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit PausedSet(_paused);
    }

    /// @notice Total ETH held by the vault. Equal to `totalDeposited` minus
    ///         any accumulated fees not yet withdrawn by the owner.
    function vaultBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
