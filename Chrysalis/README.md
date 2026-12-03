# Projet - CHRYSALIS

**Créateur : Pharel Kamga**  
**Moteur : Godot 4 — GDScript**  
**Genre : action, plateforme et exploration en 2D**

**_CHRYSALIS_** est un projet inspiré de l’univers du manga *Jungle Juice*. Le joueur incarne Noé, un être mi-humain, mi-insecte, qui explore une forêt et un ancien laboratoire à la recherche d’informations sur sa mutation.

La version actuelle constitue le **premier chapitre** de son aventure. Elle comprend deux niveaux jouables et se termine sur une piste laissant entrevoir un possible remède.

## Histoire

Une organisation développe un produit appelé **Lépidos**, capable de fusionner l’ADN humain avec celui des insectes. Conçu pour améliorer les capacités physiques de l’humanité, ce produit provoque des mutations incontrôlées.

Exposé au Lépidos lors d’un accident, **Noé** se transforme en être mi-humain, mi-libellule. Des ailes apparaissent et sa nouvelle nature lui permet de voler et de combattre les créatures qu’il rencontre.

Seul face à cette transformation, il traverse une forêt puis explore un ancien laboratoire pour comprendre ce qui lui est arrivé et chercher un moyen de retrouver son humanité.

Au terme de cette exploration, un dossier de recherche lui révèle que la mutation n’est peut-être pas irréversible. Les derniers échantillons auraient été transférés dans un complexe industriel. Noé ne trouve pas encore le remède, mais retrouve l’espoir de poursuivre sa quête. 

## Présentation du jeu

**_CHRYSALIS_** combine déplacements au sol, sauts, vol temporaire, combats et interactions avec l’environnement. Le joueur utilise les capacités disponibles de Noé pour franchir les obstacles, affronter les ennemis terrestres ou aériens et rejoindre les portails de sortie.

Les niveaux sont construits à partir de décors, de plateformes et de zones de collision. Le laboratoire comporte plusieurs étages et sous-sols, reliés notamment par un ascenseur. La caméra accompagne le joueur dans les différentes zones.

## Thématiques principales
- La transformation et l'évolution biologique.
- La quête d'identité et la perte de l'humanité.
- Les limites éthiques de la science.
- La survie face à une menace inconnue.
- Le conflit entre le pouvoir et le désir de rester soi-même.

## Concept utilisés

Les principaux concepts mis en œuvre dans CHRYSALIS sont :
- La configuration et la sauvegarde des contrôles avec l’InputMap.
- Gestion dynamique de la caméra
- La machine à états finis pour organiser les comportements.

### 1. Configuration des contrôles avec l’InputMap

**Description du concept**

L’InputMap est une table qui associe les entrées du clavier, de la souris ou de la manette aux actions du jeu, comme se déplacer ou attaquer. Le personnage réagit à ces actions : leurs touches peuvent donc changer sans modifier la logique de ses déplacements ou de ses attaques.

**Implémentation dans le projet**

J’ai créé un panneau qui parcourt les actions de l’InputMap et affiche leurs commandes selon le périphérique choisi. Les actions internes de navigation et de débogage sont exclues de cette liste.

Lorsqu’une commande est sélectionnée, le panneau attend une nouvelle entrée. Il vérifie qu’elle correspond au périphérique choisi, remplace l’ancienne association et actualise le bouton. Les commandes sont enregistrées dans un fichier de configuration, puis restaurées au chargement du panneau.

![Schéma de modification des touches](../Chrysalis/docs/images/controls-diagram.png)

*Figure 1 — Réaffectation et restauration des commandes dans le panneau Contrôles de CHRYSALIS.*

