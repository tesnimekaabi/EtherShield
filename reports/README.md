# EtherShield

Laboratoire pédagogique de sécurité des smart contracts Ethereum : développer, exploiter en local et corriger des contrats Solidity.

> Usage local uniquement, avec des comptes et des fonds fictifs. Ne pas déployer ces contrats sur un réseau public.

## Vulnérabilités étudiées

| Vulnérabilité | Contrat vulnérable | Contrat corrigé | Défense |
|---|---|---|---|
| Reentrancy | VulnerableVault | SecureVault | Checks-Effects-Interactions |
| Access Control | VulnerableBank | SecureBank | Ownable |
| tx.origin | VulnerableWallet | SecureWallet | msg.sender |
| Signature Replay | VulnerableSignature | SecureSignature | EIP-712, nonce, deadline |
| Front-running | VulnerableDEX | SecureDEX | minTokensOut |
| Denial of Service | VulnerableDoS | SecureDoS | Retrait individuel |

## Structure

- `src/` : contrats vulnérables, corrigés et attaquants
- `test/` : tests d'exploitation, de non-régression, fuzzing et invariant
- `script/` : déploiement local
- `reports/` : rapport d'audit et sortie Slither

## Installation

Prérequis : Git, Foundry et Slither.

```bash
git clone --recurse-submodules https://github.com/tesnimekaabi/EtherShield.git
cd EtherShield
forge build
```

## Tests

```bash
forge test                                        # tous les tests
forge test --match-path "test/Vulnerable*" -vv    # attaques
forge test --match-path "test/Secure*" -vv        # corrections
```

## Déploiement local

Terminal 1 :

```bash
anvil
```

Terminal 2 :

```bash
forge script script/Deploy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast --unlocked --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
```

Le script déploie `VulnerableVault` et `SecureVault`.

## Analyse statique

```bash
slither . --filter-paths "lib,test" > reports/slither.txt 2>&1
```

Le classement des résultats est dans `reports/AUDIT_REPORT.md`.
