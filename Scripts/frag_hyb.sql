-- =====================================================
-- PARTIE 5 : FRAGMENTATION HYBRIDE
-- Horizontal (par site_id) + Vertical (par type de données)
-- Exemple: Tracking GPS fragmenté horizontalement ET verticalement
-- =====================================================

-- Fragment hybride: tracking_gps_position (données GPS uniquement)
CREATE TABLE tracking_gps_position (
    tracking_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    drone_id VARCHAR(20) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    altitude INT NOT NULL,
    timestamp DATETIME(3) NOT NULL,
    FOREIGN KEY (drone_id) REFERENCES drones(drone_id),
    INDEX idx_drone_time (drone_id, timestamp)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Fragment hybride: tracking_gps_telemetrie (données télémétrie)
CREATE TABLE tracking_gps_telemetrie (
    tracking_id BIGINT PRIMARY KEY,
    vitesse_kmh INT,
    cap_degres INT CHECK (cap_degres >= 0 AND cap_degres < 360),
    batterie_pct INT CHECK (batterie_pct >= 0 AND batterie_pct <= 100),
    temperature_celsius INT,
    vibration_niveau DECIMAL(4,2) DEFAULT 0.5,
    signal_gps_qualite INT DEFAULT 100,
    INDEX idx_tracking (tracking_id)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Peupler les fragments hybrides
INSERT INTO tracking_gps_position (tracking_id, drone_id, latitude, longitude, altitude, timestamp)
SELECT tracking_id, drone_id, latitude, longitude, altitude, timestamp
FROM tracking_gps;

INSERT INTO tracking_gps_telemetrie (tracking_id, vitesse_kmh, cap_degres, batterie_pct, temperature_celsius)
SELECT tracking_id, vitesse_kmh, cap_degres, batterie_pct, temperature_celsius
FROM tracking_gps;

-- Vue pour reconstituer tracking complet
CREATE VIEW v_tracking_gps_complet AS
SELECT 
    p.*,
    t.vitesse_kmh,
    t.cap_degres,
    t.batterie_pct,
    t.temperature_celsius,
    t.vibration_niveau,
    t.signal_gps_qualite
FROM tracking_gps_position p
LEFT JOIN tracking_gps_telemetrie t ON p.tracking_id = t.tracking_id;