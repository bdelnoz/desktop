#!/bin/sh
# Restauration manuelle du bureau Koutoubia : Dell DP-1 / Lenovo DP-2.
# Compatible avec un lancement depuis Zsh ; ne modifie pas lock-icons.sh ni unlock-icons.sh.
# Source : copie du YAML double ecran valide visuellement le 25/10/2026.
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
SOURCE="$HERE/icons.screen0.DP1-DP2.good.yaml"
TARGET="$HOME/.config/xfce4/desktop/icons.screen0.yaml"
BACKUP_DIR="$HOME/.config/xfce4/desktop/backup-DP1-DP2-recovery"
LOG="/tmp/xfdesktop-DP1-DP2-restore-$(id -un).log"

fail() { printf '\nERREUR : %s\n' "$1" >&2; exit 1; }

start_desktop() {
    nohup xfdesktop >"$LOG" 2>&1 </dev/null &
    sleep 2
    pgrep -u "$(id -u)" -x xfdesktop >/dev/null 2>&1
}

rollback() {
    printf '\nERREUR : %s\n' "$1" >&2
    printf 'Tentative de retour au YAML sauvegarde : %s\n' "$BACKUP"
    sudo chattr -i "$TARGET" 2>/dev/null || true
    if cp -p "$BACKUP" "$TARGET" && cmp -s "$BACKUP" "$TARGET"; then
        if [ "$OLD_LOCKED" = yes ]; then
            sudo chattr +i "$TARGET" || printf 'ATTENTION : impossible de retablir le verrou original.\n' >&2
        fi
        printf 'Ancien YAML restaure.\n'
    else
        printf 'ATTENTION : restauration automatique impossible ! Backup intact : %s\n' "$BACKUP" >&2
    fi
    start_desktop || printf 'ATTENTION : xfdesktop ne redemarre pas. Voir %s\n' "$LOG" >&2
    exit 1
}

printf '=== RESTAURATION MANUELLE DELL DP-1 + LENOVO DP-2 ===\n'
[ "$(id -un)" = nox ] || fail 'Ce kit correspond au compte nox (chemins /home/nox dans le YAML).'
[ -r "$SOURCE" ] || fail "Fichier de restauration absent : $SOURCE"
[ -f "$TARGET" ] || fail "YAML actuel absent : $TARGET"
for c in xrandr xfdesktop pgrep sudo chattr lsattr grep cp cmp mkdir date sleep; do
    command -v "$c" >/dev/null 2>&1 || fail "Commande absente : $c"
done

# Ne pas toucher aux preferences d'ecrans : elles doivent deja etre bonnes.
XRANDR=$(xrandr --query) || fail 'Impossible de lire les sorties d ecran (session X11 necessaire).'
printf '%s\n' "$XRANDR" | grep -Eq '^DP-1 connected primary 1680x1050\+0\+0([[:space:]]|$)' \
    || fail 'Dell DP-1 non detecte en principal, 1680x1050+0+0. Aucun changement.'
printf '%s\n' "$XRANDR" | grep -Eq '^DP-2 connected 1680x1050\+1680\+0([[:space:]]|$)' \
    || fail 'Lenovo DP-2 non detecte a droite, 1680x1050+1680+0. Aucun changement.'

[ "$(grep -c '^  - id:' "$SOURCE")" -eq 2 ] || fail 'Le YAML de sauvegarde ne contient pas exactement deux ecrans.'
grep -Fq '(DP-1)' "$SOURCE" || fail 'Bloc Dell DP-1 absent du YAML de sauvegarde.'
grep -Fq '(DP-2)' "$SOURCE" || fail 'Bloc Lenovo DP-2 absent du YAML de sauvegarde.'
grep -Fq '  icons: {}' "$SOURCE" || fail 'Le bloc vide du Lenovo est introuvable.'

# Authentification sudo AVANT d arreter le bureau (chattr requiert les droits root).
sudo -v || fail 'Acces sudo indisponible. Aucun changement.'

OLD_LOCKED=no
if lsattr -d "$TARGET" | grep -Eq '^[-[:alpha:]]*i[-[:alpha:]]*[[:space:]]'; then
    OLD_LOCKED=yes
fi

mkdir -p "$BACKUP_DIR" || fail 'Impossible de creer le dossier de sauvegarde.'
BACKUP="$BACKUP_DIR/icons.screen0.yaml.avant-restauration-$(date +%Y%m%d_%H%M%S)-$$"
cp -p "$TARGET" "$BACKUP" && cmp -s "$TARGET" "$BACKUP" \
    || fail 'Echec de sauvegarde du YAML actuel. Rien de modifie.'
printf 'Sauvegarde de securite : %s\n' "$BACKUP"

xfdesktop --quit >/dev/null 2>&1 || true
n=0
while pgrep -u "$(id -u)" -x xfdesktop >/dev/null 2>&1 && [ "$n" -lt 30 ]; do
    sleep 1
    n=$((n+1))
done
pgrep -u "$(id -u)" -x xfdesktop >/dev/null 2>&1 \
    && fail 'xfdesktop tourne encore : YAML non modifie. Relancer xfdesktop manuellement si necessaire.'

sudo chattr -i "$TARGET" || rollback 'Impossible de deverrouiller le YAML.'
cp "$SOURCE" "$TARGET" || rollback 'Impossible de copier la configuration validee.'
cmp -s "$SOURCE" "$TARGET" || rollback 'Le YAML copie ne correspond pas a la source.'

# Bloquer la reecriture intempestive avant de relancer xfdesktop.
sudo chattr +i "$TARGET" || rollback 'Impossible de reverrouiller le YAML.'

if ! start_desktop; then
    rollback 'xfdesktop ne redemarre pas avec la configuration restauree.'
fi

printf '\nOK : YAML double ecran restaure et reverrouille.\n'
printf 'Dell DP-1 : positions conservees. Lenovo DP-2 : bloc icones vide dans le YAML.\n'
printf 'Verifier visuellement les deux ecrans.\n'
printf 'Vos scripts LOCK et UNLOCK, ainsi que icons.screen0.yaml.good, sont inchanges.\n'
printf 'Backup de securite : %s\n' "$BACKUP"
printf 'Log xfdesktop : %s\n' "$LOG"
