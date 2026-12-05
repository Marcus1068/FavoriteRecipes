# Politique de confidentialité

[English](PRIVACY.md) · [Deutsch](PRIVACY.de.md) · [Español](PRIVACY.es.md) · [Italiano](PRIVACY.it.md) · **Français**

*Dernière mise à jour : 5 décembre 2026*

FavoriteRecipes est un livre de cuisine personnel pour iPhone, iPad et Mac. Cette politique explique ce qu'il advient de vos données lorsque vous utilisez l'app.

**En bref : le développeur ne collecte aucune donnée.** Vos recettes restent sur vos appareils et dans votre propre compte iCloud. L'app ne contient ni outil d'analyse, ni publicité, ni suivi, ni code tiers.

---

## Données collectées par le développeur

Aucune. L'app n'envoie rien au développeur ni à un serveur exploité par le développeur. Il n'y a ni compte utilisateur, ni analyse d'utilisation, ni rapport de plantage en dehors de ceux qu'Apple met à disposition des développeurs via ses propres systèmes, et seulement si vous avez accepté leur partage dans les réglages de l'appareil.

## Où vos recettes sont stockées

- **Sur votre appareil**, dans l'espace de stockage propre à l'app.
- **Dans votre base de données iCloud privée** (CloudKit), si vous êtes connecté à iCloud. Vos recettes restent ainsi synchronisées entre vos appareils. La liste de courses est conservée dans le même but dans le stockage clé-valeur iCloud de l'app. Vous seul y avez accès ; le développeur ne peut pas en voir le contenu. La [politique de confidentialité d'Apple](https://www.apple.com/fr/legal/privacy/) s'applique à iCloud.

Si iCloud n'est pas disponible, les recettes et la liste de courses sont stockées uniquement sur l'appareil.

## Fonctions qui utilisent Internet

- **Importer depuis le web.** Lorsque vous importez une recette à partir d'un lien, l'app télécharge cette page et sa photo principale directement depuis le site. Le site reçoit une requête ordinaire de votre appareil, comme lorsque vous ouvrez la page dans un navigateur, et sa propre politique de confidentialité s'applique. L'app n'envoie aucune autre information au site.
- **Liens vers la source.** Si vous ouvrez le lien vers la source d'une recette, il s'ouvre dans votre navigateur.

En dehors de la synchronisation iCloud, aucune autre fonction de l'app n'utilise Internet.

## Traitement sur l'appareil

- La **reconnaissance de texte** dans les photos et les PDF utilise les frameworks Vision et PDFKit d'Apple sur l'appareil.
- Les fonctions **Apple Intelligence** (répartir le texte scanné en ingrédients et en étapes, suggérer des corrections, un titre et une catégorie) utilisent les Foundation Models d'Apple sur l'appareil. Le texte de vos recettes n'est envoyé à aucun serveur.
- **Spotlight** indexe le nom de vos recettes sur l'appareil pour que vous les retrouviez dans la recherche du système.

## Autorisations

L'app ne demande un accès que lorsque vous utilisez la fonction qui en a besoin. Vous pouvez modifier chaque autorisation à tout moment dans l'app Réglages.

| Autorisation | Utilisation |
|---|---|
| **Appareil photo** | Photographier un plat, une page de livre de cuisine ou une liste d'ingrédients |
| **Rappels** | Ajouter votre liste de courses à une liste Rappels dédiée. L'app ne lit pas vos autres rappels |
| **Notifications** | Vous prévenir à la fin d'un minuteur de cuisine |

Pour choisir des photos dans votre photothèque, l'app utilise le sélecteur de photos du système : elle ne voit que les photos que vous sélectionnez et n'a pas besoin d'accéder à votre photothèque. Les minuteurs peuvent aussi apparaître comme Activité en direct sur l'écran verrouillé ; cela reste sur votre appareil.

## Partage

Les recettes ne quittent l'app que lorsque vous les partagez vous-même, par exemple sous forme de fichier `.favoriterecipe`, de texte ou de liste de courses via AirDrop, Messages ou Mail. L'extension de partage transmet uniquement l'adresse web que vous partagez depuis une autre app à la fonction d'importation de l'app.

## Supprimer vos données

- Supprimez des recettes une par une dans l'app, ou toutes dans **Options → Données → Supprimer toutes les recettes**. Avec la synchronisation iCloud, la suppression s'applique aussi à vos autres appareils.
- Supprimer l'app efface les données stockées sur cet appareil.
- Pour supprimer les données de l'app dans iCloud, ouvrez **Réglages → [votre nom] → iCloud → Gérer le stockage** (ou **Stockage**) et supprimez-y les données de FavoriteRecipes.

## Enfants

L'app ne collecte de données personnelles auprès de personne, enfants compris.

## Modifications de cette politique

Si cette politique change, la nouvelle version est publiée sur cette page avec une nouvelle date. Les versions précédentes restent visibles dans l'historique du dépôt.

## Contact

Pour toute question sur la confidentialité, ouvrez un ticket (issue) sur <https://github.com/Marcus1068/FavoriteRecipes/issues>. Voir aussi la page d'[assistance](SUPPORT.fr.md).
