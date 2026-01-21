# CTF (Contract Testing Frameworks)

A professional testing toolkit designed specifically for Clarity smart contracts that brings modern testing methodologies to blockchain development. Built to catch bugs before deployment and ensure contracts behave correctly under all conditions.

## The Testing Problem

Most smart contract bugs get discovered in production, after deployment, when real money is at stake. Traditional testing approaches fall short because contracts have unique properties - they're immutable once deployed, they handle value directly, and edge cases can lead to permanent fund loss. You need more than basic unit tests. You need comprehensive verification that covers security vulnerabilities, economic exploits, and unexpected state transitions.

## What This Framework Provides

Contract Testing Frameworks gives you the tools professional auditors use, packaged for everyday development:

- **Comprehensive unit testing** with contract-specific assertions
- **Property-based testing** that verifies invariants hold under all conditions
- **Intelligent fuzzing** to find security vulnerabilities automatically
- **Code coverage analysis** showing exactly what's tested
- **Integration testing** for complex multi-contract systems
- **Mock environments** for isolated component testing
- **Performance benchmarks** to optimize gas and execution
- **Regression suites** that prevent old bugs from returning

## Current Status

**Phase 1: Comprehensive Unit Testing** ✅

The foundation is live. A full-featured unit testing library built specifically for Clarity contracts. It includes specialized assertions for contract responses, principal validation, error checking, and state verification. The test runner integrates seamlessly with Clarinet while providing better error messages and more flexible test organization than standard tooling.

## Installation

### Prerequisites

- Node.js v18 or higher
- Clarinet 3.7.0
- npm or yarn
- Git

### Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/contract-testing-frameworks.git
cd contract-testing-frameworks

# Install dependencies
npm install

# Verify installation
npm run verify

# Run example tests
npm test
```

## Quick Start

```javascript
import { ContractTest, assert } from './lib/test-framework';

describe('Token Contract', () => {
  const test = new ContractTest('token-contract');

  it('should mint tokens correctly', async () => {
    const result = await test.callPublic('mint', {
      amount: 1000,
      recipient: test.accounts.wallet_1
    });

    assert.isOk(result);
    assert.balanceEquals(test.accounts.wallet_1, 1000);
  });

  it('should fail with invalid amount', async () => {
    const result = await test.callPublic('mint', {
      amount: 0,
      recipient: test.accounts.wallet_1
    });

    assert.isErr(result);
    assert.errorCode(result, 101);
  });
});
```

## Project Structure

```
contract-testing-frameworks/
├── contracts/
│   ├── test-token.clar           # Example contract for testing
│   └── tests/
│       └── token_test.ts         # Clarinet tests
├── lib/
│   ├── test-framework.js         # Core testing library
│   ├── assertions.js             # Custom assertions
│   └── test-runner.js            # Test execution engine
├── examples/
│   ├── basic-tests.js            # Simple test examples
│   └── advanced-tests.js         # Complex scenarios
├── tests/
│   └── framework.test.js         # Framework tests
├── Clarinet.toml
├── package.json
└── README.md
```

## Configuration

Configure testing in `Clarinet.toml`:

```toml
[project]
name = "contract-testing-frameworks"
authors = ["Your Name"]
description = "Professional testing toolkit for Clarity smart contracts"
telemetry = false

[contracts.test-token]
path = "contracts/test-token.clar"

[repl]
costs_version = 2
parser_version = 2
```

## Development Roadmap

### Phase 1: Foundation (Current)
- [x] Comprehensive unit testing library
- [ ] Property-based testing tools
- [ ] Contract fuzzing engine

### Phase 2: Analysis
- [ ] Code coverage tools
- [ ] Integration testing framework
- [ ] Mock contract environments

### Phase 3: Optimization
- [ ] Performance benchmarking
- [ ] Regression testing suites
- [ ] CI/CD integration

## Features in Detail

### Unit Testing Library

The framework provides:
- Contract-aware assertions for Clarity types
- Automatic account management for multi-user scenarios
- State snapshot and rollback for test isolation
- Detailed failure messages with contract context
- Support for testing both public and read-only functions

### Specialized Assertions

```javascript
// Contract response assertions
assert.isOk(result);
assert.isErr(result);
assert.errorCode(result, expectedCode);

// Balance and transfer assertions
assert.balanceEquals(principal, amount);
assert.balanceChanged(principal, delta);

// Principal assertions
assert.isPrincipal(value);
assert.principalEquals(actual, expected);

