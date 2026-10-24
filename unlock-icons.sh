#!/bin/bash
# unlock-icons.sh — Déverrouille icons.screen0.yaml pour permettre à XFCE d'enregistrer les nouvelles positions

YAML="$HOME/.config/xfce4/desktop/icons.screen0.yaml"

if [ ! -f "$YAML" ]; then
    echo "❌ Fichier introuvable : $YAML"
    exit 1
fi

sudo chattr -i "$YAML"

echo "🔓 Icônes déverrouillées."
echo "Place les icônes comme tu veux, puis lance LOCK."
lsattr "$YAML"


sleep 9999
