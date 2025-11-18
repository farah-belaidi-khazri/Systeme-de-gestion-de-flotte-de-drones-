USE db_central;
-- Vue globale de tous les drones ( paris , Bordeaux , Toulouse )
CREATE VIEW v_tous_drones AS
SELECT d.*, s.nom_ville 
FROM db_paris.drones d 
JOIN sites s ON d.site_id = s.site_id
UNION ALL
SELECT d.*, s.nom_ville 
FROM db_toulouse.drones d 
JOIN sites s ON d.site_id = s.site_id
UNION ALL
SELECT d.*, s.nom_ville 
FROM db_bordeaux.drones d 
JOIN sites s ON d.site_id = s.site_id;

-- Vue globale de toutes les livraisons
CREATE VIEW v_toutes_livraisons AS
SELECT l.*, s.nom_ville 
FROM db_paris.livraisons l
JOIN sites s ON l.site_id = s.site_id
UNION ALL
SELECT l.*, s.nom_ville 
FROM db_toulouse.livraisons l
JOIN sites s ON l.site_id = s.site_id
UNION ALL
SELECT l.*, s.nom_ville 
FROM db_bordeaux.livraisons l
JOIN sites s ON l.site_id = s.site_id;

-- Vue globale de toutes les stations
CREATE VIEW v_toutes_stations AS
SELECT st.*, s.nom_ville 
FROM db_paris.stations st
JOIN sites s ON st.site_id = s.site_id
UNION ALL
SELECT st.*, s.nom_ville 
FROM db_toulouse.stations st
JOIN sites s ON st.site_id = s.site_id
UNION ALL
SELECT st.*, s.nom_ville 
FROM db_bordeaux.stations st
JOIN sites s ON st.site_id = s.site_id;

-- Vue analytique: Statistiques par site
CREATE VIEW v_stats_par_site AS
SELECT 
    s.site_id,
    s.nom_ville,
    COUNT(DISTINCT d.drone_id) AS nb_drones_total,
    SUM(CASE WHEN d.etat = 'disponible' THEN 1 ELSE 0 END) AS nb_drones_disponibles,
    SUM(CASE WHEN d.etat = 'en_vol' THEN 1 ELSE 0 END) AS nb_drones_en_vol,
    SUM(CASE WHEN d.etat = 'charge' THEN 1 ELSE 0 END) AS nb_drones_en_charge,
    SUM(CASE WHEN d.etat = 'maintenance' THEN 1 ELSE 0 END) AS nb_drones_maintenance,
    ROUND(AVG(d.batterie_pct), 1) AS batterie_moyenne,
    COUNT(DISTINCT st.station_id) AS nb_stations,
    SUM(st.capacite_drones) AS capacite_totale
FROM sites s
LEFT JOIN v_tous_drones d ON s.site_id = d.site_id
LEFT JOIN v_toutes_stations st ON s.site_id = st.site_id
GROUP BY s.site_id, s.nom_ville;

-- Vue analytique: Performance des livraisons
CREATE VIEW v_performance_livraisons AS
SELECT 
    s.site_id,
    s.nom_ville,
    COUNT(l.livraison_id) AS nb_livraisons_total,
    SUM(CASE WHEN l.statut = 'livree' THEN 1 ELSE 0 END) AS nb_livrees,
    SUM(CASE WHEN l.statut = 'en_cours' THEN 1 ELSE 0 END) AS nb_en_cours,
    SUM(CASE WHEN l.statut = 'echec' THEN 1 ELSE 0 END) AS nb_echecs,
    ROUND(SUM(CASE WHEN l.statut = 'livree' THEN 1 ELSE 0 END) * 100.0 / 
          NULLIF(COUNT(l.livraison_id), 0), 2) AS taux_reussite_pct,
    ROUND(AVG(CASE WHEN l.statut = 'livree' THEN l.duree_min END), 1) AS duree_moyenne_min,
    ROUND(AVG(CASE WHEN l.statut = 'livree' THEN l.distance_km END), 2) AS distance_moyenne_km,
    ROUND(SUM(CASE WHEN l.statut = 'livree' THEN l.distance_km ELSE 0 END), 2) AS distance_totale_km
FROM sites s
LEFT JOIN v_toutes_livraisons l ON s.site_id = l.site_id
WHERE l.heure_depart >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY s.site_id, s.nom_ville;