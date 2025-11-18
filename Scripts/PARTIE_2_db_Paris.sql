DROP DATABASE IF EXISTS db_paris;
CREATE DATABASE db_paris CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_paris;

CREATE TABLE stations (
    station_id INT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 1 CHECK (site_id = 1),
    nom VARCHAR(100) NOT NULL,
    adresse VARCHAR(200),
    capacite_drones INT NOT NULL CHECK (capacite_drones > 0),
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    altitude_m INT,
    etat_operationnel ENUM('actif', 'maintenance', 'hors_service') DEFAULT 'actif',
    date_installation DATE,
    INDEX idx_site (site_id),
    INDEX idx_etat (etat_operationnel)
) ENGINE=InnoDB;

CREATE TABLE drones (
    drone_id VARCHAR(20) PRIMARY KEY,
    site_id INT NOT NULL DEFAULT 1 CHECK (site_id = 1),
    station_id INT,
    modele ENUM('Compact', 'Standard', 'Heavy', 'Medical') NOT NULL,
    fabricant VARCHAR(50) DEFAULT 'DroneX',
    numero_serie VARCHAR(50) UNIQUE,
    autonomie_km INT NOT NULL CHECK (autonomie_km > 0),
    charge_max_kg DECIMAL(5,2) NOT NULL CHECK (charge_max_kg > 0),
    vitesse_max_kmh INT,
    etat ENUM('disponible', 'en_vol', 'maintenance', 'charge', 'hors_service') DEFAULT 'disponible',
    batterie_pct INT DEFAULT 100 CHECK (batterie_pct >= 0 AND batterie_pct <= 100),
    km_parcourus_total DECIMAL(10,2) DEFAULT 0,
    nb_vols_total INT DEFAULT 0,
    date_mise_service DATE,
    derniere_maintenance DATE,
    FOREIGN KEY (station_id) REFERENCES stations(station_id),
    INDEX idx_site (site_id),
    INDEX idx_etat_batterie (etat, batterie_pct),
    INDEX idx_station (station_id)
) ENGINE=InnoDB;

CREATE TABLE livraisons (
    livraison_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 1 CHECK (site_id = 1),
    drone_id VARCHAR(20) NOT NULL,
    colis_id VARCHAR(30) NOT NULL,
    statut ENUM('attente', 'en_cours', 'livree', 'echec', 'annulee') DEFAULT 'attente',
    heure_depart DATETIME,
    heure_arrivee DATETIME,
    heure_arrivee_estimee DATETIME,
    distance_km DECIMAL(6,2),
    duree_min INT,
    consommation_batterie_pct INT,
    conditions_meteo VARCHAR(100),
    raison_echec TEXT,
    FOREIGN KEY (drone_id) REFERENCES drones(drone_id),
    INDEX idx_site (site_id)
) ENGINE=InnoDB;


CREATE TABLE tracking_gps (
    tracking_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    drone_id VARCHAR(20) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    altitude INT NOT NULL,
    vitesse_kmh INT,
    cap_degres INT,
    batterie_pct INT,
    temperature_celsius INT,
    timestamp DATETIME(3) NOT NULL,
    FOREIGN KEY (drone_id) REFERENCES drones(drone_id),
    INDEX idx_drone_time (drone_id, timestamp)
) ENGINE=InnoDB;
