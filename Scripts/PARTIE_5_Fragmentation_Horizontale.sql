-- =====================================================
-- PARTIE 4 : FRAGMENTATION VERTICALE
-- Séparation données techniques vs données opérationnelles
-- =====================================================

-- Table drones_technique (données rarement modifiées)
CREATE TABLE drones_technique (
    drone_id VARCHAR(20) PRIMARY KEY,
    site_id INT NOT NULL DEFAULT 1 CHECK (site_id = 1),
    modele ENUM('Compact', 'Standard', 'Heavy', 'Medical') NOT NULL,
    fabricant VARCHAR(50) DEFAULT 'DroneX',
    numero_serie VARCHAR(50) UNIQUE,
    autonomie_km INT NOT NULL,
    charge_max_kg DECIMAL(5,2) NOT NULL,
    vitesse_max_kmh INT,
    date_mise_service DATE,
    INDEX idx_site (site_id),
    INDEX idx_modele (modele)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Table drones_operationnel (données fréquemment modifiées)
CREATE TABLE drones_operationnel (
    drone_id VARCHAR(20) PRIMARY KEY,
    station_id INT,
    etat ENUM('disponible', 'en_vol', 'maintenance', 'charge', 'hors_service') DEFAULT 'disponible',
    batterie_pct INT DEFAULT 100 CHECK (batterie_pct >= 0 AND batterie_pct <= 100),
    km_parcourus_total DECIMAL(10,2) DEFAULT 0,
    nb_vols_total INT DEFAULT 0,
    derniere_maintenance DATE,
    derniere_mise_a_jour TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (station_id) REFERENCES stations(station_id),
    INDEX idx_etat_batterie (etat, batterie_pct)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Peupler les tables verticales depuis drones
INSERT INTO drones_technique (drone_id, site_id, modele, fabricant, numero_serie, autonomie_km, charge_max_kg, vitesse_max_kmh, date_mise_service)
SELECT drone_id, site_id, modele, fabricant, numero_serie, autonomie_km, charge_max_kg, vitesse_max_kmh, date_mise_service
FROM drones;

INSERT INTO drones_operationnel (drone_id, station_id, etat, batterie_pct, km_parcourus_total, nb_vols_total, derniere_maintenance)
SELECT drone_id, station_id, etat, batterie_pct, km_parcourus_total, nb_vols_total, derniere_maintenance
FROM drones;

-- Vue pour reconstituer la table complète
CREATE VIEW v_drones_complet AS
SELECT 
    t.*,
    o.station_id,
    o.etat,
    o.batterie_pct,
    o.km_parcourus_total,
    o.nb_vols_total,
    o.derniere_maintenance,
    o.derniere_mise_a_jour
FROM drones_technique t
JOIN drones_operationnel o ON t.drone_id = o.drone_id;