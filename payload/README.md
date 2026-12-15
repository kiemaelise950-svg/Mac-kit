# payload/

Contenu vendorisé du paquet de release. Ce dossier n'est **pas** versionné.

Remplis-le avec :

```bash
./scripts/fetch-payload.sh
```

Arborescence produite :

```
payload/
├── extensions/
│   ├── <uuid>-v<version>.zip     # zips épinglés
│   └── manifest.tsv              # uuid, version, sha256
├── gtk-4.0/                      # overrides libadwaita MacTahoe
├── firefox/chrome/               # userChrome.css + userContent.css
├── ulauncher/
│   ├── ulauncher_5.16.3_all.deb
│   └── themes/                   # liquid-glass-dark / light
└── README.md
```

Le payload est reconstruit de façon autonome (aucune dépendance à `$HOME`) par
le script ci-dessus, à partir des commits et versions épinglés dans
`manifest.lock`. Ensuite :

```bash
./scripts/build-release.sh
./tests/smoke.sh
```
