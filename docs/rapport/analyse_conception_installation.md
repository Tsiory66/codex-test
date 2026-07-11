# Gestion de Bibliothèque — CNAM NFA019

## 1. Analyse des besoins
| Besoin fonctionnel | Classes associées | Attributs principaux | Méthodes |
|---|---|---|---|
| CRUD clients / adhérents | Client, ClientDAO, ClientController, ClientsPanel | idClient, nom, prenom, email, telephone | create, findAll, search, update, delete, enregistrer |
| CRUD livres avec statut | Livre, LivreDAO, LivreController, LivresPanel | idLivre, isbn, titre, auteur, disponible | create, findAll, findAvailable, search, update, delete |
| Emprunt d'un livre disponible | Emprunt, EmpruntDAO, EmpruntController, GestionEmpruntsPanel | idEmprunt, idClient, idLivre, dateEmprunt | emprunter, updateDisponibilite(false) |
| Retour d'un livre | EmpruntDAO, LivreDAO | dateRetourEffective, disponible | retourner, updateDisponibilite(true) |
| Historique et emprunts en cours | EmpruntDAO, GestionEmpruntsPanel | clientNomComplet, livreTitre, dates | findEnCours, findHistorique |

## 2. Dictionnaire de données et MERISE
| Code | Libellé | Type | Longueur | Contraintes |
|---|---|---:|---:|---|
| id_client | Identifiant client | INT | 11 | PK, auto-incrément |
| nom | Nom client | VARCHAR | 50 | NOT NULL |
| prenom | Prénom client | VARCHAR | 50 | NOT NULL |
| email | Email client | VARCHAR | 100 | UNIQUE, NOT NULL |
| telephone | Téléphone client | VARCHAR | 20 | NULL |
| id_livre | Identifiant livre | INT | 11 | PK, auto-incrément |
| isbn | ISBN | VARCHAR | 20 | UNIQUE, NOT NULL |
| titre | Titre | VARCHAR | 150 | NOT NULL |
| auteur | Auteur | VARCHAR | 100 | NOT NULL |
| disponible | Statut disponibilité | BOOLEAN | 1 | DEFAULT TRUE |
| id_emprunt | Identifiant emprunt | INT | 11 | PK, auto-incrément |
| date_emprunt | Date d'emprunt | DATE | - | NOT NULL |
| date_retour_effective | Date réelle de retour | DATE | - | NULL |

### MCD rédigé
Un CLIENT peut réaliser zéro à plusieurs EMPRUNTS. Un EMPRUNT concerne exactement un CLIENT. Un LIVRE peut être concerné par zéro à plusieurs EMPRUNTS dans l'historique, mais au maximum un emprunt en cours grâce au contrôle métier de disponibilité. Un EMPRUNT concerne exactement un LIVRE.

### MLD
CLIENT(id_client, nom, prenom, email, telephone)
LIVRE(id_livre, isbn, titre, auteur, disponible)
EMPRUNT(id_emprunt, #id_client, #id_livre, date_emprunt, date_retour_effective)

### MPD
Voir `sql/bibliotheque_db.sql`.

## 3. UML
Les codes PlantUML sont fournis dans `docs/uml` : use case, classes, activités emprunt et retour.

## 4. Guide d'installation et d'exécution
1. Installer JDK 17 ou supérieur, MySQL 8, Maven 3.9+, puis un IDE comme IntelliJ IDEA, Eclipse ou VS Code.
2. Créer la base : `mysql -u root -p < sql/bibliotheque_db.sql`.
3. Adapter `src/main/resources/database.properties` ou lancer avec `-Ddb.user=... -Ddb.password=...`.
4. Compiler : `mvn clean package`.
5. Exécuter : `java -jar target/Application_Bibliotheque.jar`.

### Problèmes fréquents
- `No suitable driver`: vérifier la dépendance `mysql-connector-j` et reconstruire le jar Maven Shade.
- `Access denied`: corriger utilisateur, mot de passe et droits MySQL.
- Erreur de clés étrangères : insérer d'abord les clients et livres avant les emprunts.
- Livre indisponible : retourner l'emprunt en cours avant de créer un nouvel emprunt.

## 5. Organisation du rendu CNAM
DEVOIR_NFA019_GÉRANT_BIBLIOTHEQUE/
- 01_Rapport_et_Documentation/ : Word et PDF.
- 02_Code_Source_Java/ : `src/` et `pom.xml`.
- 03_Executable_et_Database/ : `Application_Bibliotheque.jar` et `bibliotheque_db.sql`.
- 04_Demonstration_Video/ : vidéo Vokoscreen/Bandicam.

Destinataire mail : radiarisainanasitraka@yahoo.fr.
