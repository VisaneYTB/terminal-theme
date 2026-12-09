# Terminal Theme

Terminal Theme est un installateur interactif qui personnalise Zsh avec une bannière, des thèmes prédéfinis, des gradients, des couleurs et de nombreux styles de prompt.

Il fonctionne sous **Termux** et sur les principales distributions Linux : Ubuntu, Kali Linux, Debian, Fedora, Arch Linux et openSUSE.

Créé par [VisaneYTB](https://github.com/VisaneYTB).

## Fonctionnalités

- Thèmes prédéfinis avec aperçu et diaporama
- Bannières personnalisables : texte, police, tagline, gradient, cadre, animation et motifs
- Styles de prompt avec Git, durée des commandes, statut de sortie et virtualenv
- Paramètres Zsh : historique, plugins, complétion, éditeur, couleurs `ls` et alias
- Protection facultative contre `rm -rf`
- Mise à jour intégrée des plugins Oh My Zsh et de Terminal Theme
- Compatibilité avec les principaux émulateurs de terminal ANSI

## Prérequis

- Zsh
- Git
- Curl
- Bash pour lancer l’installation

Figlet, Toilet, Fastfetch, Aspell et les polices de bannière sont optionnels. Le script vérifie les paquets disponibles et installe les dépendances obligatoires lorsque le gestionnaire de paquets est pris en charge.

## Installation sous Termux

```bash
pkg install -y git curl bash

git clone https://github.com/VisaneYTB/terminal-theme.git
cd terminal-theme
bash install.sh
```

Fermez puis rouvrez Termux, ou lancez Zsh :

```bash
exec zsh
```

## Installation sur Ubuntu, Kali, Debian, Fedora, Arch ou openSUSE

```bash
git clone https://github.com/VisaneYTB/terminal-theme.git
cd terminal-theme
bash install.sh
```

Le script détecte automatiquement le gestionnaire de paquets :

- Debian/Ubuntu/Kali : `apt`
- Fedora : `dnf`
- Arch Linux : `pacman`
- openSUSE : `zypper`
- Termux : `pkg`

Si votre utilisateur n’est pas root, le script demande `sudo` lorsque nécessaire. Il peut aussi être lancé avec les droits root.

## Utilisation

Ouvrez le menu avec :

```bash
theme
```

Le menu principal contient 5 sections :

### 1. Thèmes prédéfinis

Sélectionnez un thème prêt à l’emploi parmi les styles Hacker, Kali, Matrix, Dracula, Nord, Gruvbox, Tokyo Night, Catppuccin, Cyberpunk, Retro Terminal et bien d’autres.

Chaque thème peut modifier :

- Le gradient de la bannière
- La forme du cadre
- Le style du prompt
- Le symbole du prompt
- Les couleurs utilisateur, hôte, chemin et Git

Choisissez `d` pour lancer un diaporama de tous les thèmes disponibles.

### 2. Banner

Configurez entièrement la bannière :

- Texte et casse
- Police ASCII
- Tagline ou citation aléatoire
- Ligne d’informations
- Gradient horizontal, vertical ou diagonal
- Forme du cadre
- Alignement
- Marges et padding
- Motif décoratif
- Effet scanline
- Largeur du cadre
- Animation au démarrage

### 3. Prompt

Configurez le prompt avec :

- Nom utilisateur
- Nom d’hôte
- Style
- Symbole
- Couleurs
- Chemin complet ou tronqué
- Heure
- Branche Git
- Git modifié
- Durée des commandes
- Virtualenv
- Jobs en arrière-plan
- Code de sortie
- Préfixe, suffixe et séparateur

### 4. Settings

Le menu Settings permet de configurer Zsh et les outils disponibles :

- Plugins interactifs
- Auto-`cd`
- Correction automatique
- Complétion insensible à la casse
- Mode Vi
- Historique et dédoublonnage
- Timestamp et partage d’historique
- Alias personnalisés et packs d’alias
- Couleurs `ls`
- Éditeur par défaut
- Terminal et propriétés spécifiques à Termux
- Messages de bienvenue
- Bannière après `clear`
- Notification des commandes longues
- Correction orthographique
- Protection de `rm`

Les paramètres dépendants de Termux sont automatiquement désactivés ou signalés comme non disponibles sur les autres systèmes.

### 5. Update

Cette section propose deux actions :

- Mettre à jour les plugins Zsh installés
- Mettre à jour Terminal Theme depuis le dépôt GitHub

Le programme vérifie le contenu téléchargé avant de l’exécuter. Vos réglages Zsh sont conservés pendant la mise à jour.

## Configuration

Les principaux fichiers sont enregistrés dans votre dossier utilisateur :

| Fichier | Utilisation |
|---|---|
| `~/.zshrc` | Configuration principale Zsh |
| `~/.terminal-theme.conf` | Paramètres du thème |
| `~/.terminal-theme.aliases` | Alias utilisateur |
| `~/.terminal-theme.quotes` | Citations personnalisées |
| `~/.terminal-theme.rmguard.zsh` | Protection optionnelle de `rm` |
| `~/.terminal-theme.installed.sh` | Copie utilisée pour détecter les mises à jour |

Une sauvegarde automatique de l’ancien `~/.zshrc` est créée avec un nom similaire à :

```text
~/.zshrc.backup.<timestamp>
```

## Mise à jour

### Depuis le menu

```bash
theme
```

Choisissez **5 — Update** puis :

- **1** pour mettre à jour les plugins
- **2** pour mettre à jour Terminal Theme

### Depuis Git

```bash
cd terminal-theme
git pull --ff-only
bash install.sh --update
```

L’option `--update` conserve les réglages déjà enregistrés et met à jour la configuration Zsh.

## Personnalisation manuelle

Vous pouvez modifier directement le fichier de configuration :

```bash
nano ~/.terminal-theme.conf
```

Chaque ligne utilise ce format :

```text
TT_TEXT=H4CK3R
TT_STYLE=box
TT_GRADIENT=fire
TT_SHAPE=lines
```

Appliquez ensuite les modifications en ouvrant `theme`, ou redémarrez Zsh :

```bash
exec zsh
```

## Termux

Sur Termux, Terminal Theme peut utiliser :

- Les palettes de couleurs Terminal
- Les propriétés du terminal
- Le type de curseur
- Les notifications de longues commandes
- Les informations batterie et batterie disponible

Sur les autres systèmes, ces options sont ignorées ou remplacées par des alternatives indépendantes du terminal.

## Dépannage

### La commande `theme` n’existe pas

Ajoutez le dossier utilisateur au `PATH` :

```bash
export PATH="$HOME/.local/bin:$PATH"
exec zsh
```

Vérifiez ensuite :

```bash
command -v theme
```

### Zsh n’est pas lancé

Changez le shell :

```bash
chsh -s "$(command -v zsh)"
```

Puis fermez et rouvrez complètement le terminal.

### Une police de bannière manque

Installez les paquets optionnels :

```bash
# Ubuntu, Kali, Debian
sudo apt install figlet toilet unzip

# Fedora
sudo dnf install figlet toilet unzip

# Arch Linux
sudo pacman -S figlet toilet unzip

# openSUSE
sudo zypper install figlet toilet unzip

# Termux
pkg install figlet toilet unzip
```

### Oh My Zsh ou les plugins sont absents

Relancez l’installation :

```bash
bash install.sh
```

Les répertoires seront complétés sans écraser les réglages existants.

### Couleurs ou caractères incomplets

Utilisez un émulateur compatible ANSI 256 couleurs et une police Unicode. Pour les styles Powerline, il est recommandé d’utiliser une Nerd Font.

## Désinstallation

Terminal Theme ne supprime pas automatiquement vos fichiers. Pour revenir à votre ancienne configuration Zsh :

```bash
cp ~/.zshrc.backup.* ~/.zshrc
```

Puis choisissez manuellement le shell d’origine :

```bash
chsh -s /bin/bash
```

Pour supprimer les fichiers générés :

```bash
rm -f ~/.terminal-theme.conf ~/.terminal-theme.aliases ~/.terminal-theme.quotes ~/.terminal-theme.rmguard.zsh
rm -rf ~/.terminal-theme.d ~/.terminal-theme.installed.sh ~/.termux-theme.installed.sh
```

## Mise à jour du README

Ce README décrit l’installation, les menus, la configuration, les mises à jour, le dépannage et la désinstallation de Terminal Theme sur Termux et Linux.

## Licence

MIT — voir [LICENSE](LICENSE).
