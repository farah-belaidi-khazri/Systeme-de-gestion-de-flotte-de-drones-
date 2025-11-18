-- ==================== DB LYON (site_id = 2) ====================
DROP DATABASE IF EXISTS db_lyon;
CREATE DATABASE db_lyon CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_lyon;

CREATE TABLE stations (
    station_id INT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 2 CHECK (site_id = 2),
    nom VARCHAR(100) NOT NULL,
    adresse VARCHAR(200),
    capacite_drones INT NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    altitude_m INT,
    etat_operationnel ENUM('actif', 'maintenance', 'hors_service') DEFAULT 'actif',
    date_installation DATE,
    INDEX idx_site (site_id)
) ENGINE=InnoDB;

INSERT INTO stations VALUES
(1, 2, 'Lyon Part-Dieu Hub', 'Gare Part-Dieu', 45, 45.760833, 4.859444, 175, 'actif', '2024-02-20'),
(2, 2, 'Lyon Confluence', 'Quai Rambaud', 35, 45.745000, 4.815000, 165, 'actif', '2024-03-01'),
(3, 2, 'Lyon Croix-Rousse', 'Boulevard de la Croix-Rousse', 28, 45.774167, 4.832222, 254, 'actif', '2024-03-15'),
(4, 2, 'Lyon Bellecour', 'Place Bellecour', 32, 45.757480, 4.832000, 170, 'actif', '2024-04-01'),
(5, 2, 'Lyon Perrache', 'Cours de Verdun', 30, 45.749167, 4.826111, 168, 'actif', '2024-04-15'),
(6, 2, 'Lyon Vaise', 'Rue de Bourgogne', 26, 45.780000, 4.805000, 180, 'actif', '2024-05-01'),
(7, 2, 'Lyon Gerland', 'Avenue Tony Garnier', 24, 45.726667, 4.827222, 172, 'actif', '2024-05-15'),
(8, 2, 'Lyon Villeurbanne', 'Cours Émile Zola', 28, 45.770000, 4.880000, 178, 'actif', '2024-06-01'),
(9, 2, 'Lyon Saxe-Gambetta', 'Place Jean Macé', 22, 45.745833, 4.842500, 174, 'actif', '2024-06-15'),
(10, 2, 'Lyon Hôtel de Ville', 'Place de la Comédie', 25, 45.767500, 4.834167, 176, 'actif', '2024-07-01'),
(11, 2, 'Lyon Tête d\'Or', 'Boulevard des Belges', 20, 45.777778, 4.856667, 182, 'actif', '2024-07-15'),
(12, 2, 'Lyon Fourvière', 'Place de Fourvière', 18, 45.762222, 4.822778, 305, 'actif', '2024-08-01'),
(13, 2, 'Lyon Presqu\'île', 'Rue de la République', 30, 45.763333, 4.835556, 171, 'actif', '2024-08-15'),
(14, 2, 'Lyon Brotteaux', 'Boulevard des Brotteaux', 27, 45.769444, 4.859444, 177, 'actif', '2024-09-01'),
(15, 2, 'Lyon Garibaldi', 'Rue Garibaldi', 29, 45.752778, 4.850000, 173, 'actif', '2024-09-15');

CREATE TABLE drones (
    drone_id VARCHAR(20) PRIMARY KEY,
    site_id INT NOT NULL DEFAULT 2 CHECK (site_id = 2),
    station_id INT,
    modele ENUM('Compact', 'Standard', 'Heavy', 'Medical') NOT NULL,
    fabricant VARCHAR(50) DEFAULT 'DroneX',
    numero_serie VARCHAR(50) UNIQUE,
    autonomie_km INT NOT NULL,
    charge_max_kg DECIMAL(5,2) NOT NULL,
    vitesse_max_kmh INT,
    etat ENUM('disponible', 'en_vol', 'maintenance', 'charge', 'hors_service') DEFAULT 'disponible',
    batterie_pct INT DEFAULT 100,
    km_parcourus_total DECIMAL(10,2) DEFAULT 0,
    nb_vols_total INT DEFAULT 0,
    date_mise_service DATE,
    derniere_maintenance DATE,
    FOREIGN KEY (station_id) REFERENCES stations(station_id),
    INDEX idx_site (site_id)
) ENGINE=InnoDB;

