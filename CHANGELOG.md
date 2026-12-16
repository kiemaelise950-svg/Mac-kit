# Changelog

Toutes les versions notables de Tahoe Kit.

## [0.2.2] — 2026-12-16

Version « expérience » : moins de blocages, un menu persistant et un fond
d'écran fourni.

### Ajouté

- Snapshot Timeshift conditionnel : proposé uniquement si Timeshift est
  installé et configuré. S'il est absent, le kit propose de l'installer ; un
  échec ramène au menu sans quitter. Un snapshot impossible n'interrompt pas
  l'installation.
- Récapitulatif disque « requis ≈ X Go · disponible Y Go », mesuré sur `/`,
  `$HOME` et `/tmp`. Si l'espace semble insuffisant, l'utilisateur peut
  continuer après confirmation.

### Modifié

- Le menu reste ouvert après chaque action ; seul **Quitter** ferme le kit.
  Les actions tournent dans un sous-shell, donc une annulation ou un échec
  revient au menu.
- Le fond d'écran n'est plus généré avec ImageMagick : une photo Tahoe 4K
  fournie avec le kit est copiée et appliquée (bureau clair, sombre et écran
  de verrouillage). `imagemagick` quitte les dépendances.
- Le mode léger est annoncé « sous 6 Go de RAM », en accord avec le seuil réel.

### Corrigé

- Choisir « Toutes » les variantes de thème ne termine plus le script avec
  « phase : terminé » : `choose_options` renvoie explicitement 0.

## [0.2.1] — 2026-12-16

### Corrigé

- Mode minimal : le thème MacTahoe n'est plus déclaré absent alors qu'il est
  installé sous le nom `MacTahoe-Dark-blue`. Un alias `MacTahoe-Dark` est créé
  vers la variante réellement compilée, ce qui débloque les phases suivantes
  (icônes, extensions, réglages, fond d'écran, GDM).

## [0.2.0] — 2026-12-15

Version « reliable » : la ligne unique peut être construite et testée de bout en
bout sans dépendre du profil de la machine de développement.

### Ajouté

- `scripts/fetch-payload.sh` 100 % autonome : clone les dépôts aux commits
  épinglés, compile GTK4 depuis les sources, extrait Firefox et ULauncher.
- Extensions GNOME téléchargées par `version_tag` + SHA-256, et vérifiées avant
  installation ; plus de « dernière version compatible » implicite.
- Workflow `release.yml` : build, smoke test local, publication des assets et
  smoke test de la release publique sur tag `v*`.
- `tests/smoke.sh` : télécharge `i`, vérifie le SHA-256, extrait, lance
  `--version` / `--help` et recontrôle les zips du payload.
- `tests/backup.sh` : test de la sauvegarde/restauration avec `gsettings`,
  `dconf` et `gnome-extensions` simulés, sans toucher au profil réel.
- CI : `shellcheck -x`, test de sauvegarde et smoke test en plus du build.
- `lib/backup.sh` : sauvegarde ciblée des clés gsettings/dconf et des fichiers
  touchés (Firefox, ULauncher), avec manifeste.
- `uninstall` restaure le profil exact d'avant l'installation quand une
  sauvegarde existe ; sinon, revenir au profil Ubuntu reste le fallback.
- État persistant : mode (`normal`/`leger`), options, phase en cours.
- Reprise d'une installation interrompue (menu + action `resume`).
- `repair` respecte le mode et les options enregistrés.
- Message de déconnexion/reconnexion systématique, même avec `--no-gdm`.
- Rafraîchissement de `sudo` avant chaque opération privilégiée.
- Liens GTK4 relatifs : le payload fonctionne pour n'importe quel `$HOME`.

### Corrigé

- `--dry-run` n'écrit plus l'état persistant et n'appelle plus `gsettings` en
  direct depuis `wallpaper.sh`.
- `repair` ne perd plus le mode léger.
- Nettoyage ULauncher / Firefox plus complet à la désinstallation.

### Limites connues

- Ubuntu 26.04 uniquement.
- Interface CLI en français seulement (README anglais fourni).
- Captures d'écran et GIF encore à ajouter après le test VM.

## [0.1.0] — 2026-12-14

Première version fonctionnelle.

### Ajouté

- Menu CLI numéroté (installer, vérifier/réparer, désinstaller, quitter).
- Préflight : Ubuntu 26.04, GNOME 50, Wayland, disque, RAM, GPU, réseau.
- Installation MacTahoe GTK + shell, icônes, police Inter.
- Extensions : user-theme, Blur my Shell, Dash2Dock, Magic Lamp, Quick Settings Tweaks.
- Réglages : thème, boutons à gauche, dconf, GTK4, Super+Espace.
- Profil par défaut aligné sur la machine de référence : dock masquable,
  panneau et menus Liquid Glass, curseur `MacTahoe-dark`, police
  Ubuntu Sans 11 (échelle 1.22), horloge 24 h, batterie en %.
- Raccourci ULauncher `Super+Espace` (raccourci personnalisé GNOME).
- Intégration Magic Lamp ↔ Dash2Dock (`lamp-app-animation`).
- Thème ULauncher Liquid Glass + autostart.
- Thème Firefox façon Safari (snap + deb).
- Fond d'écran généré localement (jour/nuit).
- GDM Tahoe avec sauvegarde et restauration.
- Mode léger (4 Go de RAM), `--minimal`, `--dry-run`.
- Doctor avec score, `repair`, `uninstall`.
- Bootstrap `i` avec vérification SHA-256.
- `scripts/fetch-payload.sh` : extensions EGO, GTK4, Firefox, ULauncher vendorisés.
- `scripts/set-repo.sh` pour configurer le dépôt GitHub en une commande.
- Script de release `scripts/build-release.sh`.
- Bootstrap testable localement via `TAHOE_BASE_URL`.

### Limites connues

- Ubuntu 26.04 uniquement.
- Pas encore de mode hors-ligne complet (payload à vendoriser).
- Interface en français seulement.
