# Transformez votre bureau Ubuntu en environnement macOS Tahoe

![Bureau Tahoe sur Ubuntu 26.04](docs/assets/tahoe-desktop.webp)
*Bureau et centre de contrôle — Dock masquable Dash2Dock, flou du shell, icônes MacTahoe et réglages rapides Liquid Glass sur Ubuntu 26.04 (Wayland).*

![Réglages de GNOME au style Tahoe](docs/assets/tahoe-settings.webp)
*Fenêtres et réglages GTK — Barre latérale sombre, boutons de fenêtre à gauche et contrôles unifiés MacTahoe.*

[![Démonstration vidéo de Tahoe Kit (59 secondes)](docs/assets/demo-poster.webp)](docs/assets/demo.mp4)
*Démonstration en mouvement (59 s) — [Lire la vidéo (MP4)](docs/assets/demo.mp4) enregistrée sur Ubuntu 26.04 avec Tahoe Kit 0.2.0 : dock flottant, centre de contrôle Liquid Glass et réglages système.*

Installe un bureau **macOS Tahoe** complet sur **Ubuntu 26.04**, en une ligne,
avec retour à Ubuntu d'origine tout aussi simple.

> Projet non officiel, sans affiliation avec Apple. Les thèmes utilisés sont
> sous licence GPL-3 ; les fonds d'écran Apple ne sont jamais redistribués.
>
> English README: [README.en.md](README.en.md)

## Installation

```bash
curl -fsSL https://github.com/kiemaelise950-svg/Mac-kit/releases/latest/download/i \
  -o /tmp/tahoe && bash /tmp/tahoe
```

Le script télécharge un paquet versionné, **vérifie son SHA-256**, puis ouvre un
menu numéroté. Aucune commande à retenir.

### Ce que tu obtiens

| Composant | Détail |
|---|---|
| Thème GTK | MacTahoe (dark, accents, shell inclus) |
| Icônes | MacTahoe |
| Curseur | MacTahoe-dark |
| Dock | Dash2Dock Animated, bas, flottant, masquable au bord de l'écran |
| Flou | Blur my Shell — panneau et menus Liquid Glass |
| Réduction | Magic Lamp, intégré au dock |
| Réglages rapides | Quick Settings Tweaks |
| Lanceur | ULauncher + thème Liquid Glass (Super+Espace) |
| Navigateur | Thème Firefox façon Safari |
| Police | Inter installée, interface en Ubuntu Sans 11 (échelle 1.22) |
| Écran de connexion | GDM Tahoe |
| Fond | photo Tahoe fournie avec le kit (aucun fond Apple) |

### Profil appliqué par défaut

- Dock masquable, révélé par le bord inférieur, icônes arrondies et réduites.
- Panneau supérieur et menus en **Liquid Glass**.
- Curseur `MacTahoe-dark`, thème et icônes MacTahoe.
- Interface en **Ubuntu Sans 11**, échelle **1.22**, horloge 24 h avec date,
  pourcentage de batterie affiché.
- Boutons de fenêtre à gauche, double-clic sur le titre pour agrandir.
- ULauncher sur **Super+Espace** via un raccourci personnalisé.
- Fond d'écran photo Tahoe, appliqué aussi à l'écran de verrouillage.

L'échelle 1.22 correspond au profil de référence. Si tu préfères une taille
standard, lance simplement :

```bash
gsettings set org.gnome.desktop.interface text-scaling-factor 1.0
```

## Menu

```
1) Installer Tahoe complet (recommandé)
2) Installer Tahoe sans le GDM
3) Vérifier / réparer l'installation
4) Revenir à Ubuntu d'origine
5) Quitter
```

Si une installation a été interrompue, une entrée **Reprendre l'installation**
apparaît automatiquement à la place correspondant à la phase en échec. La
commande `tahoe resume` fait la même chose.

Chaque question a une valeur par défaut : **Entrée** suffit.

Après une action (installation, vérification, réparation, désinstallation), le
kit revient au menu. Seul **Quitter** ferme le programme ; les commandes
`tahoe install`, `tahoe verify`, etc. conservent leur code de retour pour les
scripts.

## Prérequis

- Ubuntu **26.04** (LTS), GNOME Shell **50**, Wayland
- ≈ **3 Go** libres en mode minimal, ≈ **5 Go** en mode complet (estimation)
- Accès réseau pour les composants absents du payload
- `sudo` pour les paquets, Timeshift et le GDM (demandé une seule fois)

Le kit mesure l'espace disponible sur `/`, `$HOME` et `/tmp`, affiche
« requis ≈ X Go · disponible Y Go » puis demande confirmation si l'espace
semble juste. Rien n'est bloqué d'office.

Si **Timeshift** est installé et configuré, le kit propose un snapshot avant
l'installation. S'il est absent, il propose de l'installer ; un échec ramène au
menu. Sans Timeshift (ou sans destination configurée), l'installation continue
sans snapshot.

Le script refuse de tourner en root et refuse les versions non supportées
(`--ignore-os` pour forcer, à tes risques).

