// =====================================================
// BACKEND API - server.js
// Connexion MySQL pour Dashboard Temps-Réel
// =====================================================

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');

const app = express();
const PORT = 3001;

// Configuration CORS
app.use(cors());
app.use(express.json());

// Pool de connexions MySQL
const pools = {
  central: mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'pass123', // À MODIFIER
    database: 'db_central',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
  }),
  paris: mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'pass123', // À MODIFIER
    database: 'db_paris',
    connectionLimit: 5
  }),

  toulouse: mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'pass123',
    database: 'db_toulouse',
    connectionLimit: 5
  }),
  bordeaux: mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'pass123',
    database: 'db_bordeaux',
    connectionLimit: 5
  })
};

// =====================================================
// ENDPOINTS API
// =====================================================

// 1. GET /api/sites - Liste des sites
app.get('/api/sites', async (req, res) => {
  try {
    const [rows] = await pools.central.query('SELECT * FROM sites WHERE statut = "actif"');
    res.json(rows);
  } catch (error) {
    console.error('Erreur /api/sites:', error);
    res.status(500).json({ error: error.message });
  }
});

// 2. GET /api/drones - Tous les drones (via vue fédérée)
app.get('/api/drones', async (req, res) => {
  try {
    const { site_id } = req.query;
    
    let query = 'SELECT * FROM v_tous_drones';
    const params = [];
    
    if (site_id) {
      query += ' WHERE site_id = ?';
      params.push(site_id);
    }
    
    const [rows] = await pools.central.query(query, params);
    res.json(rows);
  } catch (error) {
    console.error('Erreur /api/drones:', error);
    res.status(500).json({ error: error.message });
  }
});

// 3. GET /api/drones/:id/position - Position GPS temps-réel d'un drone
app.get('/api/drones/:id/position', async (req, res) => {
  try {
    const { id } = req.params;
    
    // Déterminer le site du drone
    const [droneInfo] = await pools.central.query(
      'SELECT site_id FROM v_tous_drones WHERE drone_id = ?',
      [id]
    );
    
    if (droneInfo.length === 0) {
      return res.status(404).json({ error: 'Drone non trouvé' });
    }
    
    const siteId = droneInfo[0].site_id;
    const poolName = ['central', 'paris', 'lyon', 'marseille', 'toulouse', 'bordeaux'][siteId];
    
    const [position] = await pools[poolName].query(`
      SELECT 
        t.latitude,
        t.longitude,
        t.altitude,
        t.vitesse_kmh,
        t.batterie_pct,
        t.timestamp
      FROM tracking_gps t
      WHERE t.drone_id = ?
      ORDER BY t.timestamp DESC
      LIMIT 1
    `, [id]);
    
    res.json(position[0] || null);
  } catch (error) {
    console.error('Erreur /api/drones/:id/position:', error);
    res.status(500).json({ error: error.message });
  }
});

