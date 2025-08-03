# Golf Training App

Application Flutter pour l'entraînement au golf, spécialement conçue pour les approches de moins de 50m.

## 🏌️ Description

Cette application utilise une architecture Clean Architecture pour offrir une expérience utilisateur optimale pour les golfeurs qui souhaitent améliorer leur jeu d'approche.

## 📁 Structure du Projet

```
lib/
├── main.dart                 # Point d'entrée de l'application
├── core/                     # Couche core (thème, constantes)
│   ├── theme/
│   │   └── app_theme.dart    # Thème golf personnalisé
│   └── constants/
│       └── app_constants.dart # Constantes de l'application
├── features/                 # Fonctionnalités
│   └── home/
│       └── pages/
│           ├── home_page.dart # Page d'accueil
│           └── components_test_page.dart # Page de test des composants
└── shared/                   # Éléments partagés
    └── widgets/
        ├── golf_card.dart    # Widget carte golf réutilisable
        └── stat_widget.dart  # Widget statistiques
```

## 🎨 Thème Golf

L'application utilise une palette de couleurs inspirée du golf :
- **Golf Green** (#1B4D3E) : Couleur principale
- **Mint Green** (#7ED7C1) : Couleur d'accent
- **Azure Blue** (#4A90E2) : Couleur secondaire
- **Sunny Yellow** (#FFD93D) : Couleur d'alerte
- **Pearl Gray** (#F8F9FA) : Couleur de fond

## 🚀 Installation et Lancement

1. **Cloner le projet** :
   ```bash
   git clone [url-du-repo]
   cd golf_training_app
   ```

2. **Installer les dépendances** :
   ```bash
   flutter pub get
   ```

3. **Lancer l'application** :
   ```bash
   flutter run
   ```

## 📦 Dépendances

- **go_router** : Navigation entre les pages
- **flutter_riverpod** : Gestion d'état
- **google_fonts** : Polices personnalisées
- **flutter_animate** : Animations fluides
- **cupertino_icons** : Icônes iOS

## ✅ Étape 1 - Projet de Base

- ✅ Structure Clean Architecture créée
- ✅ pubspec.yaml configuré avec dépendances minimales
- ✅ Page d'accueil avec thème golf
- ✅ Navigation basique avec go_router
- ✅ Widgets partagés (GolfCard)

## ✅ Étape 2 - Composants UI avec Tests Visuels

- ✅ Dépendances UI ajoutées (google_fonts, flutter_animate)
- ✅ GolfCard refactorisé avec design moderne
- ✅ StatWidget créé pour affichage des statistiques
- ✅ Page de test des composants (ComponentsTestPage)
- ✅ Navigation étendue avec route /test-components
- ✅ Couleur pearlGray ajoutée au thème
- ✅ Tests visuels intégrés avec checklist

## 🔄 Prochaines Étapes

- [ ] Étape 3 : Fonctionnalités d'entraînement
- [ ] Étape 4 : Système de scoring
- [ ] Étape 5 : Statistiques et analytics
- [ ] Étape 6 : Intégration Firebase

## 🛠️ Développement

L'application est développée avec Flutter et suit les meilleures pratiques de Clean Architecture pour une maintenance et une évolutivité optimales.
