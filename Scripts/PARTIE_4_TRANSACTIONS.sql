-- Transaction 1: Attribution de livraison (locale)
-- Exemple pour Paris
USE db_paris;

START TRANSACTION;

-- Sélectionner le meilleur drone disponible
SET @colis_id = 'COLIS-PAR-20251114-001';
SET @lat_dest = 48.869847;
SET @lon_dest = 2.308000;

SELECT d.drone_id INTO @drone_selectionne
FROM drones d
JOIN stations s ON d.station_id = s.station_id
WHERE d.etat = 'disponible' 
  AND d.batterie_pct > 40
  AND d.charge_max_kg >= (SELECT poids_kg FROM db_central.colis WHERE colis_id = @colis_id)
ORDER BY (6371 * ACOS(
    COS(RADIANS(@lat_dest)) * COS(RADIANS(s.latitude)) *
    COS(RADIANS(s.longitude) - RADIANS(@lon_dest)) +
    SIN(RADIANS(@lat_dest)) * SIN(RADIANS(s.latitude))
)) ASC
LIMIT 1;

-- Créer la livraison
INSERT INTO livraisons (drone_id, colis_id, statut, heure_depart, distance_km)
VALUES (@drone_selectionne, @colis_id, 'en_cours', NOW(), 
    (SELECT 6371 * ACOS(
        COS(RADIANS(@lat_dest)) * COS(RADIANS(s.latitude)) *
        COS(RADIANS(s.longitude) - RADIANS(@lon_dest)) +
        SIN(RADIANS(@lat_dest)) * SIN(RADIANS(s.latitude))
    ) FROM stations s JOIN drones d ON s.station_id = d.station_id WHERE d.drone_id = @drone_selectionne)
);

-- Mettre à jour l'état du drone
UPDATE drones 
SET etat = 'en_vol', nb_vols_total = nb_vols_total + 1
WHERE drone_id = @drone_selectionne;

COMMIT;

-- Transaction 2: Compléter une livraison
USE db_paris;

START TRANSACTION;

SET @livraison_id = 1;
SET @duree_reelle = 23;
SET @batterie_consommee = 18;

-- Marquer livraison comme complétée
UPDATE livraisons
SET statut = 'livree',
    heure_arrivee = NOW(),
    duree_min = @duree_reelle,
    consommation_batterie_pct = @batterie_consommee
WHERE livraison_id = @livraison_id;

-- Mettre à jour le drone
UPDATE drones d
JOIN livraisons l ON d.drone_id = l.drone_id
SET d.etat = 'disponible',
    d.batterie_pct = d.batterie_pct - @batterie_consommee,
    d.km_parcourus_total = d.km_parcourus_total + l.distance_km
WHERE l.livraison_id = @livraison_id;

COMMIT;

-- Transaction 3: Transfert inter-sites (Toulouse → Bordeaux)
USE db_central;

START TRANSACTION;

SET @drone_transfert = 'DR-TOU-003';
SET @site_origine = 4;
SET @site_destination = 5;

-- Log du transfert
INSERT INTO transferts_log (drone_id, site_origine_id, site_destination_id, timestamp_debut, statut)
VALUES (@drone_transfert, @site_origine, @site_destination, NOW(), 'en_cours');

-- Récupérer les données du drone
SELECT * FROM db_toulouse.drones WHERE drone_id = @drone_transfert INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/drone_transfer.csv';

-- Marquer comme transféré sur Toulouse
UPDATE db_toulouse.drones 
SET etat = 'hors_service'
WHERE drone_id = @drone_transfert;

-- Insertion sur Bordeaux (à faire manuellement ou via script)
-- INSERT INTO db_bordeaux.drones SELECT * FROM temp_table WHERE...

-- Finaliser le log
UPDATE transferts_log 
SET statut = 'complete', timestamp_fin = NOW()
WHERE drone_id = @drone_transfert 
  AND statut = 'en_cours'
ORDER BY timestamp_debut DESC 
LIMIT 1;

COMMIT;

-- Transaction 4: Mise à jour massive de tracking GPS (bulk insert)
USE db_paris;

START TRANSACTION;

INSERT INTO tracking_gps (drone_id, latitude, longitude, altitude, vitesse_kmh, cap_degres, batterie_pct, temperature_celsius, timestamp) VALUES
('DR-PAR-001', 48.860500, 2.358000, 117, 57, 48, 92, 18, NOW()),
('DR-PAR-005', 48.844000, 2.325000, 100, 63, 184, 68, 19, NOW()),
('DR-PAR-010', 48.884000, 2.359000, 107, 66, 139, 64, 18, NOW());

COMMIT;