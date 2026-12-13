# Jetons du Bazar (CoA)

Addon World of Warcraft pour **Ascension – Conquest of Azeroth** (client 3.3.5a, Interface 30300).

Il suit le nombre de **jetons du bazar** de chacun de vos personnages et calcule vos gains par heure et par jour.

![Fenêtre de l'addon Jetons du Bazar](images/apercu.jpg)

## Fonctionnalités

- Solde de jetons du personnage connecté.
- Gains de la dernière heure, des dernières 24 h, d'aujourd'hui (depuis minuit) et moyenne par jour sur 7 jours.
- Rythme de gain par heure sur la session en cours (affiché après 5 minutes de jeu).
- Liste de tous vos personnages (données partagées sur le compte) avec leur solde, leurs gains sur 24 h et le total.
- Bouton autour de la minimap avec l'icône du jeton :
  - **clic gauche** : afficher / masquer la fenêtre ;
  - **clic droit** : résumé dans le chat ;
  - **Ctrl + clic** : verrouiller / déverrouiller la fenêtre ;
  - **Maj + clic** : passer du français à l'anglais et inversement ;
  - **glisser** : déplacer le bouton autour de la carte ;
  - **survol** : solde et gains récents.
- Fenêtre déplaçable et **redimensionnable** (poignée en bas à droite, clic droit sur la poignée pour revenir à la taille par défaut). Taille et position mémorisées. Si la liste dépasse, faites défiler avec la molette.
- **Verrouillage** de la fenêtre : cliquez sur le cadenas en haut à gauche, faites Ctrl + clic sur le bouton de la minimap ou tapez `/jetons verrou`. Une fois verrouillée, la fenêtre ne peut plus être déplacée ni redimensionnée.
- Interface en **français** ou en **anglais** (`/jetons lang fr` / `/jetons lang en`, ou Maj + clic sur le bouton de la minimap). Par défaut, la langue suit celle du client.

## Installation

1. Téléchargez **[JetonsBazar.zip](https://github.com/rfstrez-star/jetons-du-bazar-coa/releases/latest/download/JetonsBazar.zip)** (dernière version, page [Releases](https://github.com/rfstrez-star/jetons-du-bazar-coa/releases)).
2. Décompressez-le dans le dossier des addons du jeu, par exemple `D:\ascension\CoA\Jeu\Interface\AddOns\`.
3. Vérifiez que vous obtenez exactement ceci :
   ```
   Interface\AddOns\JetonsBazar\JetonsBazar.toc
   Interface\AddOns\JetonsBazar\JetonsBazar.lua
   ```
4. Lancez le jeu et cochez **Jetons du Bazar** dans la liste des addons.
5. Tapez `/jetons` ou cliquez sur le bouton de la minimap.

> **Important :** le dossier doit s'appeler exactement `JetonsBazar`, comme le fichier `JetonsBazar.toc`, sinon le jeu n'affiche pas l'addon. N'utilisez pas le bouton **Code → Download ZIP** de GitHub : il donne un dossier `jetons-du-bazar-coa-main` qui contient un sous-dossier, et l'addon n'apparaît pas. Si c'est ce que vous avez, déplacez le sous-dossier `JetonsBazar` directement dans `AddOns` et supprimez le reste.

## Commandes

| Commande | Effet |
| --- | --- |
| `/jetons`, `/jb` ou `/bazaar` | Afficher ou masquer la fenêtre |
| `/jetons info` | Résumé dans le chat |
| `/jetons minimap` | Afficher ou masquer le bouton de la minimap |
| `/jetons lang fr` ou `/jetons lang en` | Changer la langue de l'addon (français / anglais) |
| `/jetons verrou` | Verrouiller ou déverrouiller la position de la fenêtre |
| `/jetons taille` | Remettre la fenêtre à sa taille par défaut |
| `/jetons reset` | Effacer l'historique des gains du personnage connecté |
| `/jetons suppr <nom>` (ou `remove`) | Retirer un personnage de la liste |
| `/jetons id <numéro ou lien>` | Forcer l'objet suivi si la détection automatique échoue |
| `/jetons debug` | Afficher comment les jetons sont détectés |

## Bon à savoir

- Les textes de l'addon portent un code couleur pour que l'addon de traduction AscensionFR ne les remplace pas (sinon « Bazaar Token » devenait « Jeton de bazar » même en anglais).
- Chaque personnage doit se connecter au moins une fois pour apparaître dans la liste.
- Seuls les jetons gagnés pendant que vous jouez sont comptés comme gains. Les dépenses ne diminuent pas les gains.
- Les jetons sont détectés par leur nom (« Bazaar Token » / « Jeton de bazar ») dans l'onglet Monnaies, puis dans les sacs. Les paquets du type « 100 jetons Bazar » ne sont pas comptés tant qu'ils ne sont pas ouverts.
- L'historique des gains est conservé 30 jours. Les données sont enregistrées dans `WTF\Account\<compte>\SavedVariables\JetonsBazar.lua`.

## English

**Bazaar Token** tracks the Bazaar Tokens of each of your characters on Ascension – Conquest of Azeroth (client 3.3.5a) and shows how many tokens you gain per hour and per day.

- **Install:** download **[JetonsBazar.zip](https://github.com/rfstrez-star/jetons-du-bazar-coa/releases/latest/download/JetonsBazar.zip)** from the [Releases](https://github.com/rfstrez-star/jetons-du-bazar-coa/releases) page and extract it into `Interface\AddOns`. You must end up with `Interface\AddOns\JetonsBazar\JetonsBazar.toc`. Then restart the game and enable **Bazaar Token** in the AddOns list.
- **Folder name matters:** the folder must be named exactly `JetonsBazar` (same name as `JetonsBazar.toc`), otherwise the game does not list the addon. Do not use GitHub's **Code → Download ZIP** button: it gives a `jetons-du-bazar-coa-main` folder with the addon nested inside, which the game ignores. If that is what you have, move the inner `JetonsBazar` folder straight into `AddOns` and delete the rest.
- **Language:** type `/jetons lang en` (or shift-click the minimap button) to switch to English, and `/jetons lang fr` to switch back to French.
- **Window:** drag the corner handle to resize it. Right-click the handle, or type `/jetons size`, to reset the size.
- **Lock:** click the padlock in the top-left corner, ctrl-click the minimap button, or type `/jetons lock` to lock the window in place.
- **Commands:** `/jetons`, `/jb` or `/bazaar` toggles the window. Type `/jetons help` for the full list.
