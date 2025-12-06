// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface ISanctionsOracle {
    function isSanctioned(address addr) external view returns (bool);
}

interface IIntentFiKYC {
    function isVerified(address user) external view returns (bool);
    function isRestrictedForAUSD(address user) external view returns (bool);
    function isUSPerson(address user) external view returns (bool);
}

interface IEigenDA {
    function store(bytes memory data) external returns (bytes32);
}

contract IntentVault is ReentrancyGuard, Ownable {
    using SafeERC20 for IERC20;

    // === Constants & Immutables ===
    uint256 public constant MAX_DEPOSIT = 100_000e6; // 100K USDC
    IERC20 public immutable usdc;

    // Mainnet Chainalysis — works on Sepolia too (returns false)
    ISanctionsOracle public constant SANCTIONS =
        ISanctionsOracle(0x40C57923924B5c5c5455c48D93317139ADDaC8fb);

    // Real EigenDA on Mantle Sepolia & Mainnet
    IEigenDA public constant EIGENDA =
        IEigenDA(0x5613d7cA2D5E23E2382e9c797e36898D6Feb0a08);

    IIntentFiKYC public kycSBT; // Set after deployment

    // EIP-712 Domain Separator
    bytes32 public immutable DOMAIN_SEPARATOR;
    bytes32 public constant INTENT_TYPEHASH = keccak256(
        "Intent(uint256 amount,string intent,address[] vaults,uint256[] weights,uint256 deadline)"
    );

    // === State ===
    mapping(address => uint256) public balances;
    mapping(address => uint256) public nonces;

    // Protocol addresses (set by owner)
    address public agoraAUSD;
    address public ondoUSDY;

    // === Events ===
    event Deposited(address indexed user, uint256 amount, string intent);
    event AllocationExecuted(address indexed user, bytes32 indexed blobHash, string intent);
    event Withdrawn(address indexed user, uint256 amount);
    event ProtocolAddressUpdated(string indexed protocol, address addr);

    // === Errors ===
    error ZeroAmount();
    error ExceedsLimit();
    error Sanctioned();
    error NotVerified();
    error JurisdictionRestricted();
    error InvalidSignature();
    error InsufficientBalance();
    error DeadlineExpired();

    constructor(address _usdc) Ownable(msg.sender) {
        usdc = IERC20(_usdc);

        // EIP-712 Domain Separator
        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256(bytes("Intent.fi")),
                keccak256(bytes("1")),
                block.chainid,
                address(this)
            )
        );
    }

    function setKYCSBT(address _kyc) external onlyOwner {
        kycSBT = IIntentFiKYC(_kyc);
    }

    function setProtocolAddress(string calldata protocol, address addr) external onlyOwner {
        if (keccak256(bytes(protocol)) == keccak256(bytes("AUSD"))) {
            agoraAUSD = addr;
        } else if (keccak256(bytes(protocol)) == keccak256(bytes("USDY"))) {
            ondoUSDY = addr;
        }
        emit ProtocolAddressUpdated(protocol, addr);
    }

    /// @notice Main function — this is your "Tell us what you want" entry point
    function depositWithIntent(
        uint256 amount,
        string calldata naturalLanguageIntent,
        address[] calldata vaults,
        uint256[] calldata weights, // basis points
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        if (amount > MAX_DEPOSIT) revert ExceedsLimit();
        if (block.timestamp > deadline) revert DeadlineExpired();
        if (SANCTIONS.isSanctioned(msg.sender)) revert Sanctioned();
        if (address(kycSBT) != address(0) && !kycSBT.isVerified(msg.sender)) revert NotVerified();

        // === RWA-specific jurisdiction checks ===
        if (address(kycSBT) != address(0)) {
            for (uint i = 0; i < vaults.length; i++) {
                if (_isAUSD(vaults[i]) && kycSBT.isRestrictedForAUSD(msg.sender))
                    revert JurisdictionRestricted();
                if (_isUSDY(vaults[i]) && kycSBT.isUSPerson(msg.sender))
                    revert JurisdictionRestricted();
            }
        }

        // === EIP-712 signature verification ===
        bytes32 structHash = keccak256(abi.encode(
            INTENT_TYPEHASH,
            amount,
            keccak256(bytes(naturalLanguageIntent)),
            keccak256(abi.encodePacked(vaults)),
            keccak256(abi.encodePacked(weights)),
            deadline
        ));

        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR, structHash));
        address signer = ecrecover(digest, v, r, s);

        if (signer != msg.sender || signer == address(0)) revert InvalidSignature();

        // === Execute ===
        usdc.safeTransferFrom(msg.sender, address(this), amount);
        balances[msg.sender] += amount;
        nonces[msg.sender]++;

        // === Immutable AI audit trail on EigenDA ===
        bytes32 blobHash = EIGENDA.store(abi.encode(
            block.timestamp,
            msg.sender,
            naturalLanguageIntent,
            vaults,
            weights
        ));

        emit Deposited(msg.sender, amount, naturalLanguageIntent);
        emit AllocationExecuted(msg.sender, blobHash, naturalLanguageIntent);

        // TODO: Call adapters to actually allocate (mETH.stake(), etc.)
        // For demo: just hold USDC + show blobHash
    }

    function withdraw(uint256 amount) external nonReentrant {
        if (amount == 0 || balances[msg.sender] < amount) revert InsufficientBalance();
        balances[msg.sender] -= amount;
        usdc.safeTransfer(msg.sender, amount);
        emit Withdrawn(msg.sender, amount);
    }

    function emergencyWithdraw() external nonReentrant {
        uint256 amount = balances[msg.sender];
        if (amount == 0) revert ZeroAmount();
        balances[msg.sender] = 0;
        usdc.safeTransfer(msg.sender, amount);
        emit Withdrawn(msg.sender, amount);
    }

    // Helpers — check against configured protocol addresses
    function _isAUSD(address vault) internal view returns (bool) {
        return vault == agoraAUSD;
    }

    function _isUSDY(address vault) internal view returns (bool) {
        return vault == ondoUSDY;
    }
}
