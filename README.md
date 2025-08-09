
# Lossless Bidding

Lossless Bidding is a smart contract project built with Foundry for secure, transparent, and fair bidding processes on the Ethereum blockchain. This repository demonstrates a lossless auction mechanism, ensuring that participants can bid without risk of losing their funds due to malicious contract behavior or errors.

## Features
- **Lossless Auction Mechanism:** Bidders can participate in auctions with confidence that their funds are protected.
- **Secure Smart Contracts:** Built using best practices and leveraging OpenZeppelin contracts for security and reliability.
- **Test Coverage:** Includes comprehensive tests written in Solidity to verify contract logic and edge cases.
- **Modular Design:** Easily extendable for different auction types or additional features.

## Project Structure
```
├── src/
│   ├── LosslessBidding.sol      # Main contract implementing the lossless bidding logic
│   ├── Counter.sol              # Example contract for counting operations
├── test/
│   ├── LosslessBidding.sol      # Test cases for LosslessBidding
│   ├── Counter.t.sol            # Test cases for Counter
│   ├── TestToken.sol            # ERC20 test token for simulations
├── script/
│   ├── Counter.s.sol            # Script for deploying/interacting with Counter
├── foundry.toml                 # Foundry configuration
├── remappings.txt               # Import remappings
└── README.md                    # Project documentation
```

## Getting Started
### Prerequisites
- [Foundry](https://book.getfoundry.sh/) installed

### Installation
1. Clone the repository:
	```sh
	git clone <repo-url>
	cd lossless-bidding
	```
2. Install dependencies:
	```sh
	forge install
	```

### Running Tests
Run all tests with verbose output:
```sh
forge test -vvvv
```

### Deploying Contracts
You can deploy contracts using Foundry scripts:
```sh
forge script script/Counter.s.sol --fork-url <RPC_URL> --broadcast
```

## Contracts
- **LosslessBidding.sol:** Implements the core lossless bidding logic.
- **Counter.sol:** Utility contract for demonstration purposes.
- **TestToken.sol:** ERC20 token for testing.

## Security
- Utilizes OpenZeppelin contracts for safe math and access control.
- All critical logic is covered by tests in the `test/` directory.

## Contributing
Pull requests and issues are welcome! Please open an issue to discuss your ideas or report bugs.

## License
This project is licensed under the MIT License.

## Acknowledgements
- [Foundry](https://book.getfoundry.sh/)
- [OpenZeppelin](https://openzeppelin.com/)

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/LosslessBidding.s.sol:LosslessBiddingScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
