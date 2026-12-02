# CHRYSALIS

Chrysalis est un jeu de plateforme et d’exploration en 2D développé avec Godot et GDScript. Le joueur incarne Noé, transformé en être mi-humain, mi-insecte, qui explore une forêt et un ancien laboratoire pour découvrir l’origine de sa mutation et chercher un moyen de retrouver son humanité. Le vol, les combats et les interactions avec les portails, leviers et ascenseurs permettent de progresser. L'univers principal du projet est inspiré du manga JUNGLE JUICE .

##  Les différents concepts utilisés

Dans le projet, plusieurs mécanisme ont été développés:

- Configuration et sauvegarde des contrôles à partir de l’InputMap.
- Machine à états finis pour les comportements.
- Shaders et particules pour les effets visuels.
- Pooling pour réutiliser les lecteurs d’effets sonores.


### 1. Configuration des contrôles

L’InputMap est une table qui associe les entrées du clavier, de la souris ou de la manette aux actions du jeu, comme se déplacer ou attaquer. Le personnage réagit à ces actions, ce qui permet de changer leurs touches sans modifier son comportement.

**Implémentation dans le projet**

J’ai créé un panneau qui parcourt les actions de l’InputMap et affiche leurs commandes selon le périphérique choisi. Les actions internes de navigation et de débogage sont exclues de cette liste.

Lorsqu’un joueur sélectionne une commande à modifier, le panneau passe en attente d’une nouvelle entrée. Le système vérifie qu’elle correspond au périphérique choisi, remplace l’ancienne association dans l’InputMap et actualise le texte du bouton. Les associations sont ensuite enregistrées dans un fichier de configuration et restaurées à l’ouverture des paramètres.


![Réaffectation d’une commande](/docs/images/flux_commande.png)

*Figure 1 — Réaffectation d’une commande dans le panneau Contrôles.*

**Emplacement**
- Script : `src/scripts/controls_container.gd`
- Scène : `src/scenes/settings.tscn`, panneau **Contrôles**.

**Source** : [Documentation Godot — InputMap](https://docs.godotengine.org/en/stable/classes/class_inputmap.html).


### 2. Machine à états finis

Une machine à états finis organise un personnage autour de plusieurs comportements possibles, comme courir, sauter ou attaquer. Un état courant détermine son comportement, et des conditions permettent de passer à un autre état.

**Implémentation dans le projet**

J’ai créé une classe de base commune aux états, qui définit leur structure : entrée, sortie, traitement des commandes et mise à jour du comportement. Chaque état hérite de cette classe et décrit une action particulière, comme attendre, courir, voler ou attaquer.

Une machine à états, placée dans la scène du personnage, rassemble ces états et conserve une référence vers celui qui est actif. Elle lui transmet les mises à jour pour exécuter le comportement correspondant.

Lorsqu’une condition demande un changement, l’état envoie un signal à la machine. Celle-ci vérifie la demande, termine l’état courant, puis active le suivant. Par exemple, une commande de déplacement fait passer Noé de l’attente à la course.

Cette organisation sépare les comportements dans plusieurs scripts et permet d’ajouter de nouveaux états sans regrouper toute la logique dans une longue série de conditions.

![Schéma de la machine à état](/docs/images/stateMachine.png)

*Figure 2 — Schéma de fonctionnement de la machine à état.*

**Emplacement**

- Classe de base des états : `src/scripts/base_state.gd`
- Gestion de la machine à états : `src/scripts/state_machine.gd`
- États du joueur : `src/scripts/playerStates/`
- États des ennemis : `src/scripts/EnemiesStates/`
- Scène du joueur : `src/scenes/player.tscn`, nœud **StateMachine** et ses états enfants.

**Source** : [Note de cours - Machine à état][(https://docs.godotengine.org/en/stable/classes/class_inputmap.html)](https://www.nicolasbourre.com/0sw_notes_cours/c08_fsm/).