## Sécurité et réversibilité

- `--dry-run` : affiche tout sans rien modifier, y compris l'état persistant.
- Chaque phase est idempotente : relancer ne casse rien.
- Avant de toucher aux réglages, le kit sauvegarde **uniquement les clés et
  fichiers qu'il modifie** dans `~/.local/share/tahoe-kit/backup/`.
- Le GDM d'origine est sauvegardé avant toute modification.
- `tahoe uninstall` restaure ce profil exact (thème, fond, raccourcis,
  Firefox, ULauncher) puis désactive les extensions du kit. Les installations
  antérieures sans sauvegarde reviennent au profil Ubuntu par défaut.
- Le mode (`normal`/`leger`) et les options sont conservés ; `tahoe repair` les
  respecte.
- Journal complet dans `~/.local/state/tahoe-kit/`.

Le timestamp `sudo` expire après 15 minutes : le kit le rafraîchit avant chaque
opération privilégiée. Sur une machine lente, une seconde demande peut donc
apparaître pendant la compilation du thème ou avant le GDM.

## Options

```
--dry-run      Afficher sans exécuter
--yes, -y      Valeurs par défaut, sans questions
--leger        Mode léger (RAM limitée)
--minimal      Une seule variante de thème (plus rapide)
--no-gdm       Ne pas toucher à l'écran de connexion
--ignore-os    Forcer sur une version non supportée
--debug        Mode trace
```

## Mode léger

Détecté automatiquement sous 6 Go de RAM, il peut aussi être activé avec
`--leger` :

- flou des applications désactivé (le dock reste flouté) ;
- une seule variante de thème compilée ;
- ULauncher optionnel.

## Dépannage

**La réduction de fenêtre ne marche pas.**
Magic Lamp a besoin de l'intégration Dash2Dock. Vérifie :

```bash
S=~/.local/share/gnome-shell/extensions/dash2dock-lite@icedman.github.com/schemas
gsettings --schemadir "$S" get org.gnome.shell.extensions.dash2dock-lite lamp-app-animation
```

Doit renvoyer `true`. Sinon : `tahoe repair`.

**Le GDM est redevenu celui d'Ubuntu après une mise à jour.**
`gnome-shell`/`gdm3` réécrivent le `.gresource`. Lance `tahoe repair`.

**Erreurs JS dans le journal.**

```bash
journalctl --user --since "10 minutes ago" | grep -i "JS ERROR"
```

Colle la sortie dans une issue GitHub avec le journal du kit.

## Développement

```bash
git clone https://github.com/kiemaelise950-svg/Mac-kit
cd tahoe-kit
./tests/shellcheck.sh
TAHOE_DEV_DIR="$PWD" ./i --help
./bin/tahoe --dry-run verify
```

Le paquet de release contient le dépôt à la racine (pas de dossier
intermédiaire) et un fichier `tahoe-kit.tar.gz.sha256`.

## Publication

```bash
# 1. Renseigner ton dépôt (remplace le placeholder)
./scripts/set-repo.sh moncompte/tahoe-kit

# 2. Construire et tester localement (optionnel mais recommandé)
./scripts/fetch-payload.sh
./scripts/build-release.sh
./tests/smoke.sh

# 3. Pousser un tag : la CI construit, teste et publie la release
git tag v0.2.2
git push origin v0.2.2
```

Le workflow `.github/workflows/release.yml` refuse de publier si le placeholder
`kiemaelise950-svg/Mac-kit` est encore présent, si le tag ne correspond pas à `VERSION`,
ou si le smoke test échoue. Il publie `i`, `tahoe-kit.tar.gz` et
`tahoe-kit.tar.gz.sha256`, puis retélécharge la release publique pour la tester.

Publication manuelle (secours) :

```bash
gh release create v0.2.2 dist/tahoe-kit.tar.gz \
  dist/tahoe-kit.tar.gz.sha256 dist/i \
  --title "Tahoe Kit 0.2.2" --notes-file CHANGELOG.md
```

Puis dans **Settings → Pages**, choisir la branche `main` et le dossier
`/docs` : la page avec la ligne unique et le bouton « Copier » est prête.

Pour tester le bootstrap sans publier, ou pour l'héberger toi-même :

```bash
# sert le contenu de dist/ en local
python3 -m http.server 8765 --directory dist

# dans un autre terminal
TAHOE_BASE_URL=http://127.0.0.1:8765 TAHOE_HOME=/tmp/tahoe-test bash ./i --version
```

## Tests

- `bash -n` + `shellcheck` automatiquement en CI (`.github/workflows/ci.yml`).
- `./tests/smoke.sh` : teste la vraie chaîne `i` → tarball → SHA-256 →
  extraction → `--version`, puis les zips du payload.
- `./bin/tahoe verify` sur une machine déjà thémée.
- `./bin/tahoe --dry-run --yes install` pour valider les 9 phases sans écrire.
- Test réel dans une VM Ubuntu 26.04 vierge avant chaque release.

## Licence

GPL-3.0 — voir `LICENSE` et `NOTICE` pour les crédits des composants.