**Source :** [Documentation Godot — InputMap](https://docs.godotengine.org/en/stable/classes/class_inputmap.html).

**Emplacement dans le projet :**

- Script : `src/scripts/controls_container.gd`.
- Scène : `src/scenes/settings.tscn`, panneau **Contrôles**.
- Sauvegarde créée à l’exécution : `user://controls.cfg`.


### 2. Gestion dynamique de la caméra

**Description du concept**

Ce mécanisme adapte les limites de déplacement de la caméra à la zone explorée. Il permet de suivre le joueur dans un niveau comportant plusieurs étages et sous-sols, tout en contrôlant la partie du décor visible.

**Implémentation dans le projet**

Des zones de détection dans le laboratoire ainsi que des marqueurs définissant les limites de chaque section. Lorsque Noé traverse une zone, le système sélectionne les limites correspondantes et les applique progressivement pour éviter un changement brusque de cadrage. Le zoom varie également selon la taille de la fenêtre, et les limites sont recalculées à partir des positions initiales des marqueurs pour tenir compte de la surface visible.

![Adaptation des limites de la caméra](../Chrysalis/docs/images/markers-diagram.png)

*Figure 5 — Adaptation des limites de la caméra aux zones du laboratoire et à la taille de la fenêtre.*

**Source :** 
- [Documentation Godot — Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html).
- [Documentation Godot — Area2D](https://docs.godotengine.org/en/stable/classes/class_area2d.html).
- [Documentation Godot — Tween](https://docs.godotengine.org/en/stable/classes/class_tween.html).

**Emplacement dans le projet :**

- Script : `src/scripts/laboratory_level.gd`.
- Scène : `src/scenes/laboratory_level.tscn`.


### 3. Gestion dynamique de la caméra

**Description du concept**

Une machine à états finis organise un personnage en plusieurs comportements distincts. Un seul état est actif à la fois, et des conditions déterminent le passage vers un autre état : commande du joueur, contact avec le sol, fin d’une animation ou épuisement des points de vie.

**Implémentation dans le projet**

![Transitions du joueur](../Chrysalis/docs/images/state-diagram.png)

*Figure 5 — Principales transitions entre les états de déplacement de Noé.*

**Source :**  [Nicolas Bourré — Notes de cours : machine à états finis et patron État.]((https://www.nicolasbourre.com/0sw_notes_cours/c08_fsm/))

**Emplacement dans le projet :**
- Script : `src/scripts/playerStates/`.
- Scène : `src/scenes/player.tscn`.


## Objectif du joueur

Explorer la forêt et le laboratoire, survivre aux combats et découvrir une piste concernant le remède au Lépidos.

Le joueur doit maîtriser les déplacements et les attaques de Noé, utiliser le vol lorsque le saut ne suffit pas, et interagir avec les éléments du niveau pour progresser.

## Personnage principal

### Noé

- **Nature :** mi-humain, mi-libellule.
- **Rôle :** personnage contrôlé par le joueur.
- **Capacités :** déplacements au sol, saut, vol temporaire, attaque normale et attaque en dash.
- **Motivation :** comprendre sa mutation et chercher un moyen de retrouver son humanité.

## Ennemis

Le bestiaire actuel comprend les huit types ci-dessous. Leurs différences reposent sur leurs déplacements, leur taille et leurs paramètres de combat.

### Ennemis réguliers

| Ennemi | Type | Rôle dans les combats |
|---|---|---|
| Frelon | Aérien | Rapide et fragile, avec des attaques rapprochées fréquentes. |
| Scarabée volant | Aérien | Plus résistant, mais lent à poursuivre et à attaquer. |
| Punaise assassine | Terrestre | Réactive et offensive, avec une santé limitée. |
| Perce-oreille | Terrestre | Combattant équilibré entre mobilité, résistance et dégâts. |
| Termite | Terrestre | Défenseur lent, peu agressif, avec un territoire de patrouille réduit. |

### Boss

| Ennemi | Type | Rôle dans les combats |
|---|---|---|
| Fourmi | Terrestre | Adversaire robuste et offensif. |
| Phalène | Aérien | Adversaire mobile, avec une santé supérieure à celle des ennemis ordinaires. |
| Carabe | Terrestre | Adversaire très résistant, aux frappes puissantes mais lentes. |

Les boss conservent la structure de comportement commune aux ennemis. Leur taille, leur santé et le rythme de leurs attaques les rendent plus exigeants, tout en laissant des occasions d’esquiver ou de riposter.



## Zones jouables

### 1. La forêt — Premiers pas

- **Description :** un environnement naturel dans lequel Noé utilise ses capacités pour progresser vers le laboratoire.
- **Ambiance :** végétation dense, arbres imposants, ruines et éléments fantastiques.
- **Progression :** plateformes, obstacles, combats et exploration à pied ou en vol.
- **Objectif :** traverser la zone et atteindre le portail donnant accès au laboratoire.

### 2. L’ancien laboratoire — Une piste vers le remède

- **Description :** des installations abandonnées liées aux recherches sur le Lépidos.
- **Ambiance :** couloirs dégradés, salles d’expérimentation, machines, sous-sols et zones contaminées.
- **Progression :** exploration de plusieurs étages, combats, activation d’un levier et utilisation d’un ascenseur.
- **Découverte importante :** un dossier de recherche révèle l’existence d’une piste pour stabiliser la mutation et mentionne des échantillons transférés au complexe industriel.
- **Objectif :** atteindre la fin du laboratoire, consulter le dossier et rejoindre la sortie.

## Références et ressources

| Catégorie | Source | Utilisation dans le jeu |
|---|---|---|
| Audio | [Sound Instants — Anime et manga](https://soundinstants.com/fr/category/anime-manga) | Effets sonores inspirés d’animes et de mangas. |
| Audio | [Pixabay — Effets sonores](https://pixabay.com/fr/sound-effects/search/jeux%20vid%C3%A9o/) | Effets sonores pour les actions et les interactions. |
| Ressources graphiques | ChatGPT — OpenAI | Génération de décors, personnages, ennemis, spritesheets, portails et éléments d’interface. |
| Inspiration artistique et narrative | Manga *Jungle Juice* | Inspiration pour l’univers des hybrides humains-insectes et le thème de la mutation. |



## Calendrier du projet

| Date | Détails | Projet |
| ----: | :------------------------------------------------: | :-------------------------------------------------- |
| 09-30 | | Initialisation du projet Godot, création du dépôt GitHub et mise en place de la structure du projet |
| 10-07 | écran de démarrage, menu principal, navigation, paramètres(audio, affichage, commandes) et système de pause | **Livrable #1 – Interface initiale fonctionnelle** |
| 10-14 | déplacement du joueur, sauts, caméra, collisions, animations de base et première salle de test | **Livrable #2 – Prototype jouable**|
| 10-21 |  points de vie, dégâts, attaques, ennemis de base, détection des collisions et premières interactions | **Livrable #3 – Système de combat et d'interaction**|
| 10-28 |  intégration des capacités du joueur, comportements des ennemis, premiers algorithmes développés et système de progression | **Livrable #4 – Systèmes de jeu et IA :**|
| 11-04 | environnement naturel, introduction narrative, rencontre avec le scientifique, exploration et accès à l'ancien laboratoire | **Livrable #5 – Première zone complète**|
| 11-11 | ancien laboratoire, accès au complexe industriel et intégration des transitions entre les zones | **Livrable #6 – Progression narrative et deuxième zone**|
| 11-18 | complexe industriel, affrontement contre le responsable du projet, récupération du Lepidos et introduction de l'antagoniste | **Livrable #7 – Combat majeur et progression**|
| 11-25 | zone finale, conclusion narrative, équilibrage| **Livrable #8 – Version finale jouable**|


