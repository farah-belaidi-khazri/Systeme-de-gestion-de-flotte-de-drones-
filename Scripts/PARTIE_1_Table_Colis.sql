-- Table des colis
CREATE TABLE colis (
    colis_id VARCHAR(30) PRIMARY KEY,
    client_id VARCHAR(20) NOT NULL,
    site_origine_id INT NOT NULL,
    poids_kg DECIMAL(5,2) NOT NULL CHECK (poids_kg > 0 AND poids_kg <= 25),
    volume_m3 DECIMAL(6,4),
    categorie ENUM('standard', 'fragile', 'medical', 'alimentaire') DEFAULT 'standard',
    adresse_livraison VARCHAR(200),
    latitude_livraison DECIMAL(9,6),
    longitude_livraison DECIMAL(9,6),
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    priorite ENUM('normale', 'express', 'urgente') DEFAULT 'normale',
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (site_origine_id) REFERENCES sites(site_id),
    INDEX idx_site_date (site_origine_id, date_creation),
    INDEX idx_priorite (priorite)
) ENGINE=InnoDB;
