# auxForever pour OctoWoW Forever (0.10.1-octo3)

Adaptation d'[auxForever](https://www.curseforge.com/wow/addons/auxforever) 0.10.1 (shirsig, tyehampton). Le client est moderne, mais le serveur est un 1.12 : l'hôtel des ventes est traduit entre les deux, avec des règles que l'addon d'origine ne connaît pas.

**Fonctionne en jeu** : l'onglet Auctions et un Full scan complet ont été confirmés le 30 décembre 2026. Le reste a été testé hors jeu, avec un faux hôtel des ventes qui imite ces règles. Elles viennent du code public de la passerelle OctoWoW et des données enregistrées par le jeu le 29 décembre 2026.

## Ce qui change

| | Avant | Maintenant |
| --- | --- | --- |
| Acheter des composants | propose 1, 5, 10 : refusé, car le serveur ne vend que des piles entières | propose des quantités qui tombent sur des piles entières ; si l'une est refusée, rien n'est acheté et la suivante est proposée |
| Vendre un objet « of the Owl », etc. | ses annonces n'apparaissaient pas, prix pris sur un autre suffixe | seules les annonces du même suffixe comptent |
| Full scan | le serveur n'envoie que 1000 enchères : il manquait presque tous les composants | lit toutes les enchères, 50 par 50 ; à défaut, seulement les composants et consommables |
| Sniper | bloqué au premier tour sur « All » | avance groupe par groupe (composants et consommables ; pour l'équipement, choisir sa catégorie dans « More... », 1000 enchères au plus) |
| Durées affichées | celles du client de Blizzard | 6, 24, 72 h |
| Royaumes | tous mélangés sous « US-Normal » | un historique de prix par royaume |
| Objets propres à OctoWoW | absents de l'autocomplétion | ajoutés peu à peu après la connexion |
| Réponses lentes | abandon après 10 à 20 s | attend jusqu'à 75 s |
| Fiches d'objets | décalées, car le client a un `GetItemInfo` au format 1.12 : erreur « number expected, got string » | remises dans l'ordre, y compris celles déjà enregistrées |

Les réglages et recherches déjà enregistrés sont repris. Les prix du premier Full scan ne le sont pas, car ils étaient incomplets.

## Full scan

Compter plusieurs minutes (45 478 enchères le 29 décembre 2026). Une recherche ou l'onglet Post l'arrête : les prix les plus bas déjà lus sont gardés, mais le suivant recommence au début.

Si la liste complète ne répond plus, l'addon lit les composants et consommables groupe par groupe. Dans ce cas, il reprend où il s'était arrêté, et l'équipement n'y est pas.

## Commandes

- `/aux octo` : ce que l'addon a découvert sur le serveur.
- `/aux octo log` : les dernières réponses lentes ou absentes.
- `/aux octo reset` : tout redécouvrir.

## Revenir en arrière

Remplacez le dossier par l'[auxForever d'origine](https://github.com/TylerHampton/aux-forever). L'essentiel de ce qui est propre à OctoWoW est dans `core/octo.lua`.