INSERT INTO drones VALUES
('DR-LYO-001', 2, 1, 'Standard', 'DroneX', 'DX-2024-LYO-001', 25, 5.0, 60, 'disponible', 92, 850.3, 198, '2024-02-20', '2024-11-01'),
('DR-LYO-002', 2, 1, 'Heavy', 'DroneX', 'DX-2024-LYO-002', 20, 10.0, 50, 'disponible', 87, 720.5, 162, '2024-02-21', '2024-10-25'),
('DR-LYO-003', 2, 2, 'Compact', 'DroneX', 'DX-2024-LYO-003', 30, 3.0, 70, 'disponible', 95, 1120.7, 258, '2024-03-01', '2024-11-08'),
('DR-LYO-004', 2, 3, 'Medical', 'DroneX', 'DX-2024-LYO-004', 35, 4.0, 80, 'charge', 35, 320.2, 72, '2024-03-15', '2024-11-10'),
('DR-LYO-005', 2, 4, 'Standard', 'DroneX', 'DX-2024-LYO-005', 25, 5.0, 60, 'en_vol', 78, 945.8, 217, '2024-04-01', '2024-11-03'),
('DR-LYO-006', 2, 5, 'Compact', 'DroneX', 'DX-2024-LYO-006', 30, 3.0, 70, 'disponible', 88, 680.4, 156, '2024-04-15', '2024-11-07'),
('DR-LYO-007', 2, 6, 'Heavy', 'DroneX', 'DX-2024-LYO-007', 20, 10.0, 50, 'disponible', 91, 1050.6, 238, '2024-05-01', '2024-10-28'),
('DR-LYO-008', 2, 7, 'Standard', 'DroneX', 'DX-2024-LYO-008', 25, 5.0, 60, 'disponible', 84, 780.9, 179, '2024-05-15', '2024-11-05'),
('DR-LYO-009', 2, 8, 'Medical', 'DroneX', 'DX-2024-LYO-009', 35, 4.0, 80, 'disponible', 96, 410.5, 93, '2024-06-01', '2024-11-09'),
('DR-LYO-010', 2, 9, 'Compact', 'DroneX', 'DX-2024-LYO-010', 30, 3.0, 70, 'disponible', 90, 830.2, 191, '2024-06-15', '2024-11-06'),
('DR-LYO-011', 2, 10, 'Standard', 'DroneX', 'DX-2024-LYO-011', 25, 5.0, 60, 'maintenance', 0, 1560.7, 356, '2024-07-01', '2024-09-20'),
('DR-LYO-012', 2, 11, 'Heavy', 'DroneX', 'DX-2024-LYO-012', 20, 10.0, 50, 'disponible', 93, 890.3, 201, '2024-07-15', '2024-11-04'),
('DR-LYO-013', 2, 12, 'Compact', 'DroneX', 'DX-2024-LYO-013', 30, 3.0, 70, 'disponible', 86, 620.8, 143, '2024-08-01', '2024-11-11'),
('DR-LYO-014', 2, 13, 'Medical', 'DroneX', 'DX-2024-LYO-014', 35, 4.0, 80, 'disponible', 98, 290.4, 65, '2024-08-15', '2024-11-12'),
('DR-LYO-015', 2, 14, 'Standard', 'DroneX', 'DX-2024-LYO-015', 25, 5.0, 60, 'en_vol', 71, 1240.5, 283, '2024-09-01', '2024-11-02');

