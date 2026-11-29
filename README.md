# Tycoon Roblox 🏭

Un tycoon Roblox complet, **100 % en un seul script Luau** : le terrain, les machines
et les boutons sont générés automatiquement au lancement du jeu.

## Fonctionnalités

- **Générateur de pièces** : des pièces dorées tombent sur un convoyeur et vont
  jusqu'au collecteur, qui credite ton argent.
- **Claim** : le premier joueur qui marche sur le pad vert devient propriétaire du tycoon.
- **8 améliorations à débloquer en chaîne** (boutons à marcher) :
  valeur des pièces (1 → 2 → 7 → 27 → 127), débit x2/x4, double goutte,
  2ᵉ générateur.
- **Classement** : colonne "Argent" dans le tableau des joueurs.
- **Sauvegarde** de l'argent via DataStore (nécessite d'activer
  *Studio Access to API Services* dans Game Settings > Security).

## Installation (2 minutes)

1. Ouvre **Roblox Studio** et crée un nouveau projet (template *Baseplate*).
2. Dans l'explorateur, fais un clic droit sur **ServerScriptService** >
   *Insert Object* > **Script**.
3. Supprime le code par défaut et colle tout le contenu de `TycoonServer.lua`.
4. Clique sur **Play** (F5) : le tycoon apparaît tout seul.

## Comment jouer

1. Marche sur le **pad vert** pour posséder le tycoon.
2. Les pièces commencent à tomber et le collecteur crédite ton argent.
3. Marche sur les **boutons rouges** pour acheter les améliorations
   (elles se débloquent l'une après l'autre).
4. Enchaine les 8 améliorations pour maximiser tes revenus !

## Personnalisation rapide

Dans `TycoonServer.lua` :

- Départ d'argent : `cash.Value = 100` dans `makeLeaderstats`.
- Ajouter une amélioration : ajouter une entrée dans la table `upgrades`
  (champ `requires` pour la chaîne de déblocage, champ `apply` pour l'effet).
- Vitesse du convoyeur : `conveyor.AssemblyLinearVelocity`.

## Vérification

- Compilé avec `luau-compile` : OK.
- Les erreurs "Unknown global" de `luau-analyze` hors Studio sont normales :
  les types Roblox (`game`, `workspace`, `Instance`…) n'existent que dans Roblox.