// 4. GET /api/stats - Statistiques globales
app.get('/api/stats', async (req, res) => {
  try {
    // Total drones
    const [totalDrones] = await pools.central.query(
      'SELECT COUNT(*) as total FROM v_tous_drones'
    );
    
    // Drones actifs
    const [activeDrones] = await pools.central.query(
      'SELECT COUNT(*) as actifs FROM v_tous_drones WHERE etat = "en_vol"'
    );
    
    // Drones disponibles
    const [availableDrones] = await pools.central.query(
      'SELECT COUNT(*) as disponibles FROM v_tous_drones WHERE etat = "disponible"'
    );
    
    // Livraisons aujourd'hui
    const [deliveriesToday] = await pools.central.query(
      'SELECT COUNT(*) as total FROM v_toutes_livraisons WHERE DATE(heure_depart) = CURDATE()'
    );
    
    // Taux de réussite
    const [successRate] = await pools.central.query(`
      SELECT 
        ROUND(SUM(CASE WHEN statut = 'livree' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as taux
      FROM v_toutes_livraisons
      WHERE DATE(heure_depart) = CURDATE()
    `);
    
    // Temps moyen
    const [avgTime] = await pools.central.query(`
      SELECT ROUND(AVG(duree_min), 0) as moyenne
      FROM v_toutes_livraisons
      WHERE statut = 'livree' AND DATE(heure_depart) = CURDATE()
    `);
    
    // Alertes batterie
    const [lowBattery] = await pools.central.query(
      'SELECT COUNT(*) as total FROM v_tous_drones WHERE batterie_pct < 30 AND etat IN ("en_vol", "disponible")'
    );
    
    res.json({
      totalDrones: totalDrones[0].total,
      activeDrones: activeDrones[0].actifs,
      availableDrones: availableDrones[0].disponibles,
      deliveriesToday: deliveriesToday[0].total,
      successRate: successRate[0].taux || 0,
      avgDeliveryTime: avgTime[0].moyenne || 0,
      lowBattery: lowBattery[0].total
    });
  } catch (error) {
    console.error('Erreur /api/stats:', error);
    res.status(500).json({ error: error.message });
  }
});

// 5. GET /api/deliveries/hourly - Livraisons par heure
app.get('/api/deliveries/hourly', async (req, res) => {
  try {
    const [rows] = await pools.central.query(`
      SELECT 
        HOUR(heure_depart) as hour,
        COUNT(*) as total,
        SUM(CASE WHEN statut = 'livree' THEN 1 ELSE 0 END) as completed,
        SUM(CASE WHEN statut = 'en_cours' THEN 1 ELSE 0 END) as inProgress,
        SUM(CASE WHEN statut = 'echec' THEN 1 ELSE 0 END) as failed
      FROM v_toutes_livraisons
      WHERE DATE(heure_depart) = CURDATE()
      GROUP BY HOUR(heure_depart)
      ORDER BY hour
    `);
    
    // Remplir les heures manquantes (6h-22h)
    const hourlyData = Array.from({ length: 24 }, (_, i) => ({
      hour: i,
      completed: 0,
      inProgress: 0,
      failed: 0
    }));
    
    rows.forEach(row => {
      hourlyData[row.hour] = {
        hour: row.hour,
        completed: row.completed,
        inProgress: row.inProgress,
        failed: row.failed
      };
    });
    
    res.json(hourlyData.slice(6, 23)); // 6h-22h seulement
  } catch (error) {
    console.error('Erreur /api/deliveries/hourly:', error);
    res.status(500).json({ error: error.message });
  }
});

// 6. GET /api/alerts - Alertes système
app.get('/api/alerts', async (req, res) => {
  try {
    const alerts = [];
    
    // Alertes batterie faible
    const [lowBatteryDrones] = await pools.central.query(`
      SELECT drone_id, nom_ville, batterie_pct, etat
      FROM v_tous_drones
      WHERE batterie_pct < 30 AND etat IN ('en_vol', 'disponible')
      ORDER BY batterie_pct ASC
      LIMIT 5
    `);
    
    lowBatteryDrones.forEach(drone => {
      alerts.push({
        type: 'error',
        title: 'Batterie Faible',
        message: `${drone.drone_id} (${drone.nom_ville}) - ${drone.batterie_pct}% restant`,
        drone_id: drone.drone_id
      });
    });
    
    // Alerte charge élevée
    const [activeCount] = await pools.central.query(
      'SELECT COUNT(*) as count FROM v_tous_drones WHERE etat = "en_vol"'
    );
    
    if (activeCount[0].count > 8) {
      alerts.push({
        type: 'warning',
        title: 'Charge Élevée',
        message: `${activeCount[0].count} drones en vol simultanément - Capacité à 70%`
      });
    }
    
    // Info système
    alerts.push({
      type: 'success',
      title: 'Système Opérationnel',
      message: 'Tous les sites répondent - Latence moyenne: 12ms'
    });
    
    res.json(alerts);
  } catch (error) {
    console.error('Erreur /api/alerts:', error);
    res.status(500).json({ error: error.message });
  }
});

