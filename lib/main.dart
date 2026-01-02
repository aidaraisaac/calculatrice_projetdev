import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatriceApp());
}

class CalculatriceApp extends StatelessWidget {
  const CalculatriceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculatrice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatriceScreen(),
    );
  }
}

class CalculatriceScreen extends StatefulWidget {
  const CalculatriceScreen({Key? key}) : super(key: key);

  @override
  State<CalculatriceScreen> createState() => _CalculatriceScreenState();
}

class _CalculatriceScreenState extends State<CalculatriceScreen> {
  // Variables pour gérer l'état de la calculatrice
  String affichage = '0'; // Affichage principal (résultat)
  String operationEnCours = ''; // Opération affichée en petit
  double? premierNombre; // Premier nombre de l'opération
  String? operateur; // Opérateur sélectionné (+, -, ×, ÷, %)
  bool nouvelleOperation = true; // Indique si on démarre une nouvelle saisie

  /// Fonction principale appelée lors d'un appui sur un bouton
  /// Gère tous les types de boutons : chiffres, opérateurs, actions
  void onBoutonAppuye(String valeur) {
    setState(() {
      switch (valeur) {
        case 'C':
          // Réinitialise complètement la calculatrice
          reinitialiser();
          break;

        case '=':
          // Calcule et affiche le résultat final
          calculerResultat();
          break;

        case '+':
        case '-':
        case '×':
        case '÷':
        case '%':
          // Gère les opérateurs mathématiques
          gererOperateur(valeur);
          break;

        case '.':
          // Ajoute un point décimal si possible
          ajouterDecimale();
          break;

        case '+/-':
          // Change le signe du nombre affiché (positif ↔ négatif)
          changerSigne();
          break;

        default:
          // Ajoute un chiffre à l'affichage
          ajouterChiffre(valeur);
          break;
      }
    });
  }

  /// Réinitialise toutes les valeurs de la calculatrice
  void reinitialiser() {
    affichage = '0';
    operationEnCours = '';
    premierNombre = null;
    operateur = null;
    nouvelleOperation = true;
  }

  /// Ajoute un chiffre à l'affichage actuel
  void ajouterChiffre(String chiffre) {
    if (nouvelleOperation || affichage == '0') {
      affichage = chiffre;
      nouvelleOperation = false;
    } else {
      affichage += chiffre;
    }
  }

  /// Ajoute un point décimal si aucun n'existe déjà
  void ajouterDecimale() {
    if (nouvelleOperation) {
      affichage = '0.';
      nouvelleOperation = false;
    } else if (!affichage.contains('.')) {
      affichage += '.';
    }
  }

  /// Change le signe du nombre affiché (positif ↔ négatif)
  /// Exemple : 5 devient -5, et -5 devient 5
  void changerSigne() {
    if (affichage == '0') return;
    
    double valeur = double.tryParse(affichage) ?? 0;
    valeur = -valeur;
    
    // Formate le résultat : supprime les décimales inutiles (.0)
    if (valeur == valeur.toInt()) {
      affichage = valeur.toInt().toString();
    } else {
      affichage = valeur.toString();
    }
  }

  /// Gère la sélection d'un opérateur mathématique
  /// Si une opération est déjà en cours, calcule d'abord le résultat intermédiaire
  void gererOperateur(String nouvelOperateur) {
    if (premierNombre != null && operateur != null && !nouvelleOperation) {
      // Si une opération est déjà en cours, on calcule le résultat intermédiaire
      calculerResultat();
    }

    premierNombre = double.tryParse(affichage) ?? 0;
    operateur = nouvelOperateur;
    operationEnCours = '$affichage $nouvelOperateur';
    nouvelleOperation = true;
  }

