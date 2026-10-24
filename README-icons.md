# 🖥️ Fix icônes bureau XFCE — Kali Linux

## Contexte

Après une mise à jour xfdesktop 4.20, les icônes du bureau se remettent en bordel
à chaque logoff/login ou reboot. Cause : xfdesktop régénère `icons.screen0.yaml`
quand il ne reconnaît pas la config moniteur (ex: DP-2 éteint au boot).

Fix appliqué : verrouillage du fichier yaml avec `chattr +i` pour empêcher
xfdesktop de l'écraser.

---

## Fichier concerné

```
~/.config/xfce4/desktop/icons.screen0.yaml
```

---

## Scripts

### 🔒 lock-icons.sh
**Quand l'utiliser** : dès que tes icônes sont bien placées.

Ce qu'il fait :
1. Déverrouille temporairement le fichier
2. Sauvegarde l'état actuel dans `icons.screen0.yaml.good`
3. Reverrouille avec `chattr +i`

```bash
bash ~/Desktop/lock-icons.sh
```

---

### 🔓 unlock-icons.sh
**Quand l'utiliser** : quand les icônes sont repartis en bordel.

Ce qu'il fait :
1. Déverrouille le fichier
2. Restaure depuis le backup `icons.screen0.yaml.good`
3. Reverrouille
4. Reload xfdesktop

```bash
bash ~/Desktop/unlock-icons.sh
```

---

## Cas particulier — 2 moniteurs (DP-1 + DP-2)

Si tu rallumes DP-2 et que les icônes partent en bordel :

1. Arrange tes icônes comme tu veux (les deux écrans allumés)
2. Lance `lock-icons.sh` pour sauvegarder le nouvel état
3. C'est bon pour les deux configs

---

## Vérifier l'état du verrou manuellement

```bash
lsattr ~/.config/xfce4/desktop/icons.screen0.yaml
```

- `----i---` → verrouillé ✅
- `---------` → déverrouillé ⚠️