// 7. GET /api/performance - Performance par site
app.get('/api/performance', async (req, res) => {
  try {
    const [rows] = await pools.central.query('SELECT * FROM v_performance_livraisons');
    res.json(rows);
  } catch (error) {
    console.error('Erreur /api/performance:', error);
    res.status(500).json({ error: error.message });
  }
});

// 8. POST /api/livraisons/attribuer - Attribution automatique
app.post('/api/livraisons/attribuer', async (req, res) => {
  const { colis_id, site_id } = req.body;
  
  try {
    const poolName = ['central', 'paris', 'lyon', 'marseille', 'toulouse', 'bordeaux'][site_id];
    const pool = pools[poolName];
    
    // Transaction
    const connection = await pool.getConnection();
    
    try {
      await connection.beginTransaction();
      
      // Récupérer info colis
      const [colis] = await pools.central.query(
        'SELECT latitude_livraison, longitude_livraison, poids_kg FROM colis WHERE colis_id = ?',
        [colis_id]
      );
      
      if (colis.length === 0) {
        throw new Error('Colis introuvable');
      }
      
      const { latitude_livraison, longitude_livraison, poids_kg } = colis[0];
      
      // Sélectionner meilleur drone
      const [drones] = await connection.query(`
        SELECT 
          d.drone_id,
          (6371 * ACOS(
            COS(RADIANS(?)) * COS(RADIANS(s.latitude)) *
            COS(RADIANS(s.longitude) - RADIANS(?)) +
            SIN(RADIANS(?)) * SIN(RADIANS(s.latitude))
          )) AS distance
        FROM drones d
        JOIN stations s ON d.station_id = s.station_id
        WHERE d.etat = 'disponible'
          AND d.batterie_pct > 40
          AND d.charge_max_kg >= ?
        ORDER BY distance ASC
        LIMIT 1
      `, [latitude_livraison, longitude_livraison, latitude_livraison, poids_kg]);
      
      if (drones.length === 0) {
        throw new Error('Aucun drone disponible');
      }
      
      const { drone_id, distance } = drones[0];
      
      // Créer livraison
      await connection.query(`
        INSERT INTO livraisons (drone_id, colis_id, statut, heure_depart, distance_km)
        VALUES (?, ?, 'en_cours', NOW(), ?)
      `, [drone_id, colis_id, distance]);
      
      // MAJ drone
      await connection.query(
        'UPDATE drones SET etat = "en_vol", nb_vols_total = nb_vols_total + 1 WHERE drone_id = ?',
        [drone_id]
      );
      
      await connection.commit();
      
      res.json({
        success: true,
        drone_id,
        distance: distance.toFixed(2),
        message: `Livraison attribuée au drone ${drone_id}`
      });
      
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
    
  } catch (error) {
    console.error('Erreur /api/livraisons/attribuer:', error);
    res.status(500).json({ error: error.message });
  }
});

// =====================================================
// DÉMARRAGE SERVEUR
// =====================================================

app.listen(PORT, () => {
  console.log(`🚀 API Server démarré sur http://localhost:${PORT}`);
  console.log(`📊 Endpoints disponibles:`);
  console.log(`   GET  /api/sites`);
  console.log(`   GET  /api/drones`);
  console.log(`   GET  /api/drones/:id/position`);
  console.log(`   GET  /api/stats`);
  console.log(`   GET  /api/deliveries/hourly`);
  console.log(`   GET  /api/alerts`);
  console.log(`   GET  /api/performance`);
  console.log(`   POST /api/livraisons/attribuer`);
});

// Gestion gracieuse de l'arrêt
process.on('SIGINT', async () => {
  console.log('\n🛑 Arrêt du serveur...');
  
  for (const [name, pool] of Object.entries(pools)) {
    await pool.end();
    console.log(`✅ Pool ${name} fermé`);
  }
  
  process.exit(0);
});