  /// Effectue le calcul final selon l'opérateur sélectionné
  /// Le bouton % est implémenté comme opération MODULO (reste de la division)
  /// Exemple : 10 % 3 = 1 (car 10 ÷ 3 = 3 reste 1)
  void calculerResultat() {
    if (premierNombre == null || operateur == null) return;

    double secondNombre = double.tryParse(affichage) ?? 0;
    double resultat = 0;

    // Effectue l'opération selon l'opérateur
    switch (operateur) {
      case '+':
        resultat = premierNombre! + secondNombre;
        break;
      case '-':
        resultat = premierNombre! - secondNombre;
        break;
      case '×':
        resultat = premierNombre! * secondNombre;
        break;
      case '÷':
        if (secondNombre != 0) {
          resultat = premierNombre! / secondNombre;
        } else {
          affichage = 'Erreur';
          operationEnCours = 'Division par zéro';
          premierNombre = null;
          operateur = null;
          nouvelleOperation = true;
          return;
        }
        break;
      case '%':
        // Implémentation du MODULO : reste de la division entière
        // Exemple : 17 % 5 = 2 (17 = 5×3 + 2)
        resultat = premierNombre! % secondNombre;
        break;
    }

    // Mise à jour de l'affichage avec le résultat
    operationEnCours = '$premierNombre $operateur $secondNombre';
    
    // Formate le résultat : supprime les décimales inutiles (.0)
    if (resultat == resultat.toInt()) {
      affichage = resultat.toInt().toString();
    } else {
      affichage = resultat.toStringAsFixed(8).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
    }

    premierNombre = resultat;
    operateur = null;
    nouvelleOperation = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Zone d'affichage (résultat et opération)
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Affichage de l'opération en cours (petit texte)
                    Text(
                      operationEnCours,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white60,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Affichage du résultat (grand texte)
                    Text(
                      affichage,
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // Zone des boutons (clavier)
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // Colonne gauche : tous les boutons sauf les opérateurs de droite
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          // Première ligne : C, %, ÷
                          Expanded(
                            child: Row(
                              children: [
                                _buildBouton('C', couleurSpeciale: Colors.grey[700]!),
                                _buildBouton('%', couleurSpeciale: Colors.grey[700]!),
                                _buildBouton('÷', couleurSpeciale: Colors.orange),
                              ],
                            ),
                          ),
                          // Deuxième ligne : 7, 8, 9
                          Expanded(
                            child: Row(
                              children: [
                                _buildBouton('7'),
                                _buildBouton('8'),
                                _buildBouton('9'),
                              ],
                            ),
                          ),
                          // Troisième ligne : 4, 5, 6
                          Expanded(
                            child: Row(
                              children: [
                                _buildBouton('4'),
                                _buildBouton('5'),
                                _buildBouton('6'),
                              ],
                            ),
                          ),
                          // Quatrième ligne : 1, 2, 3
                          Expanded(
                            child: Row(
                              children: [
                                _buildBouton('1'),
                                _buildBouton('2'),
                                _buildBouton('3'),
                              ],
                            ),
                          ),
                          // Cinquième ligne : +/-, 0, .
                          Expanded(
                            child: Row(
                              children: [
                                _buildBouton('+/-'),
                                _buildBouton('0'),
                                _buildBouton('.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Colonne droite : opérateurs (×, -, +, =)
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          _buildBouton('×', couleurSpeciale: Colors.orange),
                          _buildBouton('-', couleurSpeciale: Colors.orange),
                          _buildBouton('+', couleurSpeciale: Colors.orange),
                          _buildBoutonDouble('=', couleurSpeciale: Colors.orange),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un bouton de la calculatrice
  /// [texte] : le texte affiché sur le bouton
  /// [couleurSpeciale] : couleur personnalisée (orange pour opérateurs, gris pour C et %)
  Widget _buildBouton(String texte, {Color? couleurSpeciale}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        child: AspectRatio(
          aspectRatio: 1, // Ratio 1:1 pour des boutons parfaitement ronds
          child: ElevatedButton(
            onPressed: () => onBoutonAppuye(texte),
            style: ElevatedButton.styleFrom(
              backgroundColor: couleurSpeciale ?? Colors.grey[850],
              shape: const CircleBorder(), // Forme circulaire
              padding: EdgeInsets.zero,
            ),
            child: Text(
              texte,
              style: const TextStyle(
                fontSize: 28,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Construit un bouton double hauteur (pour le bouton =)
  /// [texte] : le texte affiché sur le bouton
  /// [couleurSpeciale] : couleur personnalisée
  Widget _buildBoutonDouble(String texte, {Color? couleurSpeciale}) {
    return Expanded(
      flex: 2,
      child: Container(
        margin: const EdgeInsets.all(6),
        child: ElevatedButton(
          onPressed: () => onBoutonAppuye(texte),
          style: ElevatedButton.styleFrom(
            backgroundColor: couleurSpeciale ?? Colors.grey[850],
            shape: const StadiumBorder(), // Forme ovale verticale
            padding: EdgeInsets.zero,
          ),
          child: Text(
            texte,
            style: const TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}