import '../model/marker_model.dart';

/// Sample markers for every sample trail in sample_trails.dart.
/// Matching trail IDs: 'poon-hill', 'phewa-ridge', 'sarangkot', 'abc',
/// 'shivapuri', 'langtang', 'phulchoki', 'muktinath', 'panchase'.
const sampleMarkers = <MarkerModel>[
  // Poon Hill Trail ('poon-hill')
  MarkerModel(
    id: 'ph-1',
    trailId: 'poon-hill',
    title: 'Ghorepani Teahouse Lodge',
    description: 'Cozy teahouse with hot showers and warm tea.',
    latitude: 28.4012,
    longitude: 83.6998,
    type: 'teahouse',
  ),
  MarkerModel(
    id: 'ph-2',
    trailId: 'poon-hill',
    title: 'Poon Hill Sunrise Viewpoint',
    description: '360° view of Annapurna & Dhaulagiri ranges.',
    latitude: 28.3995,
    longitude: 83.6820,
    type: 'viewpoint',
  ),
  MarkerModel(
    id: 'ph-3',
    trailId: 'poon-hill',
    title: 'Banthanti Natural Water Spring',
    description: 'Clean mountain spring water filling station.',
    latitude: 28.3810,
    longitude: 83.7120,
    type: 'water',
  ),

  // Phewa Ridge ('phewa-ridge')
  MarkerModel(
    id: 'pr-1',
    trailId: 'phewa-ridge',
    title: 'World Peace Pagoda Viewpoint',
    description: 'Panoramic views over Phewa Lake and Pokhara Valley.',
    latitude: 28.2010,
    longitude: 83.9480,
    type: 'viewpoint',
  ),
  MarkerModel(
    id: 'pr-2',
    trailId: 'phewa-ridge',
    title: 'Pumdikot Trailhead Campsite',
    description: 'Scenic ridge camping spot above Pokhara.',
    latitude: 28.1880,
    longitude: 83.9350,
    type: 'campsite',
  ),

  // Sarangkot ('sarangkot')
  MarkerModel(
    id: 'sk-1',
    trailId: 'sarangkot',
    title: 'Sarangkot Tower Viewpoint',
    description: 'Sunrise view over Machhapuchhre (Fishtail).',
    latitude: 28.2435,
    longitude: 83.9485,
    type: 'viewpoint',
  ),
  MarkerModel(
    id: 'sk-2',
    trailId: 'sarangkot',
    title: 'Old Village Teahouse',
    description: 'Local snacks and fresh milk tea.',
    latitude: 28.2390,
    longitude: 83.9510,
    type: 'teahouse',
  ),

  // Annapurna Base Camp ('abc')
  MarkerModel(
    id: 'abc-1',
    trailId: 'abc',
    title: 'Machhapuchhre Base Camp (MBC)',
    description: 'High altitude teahouse sanctuary before ABC.',
    latitude: 28.5150,
    longitude: 83.8900,
    type: 'teahouse',
  ),
  MarkerModel(
    id: 'abc-2',
    trailId: 'abc',
    title: 'Annapurna Sanctuary Peak Marker',
    description: '4,130m altitude surrounded by 360° glaciers.',
    latitude: 28.5300,
    longitude: 83.8780,
    type: 'peak',
  ),
  MarkerModel(
    id: 'abc-3',
    trailId: 'abc',
    title: 'Jhinu Hot Springs Water Stop',
    description: 'Natural riverside thermal hot springs.',
    latitude: 28.4110,
    longitude: 83.8210,
    type: 'water',
  ),

  // Shivapuri ('shivapuri')
  MarkerModel(
    id: 'sp-1',
    trailId: 'shivapuri',
    title: 'Nagi Gompa Nunnery',
    description: 'Peaceful Buddhist monastery and rest shelter.',
    latitude: 27.7850,
    longitude: 85.3710,
    type: 'shelter',
  ),
  MarkerModel(
    id: 'sp-2',
    trailId: 'shivapuri',
    title: 'Bagdwar Holy Water Source',
    description: 'Sacred origin of the Bagmati River.',
    latitude: 27.8020,
    longitude: 85.3850,
    type: 'water',
  ),

  // Langtang ('langtang')
  MarkerModel(
    id: 'lt-1',
    trailId: 'langtang',
    title: 'Kyanjin Gompa Teahouse',
    description: 'Famous yak cheese factory & teahouse village.',
    latitude: 28.2113,
    longitude: 85.5670,
    type: 'teahouse',
  ),
  MarkerModel(
    id: 'lt-2',
    trailId: 'langtang',
    title: 'Kyanjin Ri Peak (4,773m)',
    description: 'Dramatic peak viewpoint overlooking Langtang Lirung.',
    latitude: 28.2250,
    longitude: 85.5780,
    type: 'peak',
  ),

  // Phulchoki ('phulchoki')
  MarkerModel(
    id: 'pc-1',
    trailId: 'phulchoki',
    title: 'Godawari Botanical Rest Area',
    description: 'Shaded shelter and water station.',
    latitude: 27.5920,
    longitude: 85.3820,
    type: 'shelter',
  ),
  MarkerModel(
    id: 'pc-2',
    trailId: 'phulchoki',
    title: 'Phulchoki Summit Radio Tower Viewpoint',
    description: 'Highest point in Kathmandu Valley rim (2,780m).',
    latitude: 27.5750,
    longitude: 85.4010,
    type: 'viewpoint',
  ),

  // Muktinath ('muktinath')
  MarkerModel(
    id: 'mk-1',
    trailId: 'muktinath',
    title: '108 Waterspouts Shrine',
    description: 'Sacred Hindu 108 water taps pilgrimage site.',
    latitude: 28.8171,
    longitude: 83.8717,
    type: 'water',
  ),
  MarkerModel(
    id: 'mk-2',
    trailId: 'muktinath',
    title: 'Ranipauwa Pilgrims Teahouse',
    description: 'Teahouse for pilgrims and trekkers in Mustang.',
    latitude: 28.8150,
    longitude: 83.8690,
    type: 'teahouse',
  ),

  // Panchase ('panchase')
  MarkerModel(
    id: 'ps-1',
    trailId: 'panchase',
    title: 'Panchase Ridge Campsite Ground',
    description: 'Open grassy campsite with Machhapuchhre view.',
    latitude: 28.2395,
    longitude: 83.8960,
    type: 'campsite',
  ),
  MarkerModel(
    id: 'ps-2',
    trailId: 'panchase',
    title: 'Panchase Peak Temple Viewpoint',
    description: 'Sacred hilltop shrine at 2,500m altitude.',
    latitude: 28.2410,
    longitude: 83.8990,
    type: 'viewpoint',
  ),
];