CREATE TABLE livraisons (
    livraison_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 2 CHECK (site_id = 2),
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

INSERT INTO livraisons (drone_id, colis_id, statut, heure_depart, heure_arrivee, distance_km, duree_min, consommation_batterie_pct, conditions_meteo) VALUES
('DR-LYO-001', 'COLIS-LYO-20251114-002', 'livree', '2025-11-14 10:20:00', '2025-11-14 10:42:00', 10.8, 22, 16, 'Nuageux'),
('DR-LYO-005', 'COLIS-LYO-20251114-007', 'en_cours', '2025-11-14 15:10:00', NULL, 9.5, NULL, NULL, 'Ensoleillé'),
('DR-LYO-003', 'COLIS-LYO-20251114-012', 'livree', '2025-11-14 12:30:00', '2025-11-14 12:48:00', 8.2, 18, 12, 'Couvert'),
('DR-LYO-002', 'COLIS-LYO-20251113-089', 'livree', '2025-11-13 09:15:00', '2025-11-13 09:42:00', 15.6, 27, 23, 'Ensoleillé'),
('DR-LYO-006', 'COLIS-LYO-20251113-090', 'livree', '2025-11-13 10:25:00', '2025-11-13 10:43:00', 9.8, 18, 14, 'Nuageux'),
('DR-LYO-007', 'COLIS-LYO-20251113-091', 'livree', '2025-11-13 11:30:00', '2025-11-13 12:05:00', 19.2, 35, 27, 'Couvert'),
('DR-LYO-008', 'COLIS-LYO-20251113-092', 'livree', '2025-11-13 13:15:00', '2025-11-13 13:36:00', 11.4, 21, 17, 'Ensoleillé'),
('DR-LYO-009', 'COLIS-LYO-20251113-093', 'livree', '2025-11-13 14:20:00', '2025-11-13 14:38:00', 8.5, 18, 13, 'Nuageux'),
('DR-LYO-010', 'COLIS-LYO-20251113-094', 'livree', '2025-11-13 15:25:00', '2025-11-13 15:47:00', 12.3, 22, 18, 'Ensoleillé'),
('DR-LYO-012', 'COLIS-LYO-20251113-095', 'livree', '2025-11-13 16:30:00', '2025-11-13 17:02:00', 17.8, 32, 25, 'Couvert'),
('DR-LYO-013', 'COLIS-LYO-20251112-070', 'livree', '2025-11-12 09:20:00', '2025-11-12 09:38:00', 10.2, 18, 15, 'Ensoleillé'),
('DR-LYO-014', 'COLIS-LYO-20251112-071', 'livree', '2025-11-12 10:30:00', '2025-11-12 10:48:00', 9.6, 18, 14, 'Nuageux'),
('DR-LYO-015', 'COLIS-LYO-20251112-072', 'en_cours', '2025-11-14 14:45:00', NULL, 13.7, NULL, NULL, 'Ensoleillé'),
('DR-LYO-001', 'COLIS-LYO-20251112-073', 'livree', '2025-11-12 12:15:00', '2025-11-12 12:38:00', 11.9, 23, 18, 'Couvert'),
('DR-LYO-003', 'COLIS-LYO-20251112-074', 'livree', '2025-11-12 13:25:00', '2025-11-12 13:43:00', 8.8, 18, 13, 'Ensoleillé');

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

INSERT INTO tracking_gps (drone_id, latitude, longitude, altitude, vitesse_kmh, cap_degres, batterie_pct, temperature_celsius, timestamp) VALUES
('DR-LYO-001', 45.760833, 4.859444, 0, 0, 0, 92, 16, '2025-11-14 14:30:00.000'),
('DR-LYO-005', 45.757480, 4.832000, 102, 58, 180, 78, 17, '2025-11-14 15:15:00.000'),
('DR-LYO-005', 45.759000, 4.833000, 105, 60, 182, 77, 17, '2025-11-14 15:15:30.000'),
('DR-LYO-015', 45.763333, 4.835556, 98, 62, 90, 71, 18, '2025-11-14 14:50:00.000'),
('DR-LYO-015', 45.765000, 4.838000, 100, 61, 92, 70, 18, '2025-11-14 14:50:30.000'),
('DR-LYO-002', 45.745000, 4.815000, 0, 0, 0, 87, 15, '2025-11-14 14:31:00.000'),
('DR-LYO-003', 45.774167, 4.832222, 0, 0, 0, 95, 16, '2025-11-14 14:31:30.000'),
('DR-LYO-006', 45.749167, 4.826111, 0, 0, 0, 88, 17, '2025-11-14 14:32:00.000'),
('DR-LYO-007', 45.780000, 4.805000, 0, 0, 0, 91, 16, '2025-11-14 14:32:30.000'),
('DR-LYO-008', 45.726667, 4.827222, 0, 0, 0, 84, 18, '2025-11-14 14:33:00.000'),
('DR-LYO-009', 45.770000, 4.880000, 0, 0, 0, 96, 17, '2025-11-14 14:33:30.000'),
('DR-LYO-010', 45.745833, 4.842500, 0, 0, 0, 90, 16, '2025-11-14 14:34:00.000'),
('DR-LYO-012', 45.777778, 4.856667, 0, 0, 0, 93, 15, '2025-11-14 14:34:30.000'),
('DR-LYO-013', 45.762222, 4.822778, 0, 0, 0, 86, 17, '2025-11-14 14:35:00.000'),
('DR-LYO-014', 45.767500, 4.834167, 0, 0, 0, 98, 18, '2025-11-14 14:35:30.000');
