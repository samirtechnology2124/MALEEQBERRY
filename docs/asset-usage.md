# Lookbook Asset Catalogue

MALEEQBERRY bundles local fashion JPEGs in `assets/images/lookbook/`. All image access uses Flutter assets; the app does not fetch images from the network. The grid builds images lazily and uses a contained image view with a local fallback if an asset cannot be decoded.

| Category folder | Entries |
|---|---:|
| ankara | 4 |
| aso_ebi | 3 |
| casual | 3 |
| childrens_styles | 3 |
| dresses | 3 |
| kaftans | 3 |
| mens_styles | 3 |
| office | 3 |
| skirts_blouses | 3 |
| traditional | 3 |
| wedding | 3 |
| **Total** | **34** |

Asset filenames and category folders are mapped in the local catalogue in `lib/src/screens/home_shell.dart`. Each supplied image is represented; the additional Ankara full-length feature is included. Categories, text search, local SQLite favourites, and image details are available. The source folders also contain `.gitkeep` files, which are not images.

The owner should confirm image usage rights and review visual presentation on target Android devices before store submission.
