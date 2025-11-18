import React, { useState, useEffect } from 'react';
const Card = ({ children, className }) => <div className={`p-4 bg-white rounded-lg shadow ${className}`}>{children}</div>;
const CardContent = ({ children, className }) => <div className={className}>{children}</div>;
const CardHeader = ({ children, className }) => <div className={`border-b pb-2 mb-2 ${className}`}>{children}</div>;
const CardTitle = ({ children, className }) => <h2 className={`font-bold text-lg ${className}`}>{children}</h2>;

import { AlertCircle, MapPin, Battery, TrendingUp, Activity, Plane } from 'lucide-react';

// Données simulées pour le dashboard (en production: connexion MySQL)
const generateMockData = () => {
  const sites = [
    { id: 1, name: 'Paris', lat: 48.856614, lon: 2.352222, color: '#ef4444' },
    { id: 2, name: 'Lyon', lat: 45.764043, lon: 4.835659, color: '#3b82f6' },
    { id: 3, name: 'Marseille', lat: 43.296482, lon: 5.369780, color: '#10b981' },
    { id: 4, name: 'Toulouse', lat: 43.604652, lon: 1.444209, color: '#f59e0b' },
    { id: 5, name: 'Bordeaux', lat: 44.837789, lon: -0.579180, color: '#8b5cf6' }
  ];

  const drones = [
    // Paris
    { id: 'DR-PAR-001', site: 'Paris', siteId: 1, lat: 48.869847, lon: 2.308000, status: 'en_vol', battery: 72, altitude: 120, speed: 55, model: 'Standard' },
    { id: 'DR-PAR-002', site: 'Paris', siteId: 1, lat: 49.009722, lon: 2.547778, status: 'disponible', battery: 88, altitude: 0, speed: 0, model: 'Heavy' },
    { id: 'DR-PAR-003', site: 'Paris', siteId: 1, lat: 48.840556, lon: 2.321111, status: 'charge', battery: 45, altitude: 0, speed: 0, model: 'Compact' },
    { id: 'DR-PAR-004', site: 'Paris', siteId: 1, lat: 48.860000, lon: 2.340000, status: 'disponible', battery: 100, altitude: 0, speed: 0, model: 'Medical' },
    { id: 'DR-PAR-005', site: 'Paris', siteId: 1, lat: 48.852000, lon: 2.355000, status: 'en_vol', battery: 65, altitude: 110, speed: 62, model: 'Standard' },
    // Lyon
    { id: 'DR-LYO-001', site: 'Lyon', siteId: 2, lat: 45.760833, lon: 4.859444, status: 'disponible', battery: 92, altitude: 0, speed: 0, model: 'Standard' },
    { id: 'DR-LYO-002', site: 'Lyon', siteId: 2, lat: 45.757480, lon: 4.832000, status: 'en_vol', battery: 78, altitude: 95, speed: 58, model: 'Heavy' },
    { id: 'DR-LYO-003', site: 'Lyon', siteId: 2, lat: 45.745000, lon: 4.815000, status: 'disponible', battery: 95, altitude: 0, speed: 0, model: 'Compact' },
    // Marseille
    { id: 'DR-MAR-001', site: 'Marseille', siteId: 3, lat: 43.296482, lon: 5.369780, status: 'disponible', battery: 90, altitude: 0, speed: 0, model: 'Standard' },
    { id: 'DR-MAR-002', site: 'Marseille', siteId: 3, lat: 43.305000, lon: 5.387000, status: 'en_vol', battery: 82, altitude: 115, speed: 65, model: 'Medical' },
    { id: 'DR-MAR-003', site: 'Marseille', siteId: 3, lat: 43.260000, lon: 5.395000, status: 'disponible', battery: 85, altitude: 0, speed: 0, model: 'Heavy' },
    // Toulouse
    { id: 'DR-TOU-001', site: 'Toulouse', siteId: 4, lat: 43.604652, lon: 1.444209, status: 'disponible', battery: 88, altitude: 0, speed: 0, model: 'Standard' },
    { id: 'DR-TOU-002', site: 'Toulouse', siteId: 4, lat: 43.610000, lon: 1.450000, status: 'en_vol', battery: 68, altitude: 105, speed: 60, model: 'Compact' },
    // Bordeaux
    { id: 'DR-BOR-001', site: 'Bordeaux', siteId: 5, lat: 44.837789, lon: -0.579180, status: 'disponible', battery: 91, altitude: 0, speed: 0, model: 'Standard' },
    { id: 'DR-BOR-002', site: 'Bordeaux', siteId: 5, lat: 44.850000, lon: -0.570000, status: 'en_vol', battery: 75, altitude: 100, speed: 57, model: 'Medical' }
  ];

  const deliveries = Array.from({ length: 24 }, (_, i) => ({
    hour: i,
    completed: Math.floor(Math.random() * 50) + 20,
    failed: Math.floor(Math.random() * 5),
    inProgress: Math.floor(Math.random() * 15) + 5
  }));

  const stats = {
    totalDrones: drones.length,
    activeDrones: drones.filter(d => d.status === 'en_vol').length,
    availableDrones: drones.filter(d => d.status === 'disponible').length,
    deliveriesToday: 1247,
    successRate: 97.8,
    avgDeliveryTime: 23,
    lowBattery: drones.filter(d => d.battery < 30).length
  };

  return { sites, drones, deliveries, stats };
};

