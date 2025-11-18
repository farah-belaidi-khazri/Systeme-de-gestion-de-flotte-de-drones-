-- ==================== DB MARSEILLE (site_id = 3) ====================
DROP DATABASE IF EXISTS db_marseille;
CREATE DATABASE db_marseille CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_marseille;

CREATE TABLE stations (
    station_id INT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 3 CHECK (site_id = 3),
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
(1, 3, 'Marseille Vieux-Port Hub', 'Quai du Port', 40, 43.295833, 5.375000, 10, 'actif', '2024-03-10'),
(2, 3, 'Marseille Prado', 'Avenue du Prado', 32, 43.260000, 5.395000, 45, 'actif', '2024-03-25'),
(3, 3, 'Marseille Joliette', 'Place de la Joliette', 28, 43.304444, 5.365556, 8, 'actif', '2024-04-10'),
(4, 3, 'Marseille Castellane', 'Place Castellane', 30, 43.285556, 5.385278, 52, 'actif', '2024-04-25'),
(5, 3, 'Marseille Canebière', 'La Canebière', 35, 43.297482, 5.370780, 12, 'actif', '2024-05-10'),
(6, 3, 'Marseille Notre-Dame', 'Boulevard Charles Livon', 26, 43.283889, 5.361111, 155, 'actif', '2024-05-25'),
(7, 3, 'Marseille Timone', 'Boulevard Jean Moulin', 24, 43.288333, 5.398889, 65, 'actif', '2024-06-10'),
(8, 3, 'Marseille Estaque', 'Plage de l\'Estaque', 22, 43.362222, 5.310000, 5, 'actif', '2024-06-25'),
(9, 3, 'Marseille Pointe Rouge', 'Avenue de Montredon', 25, 43.249722, 5.357222, 15, 'actif', '2024-07-10'),
(10, 3, 'Marseille Préfecture', 'Place Félix Baret', 28, 43.293889, 5.374722, 18, 'actif', '2024-07-25'),
(11, 3, 'Marseille Bonneveine', 'Avenue de Bonneveine', 23, 43.251667, 5.377222, 22, 'actif', '2024-08-10'),
(12, 3, 'Marseille Cours Julien', 'Cours Julien', 20, 43.293000, 5.383000, 35, 'actif', '2024-08-25'),
(13, 3, 'Marseille Saint-Charles', 'Place des Marseillaises', 30, 43.302500, 5.380278, 48, 'actif', '2024-09-10'),
(14, 3, 'Marseille Corniche', 'Corniche Kennedy', 27, 43.278333, 5.353889, 25, 'actif', '2024-09-25'),
(15, 3, 'Marseille Velodrome', 'Boulevard Michelet', 29, 43.270000, 5.395833, 58, 'actif', '2024-10-10');

CREATE TABLE drones (
    drone_id VARCHAR(20) PRIMARY KEY,
    site_id INT NOT NULL DEFAULT 3 CHECK (site_id = 3),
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
('DR-MAR-001', 3, 1, 'Standard', 'DroneX', 'DX-2024-MAR-001', 25, 5.0, 60, 'disponible', 90, 650.8, 148, '2024-03-10', '2024-11-05'),
('DR-MAR-002', 3, 1, 'Medical', 'DroneX', 'DX-2024-MAR-002', 35, 4.0, 80, 'en_vol', 82, 280.4, 62, '2024-03-11', '2024-11-12'),
('DR-MAR-003', 3, 2, 'Heavy', 'DroneX', 'DX-2024-MAR-003', 20, 10.0, 50, 'disponible', 85, 910.2, 205, '2024-03-25', '2024-10-30'),
('DR-MAR-004', 3, 3, 'Compact', 'DroneX', 'DX-2024-MAR-004', 30, 3.0, 70, 'disponible', 94, 540.6, 124, '2024-04-10', '2024-11-08'),
('DR-MAR-005', 3, 4, 'Standard', 'DroneX', 'DX-2024-MAR-005', 25, 5.0, 60, 'disponible', 88, 780.3, 178, '2024-04-25', '2024-11-04'),
('DR-MAR-006', 3, 5, 'Heavy', 'DroneX', 'DX-2024-MAR-006', 20, 10.0, 50, 'charge', 38, 1150.7, 260, '2024-05-10', '2024-10-28'),
('DR-MAR-007', 3, 6, 'Compact', 'DroneX', 'DX-2024-MAR-007', 30, 3.0, 70, 'disponible', 92, 420.5, 96, '2024-05-25', '2024-11-10'),
('DR-MAR-008', 3, 7, 'Medical', 'DroneX', 'DX-2024-MAR-008', 35, 4.0, 80, 'disponible', 97, 310.8, 70, '2024-06-10', '2024-11-11'),
('DR-MAR-009', 3, 8, 'Standard', 'DroneX', 'DX-2024-MAR-009', 25, 5.0, 60, 'disponible', 86, 890.4, 203, '2024-06-25', '2024-11-06'),
('DR-MAR-010', 3, 9, 'Compact', 'DroneX', 'DX-2024-MAR-010', 30, 3.0, 70, 'disponible', 91, 670.2, 154, '2024-07-10', '2024-11-07'),
('DR-MAR-011', 3, 10, 'Heavy', 'DroneX', 'DX-2024-MAR-011', 20, 10.0, 50, 'disponible', 89, 1020.6, 231, '2024-07-25', '2024-11-03'),
('DR-MAR-012', 3, 11, 'Standard', 'DroneX', 'DX-2024-MAR-012', 25, 5.0, 60, 'maintenance', 0, 1480.9, 338, '2024-08-10', '2024-09-25'),
('DR-MAR-013', 3, 12, 'Medical', 'DroneX', 'DX-2024-MAR-013', 35, 4.0, 80, 'disponible', 95, 250.3, 56, '2024-08-25', '2024-11-13'),
('DR-MAR-014', 3, 13, 'Compact', 'DroneX', 'DX-2024-MAR-014', 30, 3.0, 70, 'disponible', 93, 730.8, 168, '2024-09-10', '2024-11-09'),
('DR-MAR-015', 3, 14, 'Standard', 'DroneX', 'DX-2024-MAR-015', 25, 5.0, 60, 'disponible', 87, 960.5, 220, '2024-09-25', '2024-11-05');

CREATE TABLE livraisons (
    livraison_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    site_id INT NOT NULL DEFAULT 3 CHECK (site_id = 3),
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
('DR-MAR-001', 'COLIS-MAR-20251114-001', 'livree', '2025-11-14 10:10:00', '2025-11-14 10:32:00', 11.0, 22, 17, 'Ensoleillé'),
('DR-MAR-002', 'COLIS-MAR-20251114-002', 'en_cours', '2025-11-14 11:00:00', NULL, 9.8, NULL, NULL, 'Nuageux'),
('DR-MAR-003', 'COLIS-MAR-20251114-003', 'livree', '2025-11-14 12:15:00', '2025-11-14 12:35:00', 8.5, 20, 14, 'Couvert'),
('DR-MAR-004', 'COLIS-MAR-20251113-004', 'livree', '2025-11-13 09:30:00', '2025-11-13 09:58:00', 14.5, 28, 22, 'Ensoleillé'),
('DR-MAR-005', 'COLIS-MAR-20251113-005', 'livree', '2025-11-13 10:20:00', '2025-11-13 10:42:00', 10.0, 22, 16, 'Nuageux'),
('DR-MAR-006', 'COLIS-MAR-20251113-006', 'livree', '2025-11-13 11:10:00', '2025-11-13 11:35:00', 18.0, 25, 24, 'Couvert'),
('DR-MAR-007', 'COLIS-MAR-20251113-007', 'livree', '2025-11-13 12:25:00', '2025-11-13 12:50:00', 12.5, 25, 18, 'Ensoleillé'),
('DR-MAR-008', 'COLIS-MAR-20251113-008', 'livree', '2025-11-13 13:15:00', '2025-11-13 13:37:00', 9.2, 22, 15, 'Nuageux'),
('DR-MAR-009', 'COLIS-MAR-20251113-009', 'livree', '2025-11-13 14:05:00', '2025-11-13 14:27:00', 11.8, 22, 17, 'Ensoleillé'),
('DR-MAR-010', 'COLIS-MAR-20251113-010', 'livree', '2025-11-13 15:00:00', '2025-11-13 15:25:00', 13.0, 25, 19, 'Couvert'),
('DR-MAR-011', 'COLIS-MAR-20251113-011', 'livree', '2025-11-12 09:10:00', '2025-11-12 09:35:00', 10.5, 25, 16, 'Ensoleillé'),
('DR-MAR-012', 'COLIS-MAR-20251112-012', 'livree', '2025-11-12 10:20:00', '2025-11-12 10:45:00', 9.6, 25, 15, 'Nuageux'),
('DR-MAR-013', 'COLIS-MAR-20251112-013', 'en_cours', '2025-11-14 14:50:00', NULL, 14.0, NULL, NULL, 'Ensoleillé'),
('DR-MAR-014', 'COLIS-MAR-20251112-014', 'livree', '2025-11-12 12:05:00', '2025-11-12 12:30:00', 11.2, 25, 18, 'Couvert'),
('DR-MAR-015', 'COLIS-MAR-20251112-015', 'livree', '2025-11-12 13:15:00', '2025-11-12 13:37:00', 8.8, 22, 14, 'Ensoleillé');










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
('DR-MAR-001', 43.296482, 5.369780, 0, 0, 0, 92, 18, '2025-11-14 14:30:00.000'),
('DR-MAR-005', 43.300000, 5.370000, 102, 58, 180, 78, 19, '2025-11-14 15:15:00.000'),
('DR-MAR-005', 43.301000, 5.371000, 105, 60, 182, 77, 19, '2025-11-14 15:15:30.000'),
('DR-MAR-015', 43.310000, 5.380000, 98, 62, 90, 71, 20, '2025-11-14 14:50:00.000'),
('DR-MAR-015', 43.311000, 5.381000, 100, 61, 92, 70, 20, '2025-11-14 14:50:30.000'),
('DR-MAR-002', 43.320000, 5.390000, 0, 0, 0, 87, 18, '2025-11-14 14:31:00.000'),
('DR-MAR-003', 43.330000, 5.400000, 0, 0, 0, 95, 19, '2025-11-14 14:31:30.000'),
('DR-MAR-006', 43.340000, 5.410000, 0, 0, 0, 88, 18, '2025-11-14 14:32:00.000'),
('DR-MAR-007', 43.350000, 5.420000, 0, 0, 0, 91, 19, '2025-11-14 14:32:30.000'),
('DR-MAR-008', 43.360000, 5.430000, 0, 0, 0, 84, 20, '2025-11-14 14:33:00.000'),
('DR-MAR-009', 43.370000, 5.440000, 0, 0, 0, 96, 19, '2025-11-14 14:33:30.000'),
('DR-MAR-010', 43.380000, 5.450000, 0, 0, 0, 90, 18, '2025-11-14 14:34:00.000'),
('DR-MAR-012', 43.390000, 5.460000, 0, 0, 0, 93, 17, '2025-11-14 14:34:30.000'),
('DR-MAR-013', 43.400000, 5.470000, 0, 0, 0, 86, 19, '2025-11-14 14:35:00.000'),
('DR-MAR-014', 43.410000, 5.480000, 0, 0, 0, 98, 20, '2025-11-14 14:35:30.000');

