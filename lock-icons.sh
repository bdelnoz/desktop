#!/bin/bash
# lock-icons.sh — Sauvegarde la disposition actuelle puis verrouille icons.screen0.yaml

YAML="$HOME/.config/xfce4/desktop/icons.screen0.yaml"
BACKUP="$HOME/.config/xfce4/desktop/icons.screen0.yaml.good"

if [ ! -f "$YAML" ]; then
    echo "❌ Fichier introuvable : $YAML"
    exit 1
fi

sudo chattr -i "$YAML"
sleep 1
cp -f "$YAML" "$BACKUP"
sudo chattr +i "$YAML"

echo "✅ Position actuelle sauvegardée et verrouillée."
echo "   Backup : $BACKUP"
lsattr "$YAML"



sleep 99999
