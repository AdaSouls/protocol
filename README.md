# @adasouls/protocol

The shared rails that every AdaSouls world builds on, deployed on Base:

- **`AlmaAnchorRegistry`**: anchors ALMA identifiers on-chain (`alma:main:<human|org|agent>:<local-id>`), with their controller and the hash of their ALMA document. One human soul per address; organizations are anchored by a human soul or by an appointed issuer; anchors can be revoked by their controller.
- **`AtlasRegistry`**: the public directory of worlds, their versions (with lineage, so forks keep their parent) and the clients that serve them. Each world names a governor that decides its official version.

Worlds such as [ALDEA World](https://github.com/ALDEA-DAO/aldea-world) consume these contracts; their own game contracts and governance live in their own repositories.

## Install

```sh
npm install @adasouls/protocol
```

The package ships the Solidity sources (`src/`), the ABIs (`abis/<Contract>.json`) and the addresses of the public deployments (`deployments/<chainId>.json`).

**Foundry**: add a remapping and import the contracts or their interfaces.

```
@adasouls/protocol/=node_modules/@adasouls/protocol/src/
```

```solidity
import { AlmaAnchorRegistry } from "@adasouls/protocol/AlmaAnchorRegistry.sol";
```

**TypeScript**:

```ts
import almaAnchorRegistryAbi from "@adasouls/protocol/abis/AlmaAnchorRegistry.json" with { type: "json" };
```

## Develop

Requires [Foundry](https://book.getfoundry.sh) and Node 22.

```sh
npm ci
forge test
npm run abis   # writes abis/ from forge's build output
```

## Deploy

```sh
cp .env.example .env   # PRIVATE_KEY, ADMIN_ADDRESS, CURATOR_ADDRESS, ISSUER_ADDRESS
source .env
npm run deploy:local          # anvil
npm run deploy:base-sepolia   # or deploy:base
```

The deployer keeps no role: both registries are handed to `ADMIN_ADDRESS` (a multisig on public networks) and the Atlas curator is `CURATOR_ADDRESS`. The addresses are written to `deployments/<chainId>.json`; commit the public networks' files so the next release publishes them.

## Release

Bump `version` in `package.json`, then push a matching tag (`v0.1.0`). The release workflow runs the tests and publishes to npm with provenance.

## License

[MIT](LICENSE)
