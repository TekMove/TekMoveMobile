# TekMove Mobile : application iOS d'ECCSYS

Application iPhone de l'espace étudiant d'ECCSYS (École Continentale du Code et des Systèmes), école fictive. Elle utilise la même API que la plateforme web [TekMove](https://github.com/TekMove/TekMove) : un vœu saisi sur l'une apparaît sur l'autre.

> Projet pédagogique : partenariats fictifs. Les universités sont réelles, les accords d'échange ne le sont pas.

## Fonctionnalités

| Fonctionnalité | État |
|---|---|
| Catalogue des 100 destinations, recherche et filtres (continent, pays, langue, niveau d'anglais, coût de la vie) | Disponible |
| Fiche destination : photos créditées, présentation, coût de la vie, conditions d'accès, infos pratiques, sources | Disponible |
| Consultation du catalogue hors connexion | Disponible |
| Connexion, session conservée, dossier de l'étudiant | Disponible |
| Carte du monde, saisie des vœux, résultat avec explication, notification de publication | À venir |

## Prérequis

- macOS avec **Xcode 26.2** et le simulateur **iOS 26.2**.
- L'API TekMove lancée en local : voir le README du dépôt [TekMove](https://github.com/TekMove/TekMove) (`docker compose up`).

## Lancer l'application

1. Démarrez l'API TekMove. Par défaut, l'application l'appelle sur `http://localhost:3000`.
2. Ouvrez `TekMove/TekMove.xcodeproj` dans Xcode.
3. Choisissez un simulateur iPhone (par exemple iPhone 17 Pro), puis lancez avec **⌘R**.

Le simulateur partage le réseau du Mac : `localhost` désigne donc l'API lancée sur le Mac.

Pour vous connecter, utilisez un compte étudiant de la base de démonstration, par exemple `student1@eccsys.com`. Si `STUDENT_PASSWORD_SECRET` est défini dans le `.env` de l'API, le mot de passe s'obtient dans le dossier `back-end` du dépôt TekMove :

```bash
npm run student:password -- student1@eccsys.com
```

### Changer l'adresse de l'API

Trois méthodes, de la plus prioritaire à la moins prioritaire :

1. La variable d'environnement `TEKMOVE_API_BASE_URL` du schéma Xcode (**Product › Scheme › Edit Scheme › Run › Arguments**).
2. Le réglage de build `TEKMOVE_API_BASE_URL` de la cible `TekMove`.
3. Sinon, `http://localhost:3000`.

L'argument de lancement `-reset-state` vide le cache du catalogue et la session au démarrage.

## Tests

Tous les tests (logique et interface) se lancent en une commande :

```bash
xcodebuild test -project TekMove/TekMove.xcodeproj -scheme TekMove -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

- **Tests de logique** (`TekMoveTests`, Swift Testing) : décodage de l'API, filtres, libellés et formats, client HTTP, cache hors connexion, session, polices.
- **Tests d'interface** (`TekMoveUITests`, XCTest), un fichier par fonctionnalité (`CatalogUITests`, `AccountUITests`) : serveur injoignable, erreurs du formulaire de connexion, audit d'accessibilité automatique d'Apple sur chaque écran testé.
- **Parcours sur une vraie API** (dans ces mêmes fichiers) : catalogue, recherche, filtres, fiche, connexion et dossier, avec audit d'accessibilité. Ces tests sont ignorés si aucune API n'est indiquée. Pour les lancer :

```bash
TEST_RUNNER_TEKMOVE_UITEST_API=http://localhost:3000 TEST_RUNNER_TEKMOVE_UITEST_PASSWORD='<mot de passe de student1>' xcodebuild test -project TekMove/TekMove.xcodeproj -scheme TekMove -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Pour lancer un seul test, ajoutez par exemple `-only-testing:TekMoveTests/DestinationFiltersTests`.

## Style du code

Le code est formaté avec `swift-format`, fourni avec Xcode (configuration dans `.swift-format`) :

```bash
xcrun swift-format lint --strict -r TekMove/TekMove TekMove/TekMoveTests TekMove/TekMoveUITests
```

Pour corriger automatiquement :

```bash
xcrun swift-format format -i -r TekMove/TekMove TekMove/TekMoveTests TekMove/TekMoveUITests
```

## Architecture

Application SwiftUI native, sans dépendance externe. Le code de l'application est dans `TekMove/TekMove/` :

| Dossier | Rôle |
|---|---|
| `App/` | Point d'entrée, onglets |
| `Core/API/` | Client HTTP, erreurs traduites en français, configuration de l'URL |
| `Core/Models/` | Modèles décodés depuis l'API |
| `Core/Catalog/` | Chargement du catalogue, cache hors connexion, filtres |
| `Core/Session/` | Connexion, session, validation du formulaire |
| `Core/Formatting/` | Libellés français (pays, langues, critères) et formats (euros, dates, paliers d'anglais) |
| `DesignSystem/` | Couleurs, polices, boutons et composants de la charte ECCSYS |
| `Features/` | Écrans : catalogue, fiche destination, espace étudiant |

- **Session** : l'API pose un cookie de session `httpOnly`, conservé par `HTTPCookieStorage` comme dans un navigateur.
- **Hors connexion** : le dernier catalogue reçu est enregistré dans `Application Support/TekMove/catalog.json`, et les photos restent dans le cache HTTP. Sans réseau, l'application affiche ces données avec leur date.

## Accessibilité

- Prise en charge de VoiceOver et du texte dynamique, y compris les tailles d'accessibilité.
- Zones tactiles d'au moins 44 pt.
- Couleurs de la charte, avec des contrastes d'au moins 4,5:1.
- Information jamais portée par la seule couleur.

Les tests d'interface lancent l'audit d'accessibilité d'Apple (`performAccessibilityAudit`) sur chaque écran testé. Un seul cas est ignoré : le contraste mesuré sous la barre d'onglets translucide d'iOS 26, que le texte ne fait que traverser pendant le défilement. Ce cas reste tracé dans le rapport « Audit d'accessibilité » joint à chaque test.

## Polices et images

- [Inter](https://github.com/rsms/inter) et [Montserrat](https://github.com/JulietaUla/Montserrat), sous licence SIL Open Font License 1.1 (textes dans `TekMove/TekMove/Resources/Fonts/`).
- Les photos des universités viennent de Wikimedia Commons. Leur auteur et leur licence sont affichés sous chaque photo.
