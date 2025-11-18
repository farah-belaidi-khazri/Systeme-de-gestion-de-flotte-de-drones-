DROP DATABASE IF EXISTS db_central;
CREATE DATABASE db_central CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_central;

-- Table de référence des sites (répliquée partout)
CREATE TABLE sites (
    site_id INT PRIMARY KEY AUTO_INCREMENT,
    nom_ville VARCHAR(50) NOT NULL UNIQUE,
    region VARCHAR(50),
    code_postal VARCHAR(10),
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    timezone VARCHAR(50) DEFAULT 'Europe/Paris',
    date_ouverture DATE,
    statut ENUM('actif', 'maintenance', 'ferme') DEFAULT 'actif',
    INDEX idx_statut (statut)
) ENGINE=InnoDB;