// Type assertions
assert.isUint(value);
assert.isBool(value);
assert.isTuple(value);
```

### Test Organization

```javascript
describe('Contract Suite', () => {
  beforeEach(() => {
    // Setup runs before each test
  });

  afterEach(() => {
    // Cleanup runs after each test
  });

  it('should handle normal case', async () => {
    // Test implementation
  });

  it('should handle edge case', async () => {
    // Test implementation
  });
});
```

## Testing Best Practices

### Write Focused Tests

Each test should verify one specific behavior. Small, focused tests are easier to debug when they fail.

### Test Edge Cases

Don't just test the happy path:
- Zero values
- Maximum values
- Boundary conditions
- Invalid inputs
- Unauthorized callers

### Use Descriptive Names

Test names should explain what's being tested and what the expected outcome is.

### Test State Changes

Verify not just return values but also state changes:
- Balance updates
- Map modifications
- Variable changes

### Test Error Conditions

Ensure your contract fails gracefully:
- Invalid parameters
- Insufficient funds
- Unauthorized access

## Running Tests

```bash
# Run all tests
npm test

# Run specific test file
npm test -- tests/token.test.js

# Run with verbose output
npm test -- --verbose

# Run with coverage (coming soon)
npm run test:coverage

# Watch mode for development
npm test -- --watch

# Run Clarinet tests
clarinet test
```

## API Reference

### ContractTest Class

```javascript
// Initialize test context
const test = new ContractTest(contractName, options);

// Call public functions
await test.callPublic(functionName, args, sender);

// Call read-only functions
await test.callReadOnly(functionName, args);

// Get account information
const address = test.accounts.deployer;
const wallet1 = test.accounts.wallet_1;

// Advance blockchain
test.mineBlocks(count);

// Get current block height
const height = test.blockHeight;
```

### Assertion API

```javascript
// Basic assertions
assert.ok(condition, message);
assert.equal(actual, expected);
assert.deepEqual(actual, expected);

// Contract-specific assertions
assert.isOk(result);
assert.isErr(result);
assert.errorCode(result, code);
assert.balanceEquals(principal, amount);
assert.principalEquals(actual, expected);
```

## Architecture

The framework is built in layers:

1. **Test Runner**: Manages test execution and reporting
2. **Contract Interface**: Handles communication with Clarinet
3. **Assertion Library**: Provides contract-aware assertions
4. **State Management**: Tracks and manages blockchain state
5. **Reporter**: Formats and displays test results

## Usage Examples

### Testing Token Transfers

```javascript
it('should transfer tokens between accounts', async () => {
  const sender = test.accounts.wallet_1;
  const recipient = test.accounts.wallet_2;
  
  await test.callPublic('mint', { amount: 1000, recipient: sender });
  
  const result = await test.callPublic('transfer', {
    amount: 500,
    sender: sender,
    recipient: recipient
  }, sender);
  
  assert.isOk(result);
  assert.balanceEquals(sender, 500);
  assert.balanceEquals(recipient, 500);
});
```

### Testing Access Control

```javascript
it('should prevent unauthorized minting', async () => {
  const unauthorized = test.accounts.wallet_2;
  
  const result = await test.callPublic('mint', {
    amount: 1000,
    recipient: unauthorized
  }, unauthorized);
  
  assert.isErr(result);
  assert.errorCode(result, 100); // ERR-NOT-AUTHORIZED
});
```

### Testing Complex Scenarios

```javascript
it('should handle multi-step workflow', async () => {
  // Setup
  await test.callPublic('mint', { amount: 1000, recipient: test.accounts.wallet_1 });
  
  // Execute workflow
  await test.callPublic('approve', { spender: test.accounts.wallet_2, amount: 500 });
  const result = await test.callPublic('transfer-from', {
    owner: test.accounts.wallet_1,
    recipient: test.accounts.wallet_3,
    amount: 300
  }, test.accounts.wallet_2);
  
  // Verify
  assert.isOk(result);
  assert.balanceEquals(test.accounts.wallet_1, 700);
  assert.balanceEquals(test.accounts.wallet_3, 300);
});
```

## Performance Considerations

- Tests run in isolated environments for consistency
- State resets between tests prevent interference
- Parallel execution support (coming soon)
- Snapshot/restore for faster test setup

## Troubleshooting

**Tests timing out**: Increase timeout in test configuration
**State pollution**: Ensure proper cleanup in afterEach hooks
**Assertion failures**: Check error messages for context
**Contract not found**: Verify Clarinet.toml configuration

## Contributing

Help us build better testing tools:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/property-testing`)
3. Write tests for your changes
4. Ensure all tests pass (`npm test`)
5. Commit your changes (`git commit -m 'Add property-based testing'`)
6. Push to the branch (`git push origin feature/property-testing`)
7. Open a Pull Request

One feature per PR. Include tests and documentation.

## Integration with CI/CD

```yaml
# GitHub Actions example
- name: Run Contract Tests
  run: |
    npm install
    npm test
    
- name: Upload Coverage
  uses: codecov/codecov-action@v3
```

## License

MIT License - See LICENSE file for details

## Support

Get help:
- Open an issue on GitHub
- Check the examples directory
- Read API documentation
- Review test files for patterns

## Acknowledgments

Built with Clarinet 3.7.0 for the Stacks blockchain. Designed to bring professional testing practices to smart contract development.
