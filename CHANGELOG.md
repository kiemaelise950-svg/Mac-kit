# Changelog

Toutes les versions notables de Tahoe Kit.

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
