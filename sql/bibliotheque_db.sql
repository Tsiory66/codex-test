CREATE DATABASE IF NOT EXISTS bibliotheque_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bibliotheque_db;
CREATE TABLE IF NOT EXISTS client (id_client INT AUTO_INCREMENT PRIMARY KEY,nom VARCHAR(50) NOT NULL,prenom VARCHAR(50) NOT NULL,email VARCHAR(100) UNIQUE NOT NULL,telephone VARCHAR(20));
CREATE TABLE IF NOT EXISTS livre (id_livre INT AUTO_INCREMENT PRIMARY KEY,isbn VARCHAR(20) UNIQUE NOT NULL,titre VARCHAR(150) NOT NULL,auteur VARCHAR(100) NOT NULL,disponible BOOLEAN NOT NULL DEFAULT TRUE);
CREATE TABLE IF NOT EXISTS emprunt (id_emprunt INT AUTO_INCREMENT PRIMARY KEY,id_client INT NOT NULL,id_livre INT NOT NULL,date_emprunt DATE NOT NULL DEFAULT (CURRENT_DATE),date_retour_effective DATE NULL,CONSTRAINT fk_emprunt_client FOREIGN KEY (id_client) REFERENCES client(id_client) ON DELETE CASCADE,CONSTRAINT fk_emprunt_livre FOREIGN KEY (id_livre) REFERENCES livre(id_livre) ON DELETE CASCADE,INDEX idx_emprunt_retour(date_retour_effective));
INSERT INTO client(nom,prenom,email,telephone) VALUES ('Durand','Alice','alice.durand@example.com','0102030405'),('Martin','Paul','paul.martin@example.com','0607080910') ON DUPLICATE KEY UPDATE nom=VALUES(nom);
INSERT INTO livre(isbn,titre,auteur,disponible) VALUES ('9782070360024','L Etranger','Albert Camus',TRUE),('9782253004226','Le Petit Prince','Antoine de Saint-Exupéry',TRUE) ON DUPLICATE KEY UPDATE titre=VALUES(titre);