const Dashboard = () => {
  const [data, setData] = useState(generateMockData());
  const [selectedSite, setSelectedSite] = useState('all');
  const [autoRefresh, setAutoRefresh] = useState(true);

  // Simulation de rafraîchissement des données
  useEffect(() => {
    if (!autoRefresh) return;
    
    const interval = setInterval(() => {
      setData(prevData => {
        const newDrones = prevData.drones.map(drone => {
          if (drone.status === 'en_vol') {
            return {
              ...drone,
              battery: Math.max(20, drone.battery - Math.floor(Math.random() * 3)),
              lat: drone.lat + (Math.random() - 0.5) * 0.005,
              lon: drone.lon + (Math.random() - 0.5) * 0.005,
              altitude: 80 + Math.floor(Math.random() * 60),
              speed: 45 + Math.floor(Math.random() * 30)
            };
          }
          return drone;
        });
        
        return {
          ...prevData,
          drones: newDrones,
          stats: {
            ...prevData.stats,
            activeDrones: newDrones.filter(d => d.status === 'en_vol').length,
            lowBattery: newDrones.filter(d => d.battery < 30).length
          }
        };
      });
    }, 2000);

    return () => clearInterval(interval);
  }, [autoRefresh]);

  const filteredDrones = selectedSite === 'all' 
    ? data.drones 
    : data.drones.filter(d => d.siteId === parseInt(selectedSite));

  const getStatusColor = (status) => {
    const colors = {
      'en_vol': 'text-blue-600 bg-blue-100',
      'disponible': 'text-green-600 bg-green-100',
      'charge': 'text-yellow-600 bg-yellow-100',
      'maintenance': 'text-red-600 bg-red-100'
    };
    return colors[status] || 'text-gray-600 bg-gray-100';
  };

  const getBatteryColor = (battery) => {
    if (battery > 70) return 'text-green-600';
    if (battery > 30) return 'text-yellow-600';
    return 'text-red-600';
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 p-4">
      {/* Header */}
      <div className="mb-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold text-slate-800 flex items-center gap-3">
              <Plane className="text-blue-600" size={36} />
              Système de Gestion de Flotte de Drones
            </h1>
            <p className="text-slate-600 mt-1">Base de Données Répartie - Monitoring Temps Réel</p>
          </div>
          <div className="flex gap-3">
            <select 
              value={selectedSite}
              onChange={(e) => setSelectedSite(e.target.value)}
              className="px-4 py-2 border border-slate-300 rounded-lg bg-white shadow-sm"
            >
              <option value="all">Tous les sites</option>
              {data.sites.map(site => (
                <option key={site.id} value={site.id}>{site.name}</option>
              ))}
            </select>
            <button
              onClick={() => setAutoRefresh(!autoRefresh)}
              className={`px-4 py-2 rounded-lg font-medium shadow-sm ${
                autoRefresh 
                  ? 'bg-blue-600 text-white' 
                  : 'bg-white border border-slate-300 text-slate-700'
              }`}
            >
              {autoRefresh ? '⏸ Pause' : '▶ Auto-refresh'}
            </button>
          </div>
        </div>
      </div>

      {/* KPI Cards */}
      <div className="grid grid-cols-4 gap-4 mb-6">
        <Card className="shadow-lg border-l-4 border-l-blue-600">
          <CardContent className="pt-6">
            <div className="flex justify-between items-start">
              <div>
                <p className="text-sm text-slate-600 font-medium">Drones Actifs</p>
                <p className="text-3xl font-bold text-slate-800 mt-2">
                  {data.stats.activeDrones}<span className="text-lg text-slate-500">/{data.stats.totalDrones}</span>
                </p>
              </div>
              <Activity className="text-blue-600" size={28} />
            </div>
          </CardContent>
        </Card>

        <Card className="shadow-lg border-l-4 border-l-green-600">
          <CardContent className="pt-6">
            <div className="flex justify-between items-start">
              <div>
                <p className="text-sm text-slate-600 font-medium">Livraisons Aujourd'hui</p>
                <p className="text-3xl font-bold text-slate-800 mt-2">{data.stats.deliveriesToday}</p>
              </div>
              <TrendingUp className="text-green-600" size={28} />
            </div>
          </CardContent>
        </Card>

        <Card className="shadow-lg border-l-4 border-l-purple-600">
          <CardContent className="pt-6">
            <div className="flex justify-between items-start">
              <div>
                <p className="text-sm text-slate-600 font-medium">Taux de Réussite</p>
                <p className="text-3xl font-bold text-slate-800 mt-2">{data.stats.successRate}%</p>
              </div>
              <div className="text-purple-600 text-2xl">✓</div>
            </div>
          </CardContent>
        </Card>

        <Card className="shadow-lg border-l-4 border-l-orange-600">
          <CardContent className="pt-6">
            <div className="flex justify-between items-start">
              <div>
                <p className="text-sm text-slate-600 font-medium">Temps Moyen</p>
                <p className="text-3xl font-bold text-slate-800 mt-2">{data.stats.avgDeliveryTime} <span className="text-lg">min</span></p>
              </div>
              <div className="text-orange-600 text-2xl">⏱</div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Main Content */}
      <div className="grid grid-cols-3 gap-6">
        {/* Map Visualization */}
        <Card className="col-span-2 shadow-xl">
          <CardHeader className="border-b bg-gradient-to-r from-slate-50 to-slate-100">
            <CardTitle className="flex items-center gap-2">
              <MapPin className="text-blue-600" size={24} />
              Carte des Drones en Temps Réel
            </CardTitle>
          </CardHeader>
          <CardContent className="p-0">
            <div className="relative h-[600px] bg-slate-100">
              {/* Simplified Map Visualization */}
              <svg className="w-full h-full" viewBox="0 -200 1000 1200">
                {/* Background Grid */}
                <defs>
                  <pattern id="grid" width="50" height="50" patternUnits="userSpaceOnUse">
                    <path d="M 50 0 L 0 0 0 50" fill="none" stroke="#e2e8f0" strokeWidth="1"/>
                  </pattern>
                </defs>
                <rect width="1000" height="1200" fill="url(#grid)" />
                
                {/* Sites (Stations) */}
                {data.sites.map(site => {
                  const x = (site.lon + 5) * 100;
                  const y = (48 - site.lat) * 100 + 400;
                  return (
                    <g key={site.id}>
                      <circle cx={x} cy={y} r="30" fill={site.color} opacity="0.2" />
                      <circle cx={x} cy={y} r="15" fill={site.color} opacity="0.6" />
                      <circle cx={x} cy={y} r="8" fill={site.color} />
                      <text x={x} y={y + 35} textAnchor="middle" className="text-xs font-bold fill-slate-700">
                        {site.name}
                      </text>
                    </g>
                  );
                })}
                
                {/* Drones */}
                {filteredDrones.map(drone => {
                  const x = (drone.lon + 5) * 100;
                  const y = (48 - drone.lat) * 100 + 400;
                  const site = data.sites.find(s => s.id === drone.siteId);
                  
                  return (
                    <g key={drone.id}>
                      {drone.status === 'en_vol' && (
                        <>
                          <circle cx={x} cy={y} r="20" fill={site.color} opacity="0.1">
                            <animate attributeName="r" values="20;30;20" dur="2s" repeatCount="indefinite" />
                            <animate attributeName="opacity" values="0.1;0.05;0.1" dur="2s" repeatCount="indefinite" />
                          </circle>
                          <line 
                            x1={x} y1={y} 
                            x2={x + Math.cos(drone.speed / 10) * 15} 
                            y2={y + Math.sin(drone.speed / 10) * 15}
                            stroke={site.color} 
                            strokeWidth="2" 
                            opacity="0.5"
                          />
                        </>
                      )}
                      <circle cx={x} cy={y} r="6" fill={drone.status === 'en_vol' ? site.color : '#94a3b8'} />
                      <title>{`${drone.id} - ${drone.status} - ${drone.battery}%`}</title>
                    </g>
                  );
                })}
              </svg>
            </div>
          </CardContent>
        </Card>

        {/* Drone Status List */}
        <Card className="shadow-xl">
          <CardHeader className="border-b bg-gradient-to-r from-slate-50 to-slate-100">
            <CardTitle className="flex items-center gap-2">
              <Battery className="text-green-600" size={24} />
              État des Drones ({filteredDrones.length})
            </CardTitle>
          </CardHeader>
          <CardContent className="p-0">
            <div className="h-[600px] overflow-y-auto">
              {filteredDrones.map(drone => (
                <div 
                  key={drone.id}
                  className="p-4 border-b hover:bg-slate-50 transition-colors"
                >
                  <div className="flex justify-between items-start mb-2">
                    <div>
                      <p className="font-semibold text-slate-800">{drone.id}</p>
                      <p className="text-xs text-slate-500">{drone.model} • {drone.site}</p>
                    </div>
                    <span className={`px-2 py-1 rounded-full text-xs font-medium ${getStatusColor(drone.status)}`}>
                      {drone.status.replace('_', ' ')}
                    </span>
                  </div>
                  
                  <div className="space-y-2">
                    <div className="flex items-center gap-2">
                      <Battery className={getBatteryColor(drone.battery)} size={16} />
                      <div className="flex-1">
                        <div className="flex justify-between text-xs mb-1">
                          <span className="text-slate-600">Batterie</span>
                          <span className={`font-semibold ${getBatteryColor(drone.battery)}`}>
                            {drone.battery}%
                          </span>
                        </div>
                        <div className="w-full bg-slate-200 rounded-full h-2">
                          <div 
                            className={`h-2 rounded-full transition-all ${
                              drone.battery > 70 ? 'bg-green-500' :
                              drone.battery > 30 ? 'bg-yellow-500' : 'bg-red-500'
                            }`}
                            style={{ width: `${drone.battery}%` }}
                          />
                        </div>
                      </div>
                    </div>
                    
                    {drone.status === 'en_vol' && (
                      <div className="grid grid-cols-2 gap-2 text-xs">
                        <div className="bg-blue-50 p-2 rounded">
                          <p className="text-slate-600">Altitude</p>
                          <p className="font-semibold text-blue-700">{drone.altitude}m</p>
                        </div>
                        <div className="bg-purple-50 p-2 rounded">
                          <p className="text-slate-600">Vitesse</p>
                          <p className="font-semibold text-purple-700">{drone.speed} km/h</p>
                        </div>
                      </div>
                    )}
                  </div>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Delivery Analytics */}
      <div className="grid grid-cols-2 gap-6 mt-6">
        <Card className="shadow-xl">
          <CardHeader className="border-b bg-gradient-to-r from-slate-50 to-slate-100">
            <CardTitle>Livraisons par Heure (Aujourd'hui)</CardTitle>
          </CardHeader>
          <CardContent className="pt-6">
            <div className="h-64 flex items-end justify-between gap-1">
              {data.deliveries.slice(6, 22).map((delivery, i) => {
                const maxHeight = Math.max(...data.deliveries.map(d => d.completed + d.inProgress));
                
                return (
                  <div key={i} className="flex-1 flex flex-col items-center gap-1">
                    <div className="w-full flex flex-col justify-end" style={{ height: '200px' }}>
                      <div 
                        className="w-full bg-green-500 rounded-t transition-all hover:bg-green-600"
                        style={{ height: `${(delivery.completed / maxHeight) * 200}px` }}
                        title={`Complétées: ${delivery.completed}`}
                      />
                      <div 
                        className="w-full bg-blue-500 transition-all hover:bg-blue-600"
                        style={{ height: `${(delivery.inProgress / maxHeight) * 200}px` }}
                        title={`En cours: ${delivery.inProgress}`}
                      />
                      {delivery.failed > 0 && (
                        <div 
                          className="w-full bg-red-500 transition-all hover:bg-red-600"
                          style={{ height: `${(delivery.failed / maxHeight) * 200}px` }}
                          title={`Échecs: ${delivery.failed}`}
                        />
                      )}
                    </div>
                    <span className="text-xs text-slate-600 font-medium">
                      {delivery.hour}h
                    </span>
                  </div>
                );
              })}
            </div>
            <div className="flex justify-center gap-6 mt-4 text-sm">
              <div className="flex items-center gap-2">
                <div className="w-3 h-3 bg-green-500 rounded" />
                <span className="text-slate-600">Complétées</span>
              </div>
              <div className="flex items-center gap-2">
                <div className="w-3 h-3 bg-blue-500 rounded" />
                <span className="text-slate-600">En cours</span>
              </div>
              <div className="flex items-center gap-2">
                <div className="w-3 h-3 bg-red-500 rounded" />
                <span className="text-slate-600">Échecs</span>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card className="shadow-xl">
          <CardHeader className="border-b bg-gradient-to-r from-slate-50 to-slate-100">
            <CardTitle className="flex items-center gap-2">
              <AlertCircle className="text-orange-600" size={24} />
              Alertes et Notifications
            </CardTitle>
          </CardHeader>
          <CardContent className="pt-6">
            <div className="space-y-3">
              {data.drones
                .filter(d => d.battery < 30)
                .map(drone => (
                  <div key={drone.id} className="flex items-start gap-3 p-3 bg-red-50 border border-red-200 rounded-lg">
                    <AlertCircle className="text-red-600 flex-shrink-0 mt-0.5" size={20} />
                    <div className="flex-1">
                      <p className="font-semibold text-red-900 text-sm">Batterie Faible</p>
                      <p className="text-xs text-red-700 mt-1">
                        {drone.id} ({drone.site}) - {drone.battery}% restant
                        {drone.status === 'en_vol' && ' - Retour immédiat recommandé'}
                      </p>
                    </div>
                  </div>
                ))
              }
              
              {data.stats.activeDrones > 8 && (
                <div className="flex items-start gap-3 p-3 bg-orange-50 border border-orange-200 rounded-lg">
                  <AlertCircle className="text-orange-600 flex-shrink-0 mt-0.5" size={20} />
                  <div className="flex-1">
                    <p className="font-semibold text-orange-900 text-sm">Charge Élevée</p>
                    <p className="text-xs text-orange-700 mt-1">
                      {data.stats.activeDrones} drones en vol simultanément - Capacité à 70%
                    </p>
                  </div>
                </div>
              )}
              
              <div className="flex items-start gap-3 p-3 bg-green-50 border border-green-200 rounded-lg">
                <div className="text-green-600 flex-shrink-0 mt-0.5 text-xl">✓</div>
                <div className="flex-1">
                  <p className="font-semibold text-green-900 text-sm">Système Opérationnel</p>
                  <p className="text-xs text-green-700 mt-1">
                    Tous les sites répondent - Latence moyenne: 12ms
                  </p>
                </div>
              </div>

              <div className="flex items-start gap-3 p-3 bg-blue-50 border border-blue-200 rounded-lg">
                <div className="text-blue-600 flex-shrink-0 mt-0.5 text-xl">ℹ</div>
                <div className="flex-1">
                  <p className="font-semibold text-blue-900 text-sm">Synchronisation BD</p>
                  <p className="text-xs text-blue-700 mt-1">
                    Dernière réplication: il y a 2 min - 5 sites synchronisés
                  </p>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Footer */}
      <div className="mt-6 text-center text-sm text-slate-500">
        <p>Architecture Répartie: 5 Serveurs MySQL • Fragmentation Horizontale par site_id • Mise à jour: {new Date().toLocaleTimeString('fr-FR')}</p>
      </div>
    </div>
  );
};

export default Dashboard;