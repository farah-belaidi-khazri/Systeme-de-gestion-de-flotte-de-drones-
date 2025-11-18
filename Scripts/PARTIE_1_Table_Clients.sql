-- Table des clients (répliquée car accès multi-sites)
CREATE TABLE clients (
    client_id VARCHAR(20) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    telephone VARCHAR(20),
    adresse_rue VARCHAR(200),
    code_postal VARCHAR(10),
    ville VARCHAR(50),
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    site_prefere_id INT,
    date_inscription DATETIME DEFAULT CURRENT_TIMESTAMP,
    statut ENUM('actif', 'inactif', 'bloque') DEFAULT 'actif',
    FOREIGN KEY (site_prefere_id) REFERENCES sites(site_id),
    INDEX idx_email (email),
    INDEX idx_ville (ville)
) ENGINE=InnoDB;
