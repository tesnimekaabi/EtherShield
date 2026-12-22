# EtherShield : rapport d'audit de sécurité

## 1. Contexte

EtherShield est un laboratoire de sécurité de smart contracts Solidity. Toutes les attaques sont exécutées en local (Forge, Anvil) avec des comptes et des fonds fictifs.

**Périmètre :** contrats vulnérables et corrigés du dossier `src/`.
**Outils :** Foundry (tests unitaires, fuzzing, invariants), Slither, OpenZeppelin.
**Sévérités :** attribuées par l'équipe selon l'impact et la facilité d'exploitation.

## 2. Synthèse

| ID | Faille | Contrat | Sévérité | Statut |
|---|---|---|---|---|
| F1 | Reentrancy | VulnerableVault | Critique | Corrigé |
| F2 | Contrôle d'accès absent | VulnerableBank | Critique | Corrigé |
| F3 | Authentification par tx.origin | VulnerableWallet | Élevée | Corrigé |
| F4 | Rejeu de signature | VulnerableSignature | Élevée | Corrigé |
| F5 | Front-running | VulnerableDEX | Moyenne | Atténué |
| F6 | Déni de service | VulnerableDoS | Élevée | Corrigé |

## 3. Détail des failles

### F1. Reentrancy
- **Cause :** `withdraw()` envoie les ETH avant de remettre le solde à zéro.
- **Impact :** un contrat malveillant rappelle `withdraw()` et vide le vault.
- **Preuve :** `testReentrancyAttack` (5 ETH de la victime et 1 ETH de l'attaquant récupérés).
- **Correctif :** `SecureVault` applique Checks-Effects-Interactions.
- **Validation :** `testReentrancyAttackBlocked`.

### F2. Contrôle d'accès
- **Cause :** `changeOwner()` n'a aucune restriction.
- **Impact :** n'importe qui devient propriétaire.
- **Preuve :** `testUnauthorizedOwnerChange`.
- **Correctif :** `SecureBank` utilise `Ownable` et `transferOwnership()`.
- **Validation :** `testUnauthorizedOwnerChangeBlocked`, `testOwnerCanChangeOwner`.

### F3. tx.origin
- **Cause :** l'autorisation vérifie `tx.origin` au lieu de `msg.sender`.
- **Impact :** si le propriétaire appelle un contrat piégé, celui-ci vide le wallet.
- **Preuve :** `testTxOriginAttack`.
- **Correctif :** `require(msg.sender == owner)` dans `SecureWallet`.
- **Validation :** `testTxOriginAttackBlocked`.

### F4. Rejeu de signature
- **Cause :** le message signé ne contient ni nonce, ni expiration, ni domaine.
- **Impact :** une même signature permet plusieurs retraits.
- **Preuve :** `testSignatureReplayAttack`.
- **Correctif :** `SecureSignature` utilise EIP-712 (domaine), un nonce, un `deadline` et `ECDSA` d'OpenZeppelin.
- **Validation :** `testReplayAttackBlocked`, `testExpiredSignatureRejected`.

### F5. Front-running
- **Cause :** le prix augmente à chaque achat, sans limite fixée par l'acheteur.
- **Impact :** une transaction passée avant celle de la victime réduit le nombre de tokens qu'elle reçoit (90 au lieu de 100).
- **Preuve :** `testFrontRunningAttack`.
- **Correctif :** paramètre `minTokensOut` dans `SecureDEX`.
- **Validation :** `testFrontRunningBlocked`, `testNormalPurchaseSucceeds`.

### F6. Déni de service
- **Cause :** `distribute()` paie tous les utilisateurs dans une boucle et échoue si un seul paiement échoue.
- **Impact :** les fonds de tous les utilisateurs restent bloqués.
- **Preuve :** `testDenialOfServiceAttack`.
- **Correctif :** retrait individuel (*pull payment*) dans `SecureDoS`.
- **Validation :** `testDoSAttackBlocked`.

## 4. Analyse Slither

| Détecteur | Classement | Justification |
|---|---|---|
| reentrancy-eth (VulnerableVault) | Confirmé | Voir F1 |
| reentrancy-eth (VulnerableDoS) | Confirmé, secondaire | Solde mis à jour après l'appel dans `distribute()` |
| arbitrary-send-eth (VulnerableWallet) | Confirmé | Conséquence de F3 |
| tx-origin | Confirmé | Voir F3 |
| calls-loop | Confirmé | Voir F6 |
| locked-ether (DEX) | Limite réelle | Aucune fonction de retrait des ETH |
| locked-ether (MaliciousContract) | Accepté | Contrat d'attaque de laboratoire |
| reentrancy-events (SecureVault) | Informatif | Solde déjà à zéro avant l'appel |
| low-level-calls | Informatif | Le retour de chaque `call` est vérifié |
| assembly | Informatif | Extraction de r, s, v de la signature |
| missing-inheritance | Informatif | Ressemblance avec les interfaces d'attaque |
| cache-array-length | Optimisation | Gas uniquement |
| immutable-states | Optimisation | Gas uniquement |

Slither ne signale pas de détecteur dédié au rejeu de signature, au front-running ni au contrôle d'accès de `VulnerableBank` dans cette exécution. Ces failles sont démontrées par les tests.

## 5. Tests automatisés

- Tests d'exploitation et de non-régression pour les six failles.
- Fuzzing : `testFuzz_Deposit` (256 exécutions).
- Invariant : `invariant_solvency`, le solde de `SecureVault` égale les dépôts moins les retraits.

## 6. Limites résiduelles

- `minTokensOut` limite la perte mais n'empêche pas le réordonnancement des transactions.
- Les ETH envoyés aux DEX ne peuvent pas être retirés.
- La séparation de domaine EIP-712 n'a pas de test dédié (autre contrat ou autre chaîne).
- Le fuzzing et l'invariant couvrent seulement les vaults.
- Contrats pédagogiques, non destinés à la production.

## 7. Conclusion

Les six failles sont reproduites par des tests. Cinq sont corrigées et le front-running est atténué.
