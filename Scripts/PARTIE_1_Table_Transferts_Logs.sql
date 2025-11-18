-- Table de log des transferts inter-sites
CREATE TABLE transferts_log (
    transfert_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    drone_id VARCHAR(20) NOT NULL,
    site_origine_id INT NOT NULL,
    site_destination_id INT NOT NULL,
    timestamp_debut DATETIME NOT NULL,
    timestamp_fin DATETIME,
    statut ENUM('en_cours', 'complete', 'echec') DEFAULT 'en_cours',
    raison TEXT,
    FOREIGN KEY (site_origine_id) REFERENCES sites(site_id),
    FOREIGN KEY (site_destination_id) REFERENCES sites(site_id),
    INDEX idx_drone (drone_id),
    INDEX idx_timestamp (timestamp_debut)
) ENGINE=InnoDB;
