# Informatique

Collection de prompts exceptionnels pour le travail académique en informatique.

## Domaines de Recherche
- Intelligence Artificielle
- Apprentissage Automatique
- Science des Données
- Génie Logiciel
- Vision par Ordinateur
- Traitement du Langage Naturel
- Cybersécurité
- Interaction Homme-Machine
- Algorithmes et Structures de Données
- Systèmes Distribués

## Catégories de Prompts
- Revue de Littérature
- Propositions de Recherche
- Rédaction Technique
- Documentation de Code
- Conception d'Expériences
- Analyse de Données
- Évaluations d'Articles
- Reproductibilité

### Comparer le calcul du score F1 dans un article et son code

**Tags:** `Apprentissage Automatique` | `Reproductibilité`

**Description:** Vérifiez les conditions de calcul du score F1 avant de reproduire une expérience.

**Prompt:**
```
Extrait de l’article et tableau des résultats : [coller ici]
Code d’évaluation et configuration : [coller ici]

Compare le découpage des données, les étiquettes des classes, le seuil de décision et la moyenne du score F1 (micro, macro ou pondérée).
Crée une ligne de tableau par point. Cite le passage et la ligne de code. Indique si les deux concordent, divergent ou si les preuves manquent.
Propose un test minimal qui révèle la première divergence. Demande les éléments manquants. N’invente aucun score et ne prétends pas avoir exécuté le code.
```
