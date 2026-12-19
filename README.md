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
  - **Maj + clic** : choisir la langue ;
  - **glisser** : déplacer le bouton autour de la carte ;
  - **survol** : solde et gains récents.
- Fenêtre déplaçable et **redimensionnable** (poignée en bas à droite, clic droit sur la poignée pour revenir à la taille par défaut). Taille et position mémorisées. Si la liste dépasse, faites défiler avec la molette.
- **Verrouillage** de la fenêtre : cliquez sur le cadenas en haut à gauche, faites Ctrl + clic sur le bouton de la minimap ou tapez `/jetons verrou`. Une fois verrouillée, la fenêtre ne peut plus être déplacée ni redimensionnée.
- Interface en **7 langues**, comme l'addon de traduction CoA Translate : français, anglais, allemand, espagnol, russe, italien et portugais. Choisissez-la avec le bouton de langue en haut à gauche de la fenêtre (à côté du cadenas), Maj + clic sur le bouton de la minimap, ou `/jetons lang de` (`fr`, `en`, `de`, `es`, `ru`, `it`, `pt`). Par défaut (`/jetons lang auto`), l'addon prend la langue choisie dans CoA Translate s'il est installé, sinon celle du client. Le russe s'affiche avec une police cyrillique fournie avec l'addon.

## Installation

1. Téléchargez **[JetonsBazar.zip](https://github.com/rfstrez-star/jetons-du-bazar-coa/raw/main/JetonsBazar.zip)** (fichier `JetonsBazar.zip` à la racine du dépôt).
2. Décompressez-le dans le dossier des addons du jeu, par exemple `D:\ascension\CoA\Jeu\Interface\AddOns\`.
3. Vérifiez que vous obtenez exactement ceci :
   ```
   Interface\AddOns\JetonsBazar\JetonsBazar.toc
   Interface\AddOns\JetonsBazar\JetonsBazar.lua
   Interface\AddOns\JetonsBazar\Fonts\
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
| `/jetons lang <code>` | Changer la langue : `fr`, `en`, `de`, `es`, `ru`, `it`, `pt`, ou `auto` |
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
- Les jetons sont détectés par leur nom (« Bazaar Token », « Jeton de bazar », ou leur nom traduit par CoA Translate) dans l'onglet Monnaies, puis dans les sacs. Les paquets du type « 100 jetons Bazar » ne sont pas comptés tant qu'ils ne sont pas ouverts.
- L'historique des gains est conservé 30 jours. Les données sont enregistrées dans `WTF\Account\<compte>\SavedVariables\JetonsBazar.lua`.

## English

**Bazaar Token** tracks the Bazaar Tokens of each of your characters on Ascension – Conquest of Azeroth (client 3.3.5a) and shows how many tokens you gain per hour and per day.

- **Install:** download **[JetonsBazar.zip](https://github.com/rfstrez-star/jetons-du-bazar-coa/raw/main/JetonsBazar.zip)** (the `JetonsBazar.zip` file at the root of this repository) and extract it into `Interface\AddOns`. You must end up with `Interface\AddOns\JetonsBazar\JetonsBazar.toc`. Then restart the game and enable **Bazaar Token** in the AddOns list.
- **Folder name matters:** the folder must be named exactly `JetonsBazar` (same name as `JetonsBazar.toc`), otherwise the game does not list the addon. Do not use GitHub's **Code → Download ZIP** button: it gives a `jetons-du-bazar-coa-main` folder with the addon nested inside, which the game ignores. If that is what you have, move the inner `JetonsBazar` folder straight into `AddOns` and delete the rest.
- **Language:** English, French, German, Spanish, Russian, Italian and Portuguese. Click the language button next to the padlock, shift-click the minimap button, or type `/jetons lang en` (`fr`, `en`, `de`, `es`, `ru`, `it`, `pt`). With `/jetons lang auto` (the default), the addon follows the language chosen in CoA Translate, or else the game client's language.
- **Window:** drag the corner handle to resize it. Right-click the handle, or type `/jetons size`, to reset the size.
- **Lock:** click the padlock in the top-left corner, ctrl-click the minimap button, or type `/jetons lock` to lock the window in place.
- **Commands:** `/jetons`, `/jb` or `/bazaar` toggles the window. Type `/jetons help` for the full list.

## Deutsch · Español · Русский · Italiano · Português

- 🇩🇪 **Deutsch:** Basarmarken zählt die Marken all deiner Charaktere. Sprache wählen: `/jetons lang de`.
- 🇪🇸 **Español:** Fichas del Bazar cuenta las fichas de todos tus personajes. Elige el idioma con `/jetons lang es`.
- 🇷🇺 **Русский:** Жетоны Базара считает жетоны всех ваших персонажей (шрифт с кириллицей включён). Выберите язык командой `/jetons lang ru`.
- 🇮🇹 **Italiano:** Gettoni del Bazar conta i gettoni di tutti i tuoi personaggi. Scegli la lingua con `/jetons lang it`.
- 🇧🇷 **Português:** Fichas do Bazar conta as fichas de todos os seus personagens. Escolha o idioma com `/jetons lang pt`.

---

## Contact & autres addons / Contact & other addons

- **Contact :** [addons.coa.strez@gmail.com](mailto:addons.coa.strez@gmail.com)
- **Nos addons CoA / Our CoA addons:**
  - [Stones of Retreat CoA](https://github.com/rfstrez-star/Stones-of-Retreat-CoA) : pierres de retraite / Stones of Retreat
  - [CoA Translate by Strez](https://github.com/rfstrez-star/CoA-Traduction-FR-By-Strez) : traduction du jeu (FR, DE, ES, RU, IT, PT) / game translation
  - [Bazaar Token / Jetons du Bazar](https://github.com/rfstrez-star/Jetons-du-Bazar-CoA) : suivi des jetons du Bazar / Bazaar token tracker
  - [Tous les dépôts / All repositories](https://github.com/rfstrez-star?tab=repositories)
