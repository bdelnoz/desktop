# Kit de restauration du bureau XFCE — Dell DP-1 / Lenovo DP-2

**Machine :** Kali Linux `koutoubia`, compte `nox`  
**Version XFDesktop validée :** `xfdesktop4 4.20.1-1` (conservée en `hold`)  
**Configuration validée visuellement :** 25 octobre 2026.

## Contenu

- `RESTAURER_ICONS_DP1_DP2.sh` : script de **récupération à lancer uniquement si les icônes migrent**.
- `icons.screen0.DP1-DP2.good.yaml` : copie exacte de la configuration à deux écrans testée et jugée correcte (Dell : 106 entrées ; Lenovo : aucune entrée d'icône).

Le kit n'inclut pas et ne modifie pas `lock-icons.sh`, `unlock-icons.sh`, ni les profils `xfconf` des écrans. Il ne modifie **pas** la résolution ni le choix de l'écran principal.

## Utilisation en cas de problème

1. Allumer les deux écrans. Dell sur **DP-1**, principal, à gauche : `1680x1050+0+0` ; Lenovo sur **DP-2**, à droite : `1680x1050+1680+0`.
2. Extraire le dossier de ce ZIP dans un emplacement conservé durablement (ex. `~/Documents/kit_restauration_icones_DP1_DP2`).
3. Dans un terminal Zsh, exécuter :

   ```sh
   chmod +x /chemin/vers/kit_restauration_icones_DP1_DP2/RESTAURER_ICONS_DP1_DP2.sh
   /chemin/vers/kit_restauration_icones_DP1_DP2/RESTAURER_ICONS_DP1_DP2.sh
   ```

4. Vérifier que toutes les icônes reviennent sur le Dell et que le Lenovo demeure vide. Le script **verrouille automatiquement** `icons.screen0.yaml` via `chattr +i`, il est donc inutile de relancer LOCK immédiatement.

## Sécurités

- Vérification du compte utilisateur et des deux écrans **avant** toute modification.
- Vérification de `sudo` **avant** l'arrêt de `xfdesktop`.
- Création d'un backup horodaté du YAML actif dans `~/.config/xfce4/desktop/backup-DP1-DP2-recovery/`.
- Arrêt de `xfdesktop` avant la copie, copie, comparaison, verrouillage `chattr +i`, puis redémarrage de `xfdesktop`.
- Tentative de restauration automatique de l'état précédent en cas d'erreur après l'arrêt de XFDesktop.
- Le fichier `icons.screen0.yaml.good` existant n'est **pas** écrasé par ce script.

## Important : après les modifications futures des icônes

Le YAML fourni est une **photographie de la disposition validée à la date ci-dessus**, et non une sauvegarde automatique de vos modifications futures. Si vous déplacez des icônes plus tard avec **les deux écrans allumés → UNLOCK → déplacement → LOCK**, votre script LOCK mettra à jour `icons.screen0.yaml.good`, **mais pas le YAML présent dans ce kit**. Pensez à remplacer la copie `icons.screen0.DP1-DP2.good.yaml` du kit par le `icons.screen0.yaml` actuel **uniquement quand les deux écrans sont correctement configurés et les icônes à leur place**, afin de mettre à jour votre point de restauration.

## Limite connue

Ce kit restaure un état observé comme fonctionnel, mais ne corrige pas le bug XFCE à sa source : un nouveau changement de détection des écrans peut nécessiter une nouvelle restauration. Il n'est prévu que pour la configuration de cet ordinateur, ces identifiants de moniteurs et leurs résolutions.
