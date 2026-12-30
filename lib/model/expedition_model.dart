import 'package:flutter/material.dart';

import 'trail_model.dart';

/// One stage of a trek (shown in "Trek Stages & Key Waypoints").
class ExpeditionStage {
  final String number, title, detail, note;
  final bool crux; // the hardest / most important stage (dark green card)
  const ExpeditionStage({
    required this.number,
    required this.title,
    required this.detail,
    required this.note,
    this.crux = false,
  });
}

/// A point on the elevation profile.
class ExpeditionWaypoint {
  final String name;
  final int altitude; // metres
  const ExpeditionWaypoint(this.name, this.altitude);
}

class ExpeditionHighlight {
  final IconData icon;
  final String label;
  const ExpeditionHighlight(this.icon, this.label);
}

/// NOTE: reviews below are sample content. Replace with real data later.
class ExpeditionReview {
  final String name, role, date, text;
  final int helpful;
  final double rating;
  const ExpeditionReview({
    required this.name,
    required this.role,
    required this.date,
    required this.text,
    required this.helpful,
    this.rating = 5,
  });
}

class ExpeditionModel {
  final String id, image, title, region;
  final String levelBadge, maxAltLabel, rankLabel;
  final double rating;
  final String reviewCount;
  final int photos, offlineMb;

  /// Trailhead / start point, used by the map screen.
  final double lat, lng;

  // Metric tiles
  final String distance, distanceSub, gain, gainSub, pace, paceSub, grade, gradeSub;

  // Advisory
  final String advisoryTitle, advisoryText;

  // Elevation profile
  final List<ExpeditionWaypoint> profile;
  final String totalLabel, avgClimb, descent;

  // Overview
  final String about;
  final List<ExpeditionHighlight> highlights;
  final String stagesTotal;
  final List<ExpeditionStage> stages;
  final List<ExpeditionReview> reviews;

  // "Expedition" tab
  final List<String> bestSeason, permits, packing, acclimatization, proTips;
  final String safetyTitle; // heading of the safety list
  /// true = profile values are metres above the trailhead (estimated)
  final bool relativeProfile;

  const ExpeditionModel({
    required this.id,
    required this.image,
    required this.title,
    required this.region,
    required this.levelBadge,
    required this.maxAltLabel,
    required this.rankLabel,
    required this.rating,
    required this.reviewCount,
    required this.photos,
    required this.offlineMb,
    required this.lat,
    required this.lng,
    required this.distance,
    required this.distanceSub,
    required this.gain,
    required this.gainSub,
    required this.pace,
    required this.paceSub,
    required this.grade,
    required this.gradeSub,
    required this.advisoryTitle,
    required this.advisoryText,
    required this.profile,
    required this.totalLabel,
    required this.avgClimb,
    required this.descent,
    required this.about,
    required this.highlights,
    required this.stagesTotal,
    required this.stages,
    required this.reviews,
    required this.bestSeason,
    required this.permits,
    required this.packing,
    required this.acclimatization,
    required this.proTips,
    this.safetyTitle = 'Acclimatization Rules',
    this.relativeProfile = false,
  });
}

/// All expedition content lives here. Add a new trek = add a new const.
class ExpeditionData {
  static const annapurna = ExpeditionModel(
    id: 'annapurna',
    image: 'assets/images/annapurna.jpg',
    title: 'Annapurna Circuit: Thorong La Pass',
    region: 'Manang & Mustang â€¢ Gandaki, Nepal',
    levelBadge: 'Moderate â€¢ ACAP + TIMS',
    maxAltLabel: 'Max 5,416 m',
    rankLabel: 'Top Ranked #1 Nepal Trek',
    rating: 4.9,
    reviewCount: '1,842',
    photos: 18,
    offlineMb: 54,
    lat: 28.2333, // Besisahar trailhead
    lng: 84.3833,
    distance: '160 km',
    distanceSub: 'Circuit Loop',
    gain: '+5,416 m',
    gainSub: 'Thorong La Pass',
    pace: '12â€“14 Days',
    paceSub: 'Teahouse Trek',
    grade: 'Mod / Alpine',
    gradeSub: 'Class 2 Non-tech',
    advisoryTitle: 'Mandatory Altitude Protocol',
    advisoryText:
    'Minimum 48-hour acclimatization required in Manang (3,519m). Current reports indicate compact hardpack snow & wind chill -14Â°C above Thorong Phedi (4,525m).',
    profile: [
      ExpeditionWaypoint('Besisahar', 820),
      ExpeditionWaypoint('Bahundanda', 1310),
      ExpeditionWaypoint('Dharapani', 1860),
      ExpeditionWaypoint('Chame', 2670),
      ExpeditionWaypoint('Pisang', 3300),
      ExpeditionWaypoint('Manang', 3519),
      ExpeditionWaypoint('Yak Kharka', 4018),
      ExpeditionWaypoint('Thorong Phedi', 4525),
      ExpeditionWaypoint('Thorong La', 5416),
      ExpeditionWaypoint('Muktinath', 3800),
      ExpeditionWaypoint('Jomsom', 2720),
    ],
    totalLabel: '160 km Total',
    avgClimb: 'Avg climb: +580m / day',
    descent: 'Descent: -1,850m day 10',
    about:
    'A quintessential Himalayan traverse circumambulating the Annapurna massif. Walk through subtropical bamboo forests and rhododendron woods before ascending into the rain-shadow high alpine plateaus of the Tibetan borderland. Teahouses every 3â€“5 hours offer warm wood stoves, garlic dal bhat, and bed shelter.',
    highlights: [
      ExpeditionHighlight(Icons.local_cafe_outlined, 'Teahouses & Dal Bhat'),
      ExpeditionHighlight(Icons.cloud_done_outlined, '100% Topo Map Offline'),
      ExpeditionHighlight(Icons.pets_outlined, 'Pack Animal Support'),
      ExpeditionHighlight(Icons.medical_services_outlined, '3 Helipad Evac Zones'),
    ],
    stagesTotal: '12 Stages Total',
    // Typical 12-day itinerary. Times and altitudes are approximate and many
    // trekkers shorten the first days by jeep.
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Besisahar â†’ Bahundanda',
        detail: '820m â†’ 1,310m â€¢ ~5h trek',
        note:
        'Start in the Marsyangdi valley. Many trekkers take a jeep for the first days to save time, which is fine.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Bahundanda â†’ Chamje',
        detail: '1,310m â†’ 1,430m â€¢ via Jagat â€¢ ~6h',
        note:
        'Rice terraces, waterfalls and suspension bridges. The valley narrows and the climate is still warm and subtropical.',
      ),
      ExpeditionStage(
        number: '03',
        title: 'Chamje â†’ Dharapani',
        detail: '1,430m â†’ 1,860m â€¢ via Tal â€¢ ~6h',
        note:
        'You enter Manang district near Tal, a village beside a wide river flat. The landscape starts turning alpine.',
      ),
      ExpeditionStage(
        number: '04',
        title: 'Dharapani â†’ Chame',
        detail: '1,860m â†’ 2,670m â€¢ pine forest â€¢ ~6h',
        note:
        'Pine and fir forest with the first views of Annapurna II. Chame is the district headquarters and has natural hot springs nearby.',
      ),
      ExpeditionStage(
        number: '05',
        title: 'Chame â†’ Pisang',
        detail: '2,670m â†’ 3,300m â€¢ apple orchards â€¢ ~5h',
        note:
        'The valley turns drier and more Tibetan in feel, under the huge curved rock face of Paungda Danda. Choose Lower or Upper Pisang.',
      ),
      ExpeditionStage(
        number: '06',
        title: 'Pisang â†’ Manang',
        detail: '3,300m â†’ 3,519m â€¢ high route via Ngawal â€¢ ~6h',
        note:
        'The high route via Ngawal has far better views of Annapurna III and Gangapurna and helps with acclimatization.',
      ),
      ExpeditionStage(
        number: '07',
        title: 'Manang Rest Day (Acclimatize)',
        detail: '3,519m â€¢ Ice Lake side hike to ~4,600m â€¢ sleep low',
        note:
        'Spend two nights in Manang. Walk to Gangapurna Lake or climb toward Ice Lake, then sleep back at 3,500m. The local altitude clinic gives daily talks.',
      ),
      ExpeditionStage(
        number: '08',
        title: 'Manang â†’ Yak Kharka',
        detail: '3,519m â†’ 4,018m â€¢ ~4h',
        note:
        'A short day above the treeline. Walk slowly and drink plenty of water. Short days here protect you on the pass.',
      ),
      ExpeditionStage(
        number: '09',
        title: 'Yak Kharka â†’ Thorong High Camp',
        detail: '4,018m â†’ 4,880m â€¢ via Thorong Phedi 4,525m â€¢ ~5â€“6h',
        note:
        'Take care on the steep slope near Phedi and watch for falling rock. Sleep at Phedi or push up to High Camp for a shorter pass day.',
      ),
      ExpeditionStage(
        number: '10',
        title: 'Thorong High Camp â†’ Muktinath',
        detail: 'Pass summit 5,416m â€¢ 04:00 AM start',
        note:
        'Leave by 4 AM and cross before the afternoon winds. Roughly 8â€“10 hours to Muktinath. Do not attempt in poor visibility.',
        crux: true,
      ),
      ExpeditionStage(
        number: '11',
        title: 'Muktinath â†’ Jomsom',
        detail: '3,800m â†’ 2,720m â€¢ via Kagbeni â€¢ ~7h',
        note:
        'A windy Kali Gandaki valley. Start early because the afternoon wind is strong. Kagbeni is a medieval-looking village worth a stop.',
      ),
      ExpeditionStage(
        number: '12',
        title: 'Jomsom â†’ Pokhara',
        detail: '2,720m â†’ 822m â€¢ fly ~25 min or drive',
        note:
        'Flights run in the morning when the wind is calm and can be delayed by weather. Keep a spare day in your plan.',
      ),
    ],
    reviews: [
      ExpeditionReview(
        name: 'Dawa Tenzing',
        role: 'IFMGA Certified Sherpa Guide',
        date: 'Oct 2024',
        text:
        'The route through Thorong Phedi to High Camp has late season hardpack ice in the pre-dawn hours. Microspikes or good trekking poles are strictly mandatory before 8:00 AM. Teahouse at Tilicho junction is fully operational with hot ginger-lemon tea.',
        helpful: 142,
      ),
      ExpeditionReview(
        name: 'Sarah Whitfield',
        role: 'Independent Trekker',
        date: 'Nov 2024',
        text:
        'Took 13 days with a rest day in Manang and had zero altitude issues. Dal bhat power! Start the pass early and carry a thermos.',
        helpful: 87,
        rating: 4.5,
      ),
    ],
    bestSeason: [
      'Oct â€“ Nov: Clear skies, stable weather, busiest season',
      'Mar â€“ May: Rhododendrons in bloom, warmer, some haze',
      'Dec â€“ Feb: Cold, pass often closed by snow',
      'Jun â€“ Sep: Monsoon rain on the southern side; the upper circuit is drier',
    ],
    permits: [
      'ACAP (Annapurna Conservation Area Permit)',
      'TIMS card (Trekkers Information Management System)',
      'Restricted-area fees do not apply on the main circuit',
      'Fees change often. Confirm current prices with the Nepal Tourism Board',
    ],
    packing: [
      'Layered warm clothing + down jacket (-15Â°C)',
      'Sleeping bag rated to -10Â°C',
      'Microspikes / crampons for the pass',
      'Trekking poles',
      'Water purification tablets or filter',
      'Sunglasses (Cat 3/4) + sunscreen SPF 50',
      'Headlamp + spare batteries',
      'Diamox (ask your doctor) + basic first-aid kit',
      'Cash in NPR (no ATMs above Chame)',
    ],
    acclimatization: [
      'Above 3,000m, sleep no more than 500m higher than the previous night',
      'Rest day in Manang is mandatory, not optional',
      'Drink 3â€“4 litres of water daily',
      'Headache, nausea, or dizziness: do not go higher. Descend if it worsens',
      'Never trek alone on the pass day',
    ],
    proTips: [
      'Use the offline GPX in this app. Signal is weak above Manang',
      'Order dal bhat at lunch. It is refillable and gives lasting energy',
      'Book High Camp beds a day ahead in peak season',
      'Charging above Manang costs extra. Bring a power bank',
    ],
  );

  static const langtang = ExpeditionModel(
    id: 'langtang',
    image: 'assets/images/langtang.jpg',
    title: 'Langtang Valley & Kyanjin Gompa',
    region: 'Rasuwa District â€¢ Tamang Heritage Trail',
    levelBadge: 'Moderate â€¢ LNP + TIMS',
    maxAltLabel: 'Max 4,984 m',
    rankLabel: 'Top Ranked Short Trek',
    rating: 4.8,
    reviewCount: '1,260',
    photos: 14,
    offlineMb: 38,
    lat: 28.1597, // Syabrubesi trailhead
    lng: 85.3380,
    distance: '68 km',
    distanceSub: 'Out & Back',
    gain: '+3,480 m',
    gainSub: 'To Tserko Ri',
    pace: '6â€“7 Days',
    paceSub: 'Teahouse Trek',
    grade: 'Moderate',
    gradeSub: 'Low AMS Risk',
    advisoryTitle: 'Gradual Ascent Protocol',
    advisoryText:
    'AMS can still strike above 3,500m. Do not gain more than 500m of sleeping altitude per night. Carry cash, there are no ATMs past Syabrubesi.',
    profile: [
      ExpeditionWaypoint('Syabrubesi', 1503),
      ExpeditionWaypoint('Lama Hotel', 2470),
      ExpeditionWaypoint('Langtang', 3430),
      ExpeditionWaypoint('Kyanjin Gompa', 3870),
      ExpeditionWaypoint('Tserko Ri', 4984),
    ],
    totalLabel: '68 km Total',
    avgClimb: 'Avg climb: +620m / day',
    descent: 'Descent: -3,480m over 2 days',
    about:
    'A glacial valley just north of Kathmandu, where oak and rhododendron forests give way to yak pastures beneath Langtang Lirung (7,227m). Stay in Tamang villages, visit the cheese factory at Kyanjin Gompa, and climb Tserko Ri at dawn for a panorama of the Langtang and Jugal Himal ranges.',
    highlights: [
      ExpeditionHighlight(Icons.temple_buddhist_outlined, 'Tamang Culture & Gompas'),
      ExpeditionHighlight(Icons.cloud_done_outlined, '100% Topo Map Offline'),
      ExpeditionHighlight(Icons.icecream_outlined, 'Kyanjin Yak Cheese'),
      ExpeditionHighlight(Icons.forest_outlined, 'Langtang National Park'),
    ],
    stagesTotal: '7 Stages Total',
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Syabrubesi â†’ Lama Hotel',
        detail: '1,503m â†’ 2,470m â€¢ forest climb â€¢ ~6h',
        note:
        'Climb through dense oak and rhododendron forest along the Langtang Khola. Langur monkeys and, with luck, red pandas live here.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Lama Hotel â†’ Langtang Village',
        detail: '2,470m â†’ 3,430m â€¢ ~6h',
        note:
        'The forest opens into a wide U-shaped valley with big views of Langtang Lirung (7,227m).',
      ),
      ExpeditionStage(
        number: '03',
        title: 'Langtang â†’ Kyanjin Gompa',
        detail: '3,430m â†’ 3,870m â€¢ ~3h',
        note:
        'A short day. Spend the afternoon at the cheese factory and the gompa, and sleep here two nights to acclimatize.',
      ),
      ExpeditionStage(
        number: '04',
        title: 'Kyanjin Gompa â†’ Tserko Ri',
        detail: 'Summit 4,984m â€¢ 04:30 AM start',
        note:
        'Steep, but not technical. Leave in the dark to catch sunrise and be back for breakfast. Turn around if the weather closes in.',
        crux: true,
      ),
      ExpeditionStage(
        number: '05',
        title: 'Kyanjin Gompa â†’ Lama Hotel',
        detail: '3,870m â†’ 2,470m â€¢ long descent â€¢ ~7h',
        note:
        'Retrace the valley downhill. Your knees will thank you for trekking poles.',
      ),
      ExpeditionStage(
        number: '06',
        title: 'Lama Hotel â†’ Syabrubesi',
        detail: '2,470m â†’ 1,503m â€¢ ~5h',
        note:
        'Easy descent through forest. Celebrate with hot springs at nearby Tatopani if time allows.',
      ),
      ExpeditionStage(
        number: '07',
        title: 'Syabrubesi â†’ Kathmandu',
        detail: '1,503m â†’ ~1,400m â€¢ 7â€“8h by bus or jeep',
        note:
        'Roads can be slow in monsoon. Book your seat the day before and leave early.',
      ),
    ],
    reviews: [
      ExpeditionReview(
        name: 'Pemba Lama',
        role: 'Licensed Trekking Guide',
        date: 'Oct 2024',
        text:
        'Perfect first Himalayan trek. The Tserko Ri climb is cold and steep at 5 AM but the sunrise over Langtang Lirung is worth every step. Pace yourself and stay hydrated.',
        helpful: 96,
      ),
      ExpeditionReview(
        name: 'Marta Kovacs',
        role: 'Independent Trekker',
        date: 'Apr 2024',
        text:
        'Only 7 days from Kathmandu and the teahouses were great. Rhododendrons were in full bloom in April.',
        helpful: 54,
        rating: 4.5,
      ),
    ],
    bestSeason: [
      'Mar â€“ May: Rhododendron bloom, clear mornings',
      'Oct â€“ Nov: Best visibility and stable weather',
      'Dec â€“ Feb: Cold but quiet, snow above Langtang village',
      'Jun â€“ Sep: Monsoon, leeches and landslide risk. Not recommended',
    ],
    permits: [
      'Langtang National Park entry permit',
      'TIMS card',
      'Both are bought in Kathmandu or at the Dhunche checkpoint',
      'Fees change often. Confirm current prices before you travel',
    ],
    packing: [
      'Warm layers + down jacket (-10Â°C at Kyanjin)',
      'Sleeping bag rated to -5Â°C',
      'Waterproof shell + trekking poles',
      'Water purification tablets or filter',
      'Sunglasses + sunscreen SPF 50',
      'Headlamp for the Tserko Ri dawn climb',
      'Cash in NPR',
      'First-aid kit + personal medication',
    ],
    acclimatization: [
      'Sleep two nights at Kyanjin Gompa before going higher',
      'Do Kyanjin Ri (4,773m) as a day hike, then sleep low',
      'Drink 3 litres of water daily',
      'Headache or nausea: rest or descend. Do not push on',
    ],
    proTips: [
      'Take the early bus from Kathmandu to Syabrubesi (7â€“8 hours)',
      'Try the fresh yak cheese and apple pie at Kyanjin',
      'Respect the mani walls: pass them on the left side',
      'The offline GPX works even where phone signal fails',
    ],
  );
}


// ===========================================================================
// Trails on the home screen -> expedition pages
// ===========================================================================

/// Extra hand-written content for well-known trails. A trail is matched when
/// its name CONTAINS the key (lower-case). Anything not listed still gets a
/// full page, built from the trail's own numbers plus general trail advice.
class _Curated {
  final String about, maxAlt, stageNote;
  final List<ExpeditionWaypoint> profile;
  final List<ExpeditionHighlight> highlights;
  final List<ExpeditionStage>? stages;
  final String? advisoryTitle, advisoryText;
  final List<String>? bestSeason, permits, packing, safety, tips;
  final List<String>? stageTitles, stageNotes; // for the 3 derived stages
  final String? safetyTitle;
  const _Curated({
    required this.about,
    required this.maxAlt,
    required this.stageNote,
    required this.highlights,
    this.profile = const [],
    this.stages,
    this.advisoryTitle,
    this.advisoryText,
    this.bestSeason,
    this.permits,
    this.packing,
    this.safety,
    this.tips,
    this.stageTitles,
    this.stageNotes,
    this.safetyTitle,
  });
}

// Order matters: more specific keys first.
const Map<String, _Curated> _curated = {
  'annapurna base': _Curated(
    about:
    'The classic walk into the Annapurna Sanctuary, a natural amphitheatre of peaks ringed by Annapurna I, Machapuchare and Hiunchuli. The trail climbs through Gurung villages and terraced hills, then rhododendron and bamboo forest, before opening onto the glacial basin.',
    maxAlt: 'Max 4,130 m',
    stageNote:
    'Ascend gradually and sleep low. Teahouses are spaced every few hours all the way to base camp.',
    profile: [
      ExpeditionWaypoint('Nayapul', 1070),
      ExpeditionWaypoint('Ghandruk', 1940),
      ExpeditionWaypoint('Chhomrong', 2170),
      ExpeditionWaypoint('Himalaya', 2873),
      ExpeditionWaypoint('MBC', 3700),
      ExpeditionWaypoint('ABC', 4130),
    ],
    highlights: [
      ExpeditionHighlight(Icons.landscape, 'Sanctuary Amphitheatre'),
      ExpeditionHighlight(Icons.home_outlined, 'Gurung Villages'),
      ExpeditionHighlight(Icons.hot_tub_outlined, 'Jhinu Hot Springs'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Nayapul â†’ Ghandruk',
        detail: '1,070m â†’ 1,940m â€¢ stone steps â€¢ ~6h',
        note:
        'A steady climb past terraced fields to a large Gurung village. A jeep can shorten this day.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Ghandruk â†’ Chhomrong',
        detail: '1,940m â†’ 2,170m â€¢ ups and downs â€¢ ~6h',
        note:
        'A long day across the Kyumnu Khola valley. Chhomrong is the last big village with shops.',
      ),
      ExpeditionStage(
        number: '03',
        title: 'Chhomrong â†’ Himalaya',
        detail: '2,170m â†’ 2,873m â€¢ via Sinuwa & Bamboo â€¢ ~7h',
        note:
        'Quiet bamboo and rhododendron forest. Snow can linger on the upper sections in winter and spring.',
      ),
      ExpeditionStage(
        number: '04',
        title: 'Himalaya â†’ Machapuchare Base Camp',
        detail: '2,873m â†’ 3,700m â€¢ via Deurali â€¢ ~6h',
        note:
        'The valley opens up as you leave the trees. Sleep at MBC to be close for sunrise.',
      ),
      ExpeditionStage(
        number: '05',
        title: 'MBC â†’ Annapurna Base Camp',
        detail: '3,700m â†’ 4,130m â€¢ sunrise at base camp â€¢ ~3h',
        note:
        'Reach the basin for first light. Avoid this section after fresh snowfall because of avalanche risk.',
        crux: true,
      ),
      ExpeditionStage(
        number: '06',
        title: 'ABC â†’ Bamboo',
        detail: '4,130m â†’ 2,310m â€¢ long descent â€¢ ~8h',
        note:
        'A big drop in one day. Poles help your knees, and Bamboo has simple lodges.',
      ),
      ExpeditionStage(
        number: '07',
        title: 'Bamboo â†’ Jhinu â†’ Nayapul',
        detail: '2,310m â†’ 1,780m â†’ 1,070m â€¢ hot springs â€¢ ~7h',
        note:
        'Soak in the natural hot springs near Jhinu, then walk or drive out to Nayapul for the road to Pokhara.',
      ),
    ],
    advisoryTitle: 'Avalanche & Altitude Alert',
    advisoryText:
    'Avalanche risk exists above Deurali after heavy snow, especially in winter and early spring. Ask teahouse owners about conditions and do not go higher with altitude symptoms.',
    permits: [
      'ACAP (Annapurna Conservation Area Permit)',
      'TIMS card',
      'Fees change. Confirm current prices before you go',
    ],
    safetyTitle: 'Altitude & Safety',
    safety: [
      'Sleep no more than about 500m higher each night above 3,000m',
      'Headache, nausea or dizziness: stop and descend',
      'Check avalanche and trail conditions each morning',
      'Never trek the upper section alone',
    ],
    tips: [
      'Order dal bhat. It is refillable and gives lasting energy',
      'Carry cash. There are no ATMs on the trail',
      'Book MBC and ABC lodges early in peak season',
    ],
  ),
  'sarangkot': _Curated(
    about:
    'Pokhara best-known sunrise viewpoint, on a ridge above Phewa Lake. This route climbs the old village stairway of stone steps to the top, where Annapurna, Dhaulagiri and Machapuchare (Fishtail) glow at first light. It is also a popular paragliding launch site, so the top is lively after sunrise.',
    maxAlt: 'Max 1,592 m',
    stageNote:
    'Reach the top about 30 minutes before sunrise with a headlamp. Keep water handy and take your time on the steps.',
    profile: [
      ExpeditionWaypoint('Old Village Stairway', 1070),
      ExpeditionWaypoint('Sarangkot', 1592),
    ],
    highlights: [
      ExpeditionHighlight(Icons.wb_twilight, 'Sunrise Views'),
      ExpeditionHighlight(Icons.paragliding, 'Paragliding Launch'),
      ExpeditionHighlight(Icons.stairs_outlined, 'Old Stone Stairway'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stageTitles: [
      'Old Village Stairway â†’ Stone Steps',
      'Stone Steps â†’ Upper Ridge',
      'Upper Ridge â†’ Sarangkot Viewpoint',
    ],
    stageNotes: [
      'Start on the old stairway through the village. The start altitude is approximate and comes from this trail ascent.',
      'The steepest part. Use the shade, pace yourself and stop for water.',
      'The path levels out near the top. Find a spot on the viewpoint terrace early for the best light.',
    ],
    bestSeason: [
      'Oct â€“ Apr: clearest sunrise views',
      'Jun â€“ Sep: monsoon, cloud often hides the peaks',
      'Dec â€“ Feb: cold mornings but crisp air',
    ],
    tips: [
      'Reach the top about 30 minutes before sunrise',
      'Taxis run up the road if you want to walk down only',
      'Tea stalls near the top open early',
    ],
  ),
  'panchase': _Curated(
    about:
    'A forested ridge southwest of Phewa Lake, rising to about 2,517m inside the Panchase protected forest. A viewpoint tower looks over the Pokhara valley and a long line of peaks: Annapurna, Dhaulagiri and Machapuchare. This trail is popular for a night on the ridge, so you wake up to the sunrise from camp.',
    maxAlt: 'Max 2,517 m',
    stageNote:
    'Set up camp before dusk and keep the fire small. Walk to the viewpoint for sunrise.',
    highlights: [
      ExpeditionHighlight(Icons.cabin_outlined, 'Ridge Camping'),
      ExpeditionHighlight(Icons.visibility_outlined, 'Himalayan Panorama'),
      ExpeditionHighlight(Icons.flutter_dash, 'Birdwatching'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stageTitles: [
      'Trailhead â†’ Forest Climb',
      'Forest Climb â†’ Ridge Line',
      'Ridge Line â†’ Campsite Viewpoint',
    ],
    stageNotes: [
      'A steady start through mixed forest. Easy to moderate walking.',
      'Climb on to the ridge. Watch for slippery leaves and roots after rain.',
      'Arrive in the afternoon to pitch your tent and enjoy the sunset over the valley.',
    ],
    bestSeason: [
      'Mar â€“ Apr: rhododendron bloom and clear mornings',
      'Oct â€“ Nov: stable weather and sharp views',
      'Jun â€“ Sep: monsoon, leeches and cloud',
    ],
    permits: [
      'A local forest or community fee may apply',
      'Ask locally before camping and use only designated spots',
      'Carry ID and cash',
    ],
    packing: [
      'Tent (or confirm a homestay)',
      'Sleeping bag for cold ridge nights',
      'Warm layers + rain jacket',
      'Headlamp + spare batteries',
      'Water + water purification',
      'Food for dinner and breakfast',
      'Charged phone + power bank',
    ],
    safety: [
      'Camp only in designated spots',
      'Keep food sealed and take all rubbish with you',
      'Turn back if lightning or heavy cloud arrives',
      'Tell someone your route and return time',
    ],
  ),
  'poon hill': _Curated(
    about:
    'Nepal most popular short trek, climbing stone staircases through villages and rhododendron forest to Ghorepani, then a pre-dawn climb to Poon Hill for sunrise over Dhaulagiri and the Annapurna range.',
    maxAlt: 'Max 3,210 m',
    stageNote:
    'Start the viewpoint climb about 45 minutes before sunrise. Bring a headlamp, gloves and a warm layer.',
    profile: [
      ExpeditionWaypoint('Ulleri', 2070),
      ExpeditionWaypoint('Ghorepani', 2874),
      ExpeditionWaypoint('Poon Hill', 3210),
    ],
    highlights: [
      ExpeditionHighlight(Icons.wb_twilight, 'Famous Sunrise'),
      ExpeditionHighlight(Icons.forest_outlined, 'Rhododendron Forest'),
      ExpeditionHighlight(Icons.local_cafe_outlined, 'Teahouse Route'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Ulleri â†’ Ghorepani',
        detail: '2,070m â†’ 2,874m â€¢ stone staircases â€¢ ~4h',
        note:
        'The famous Ulleri steps are the hard part. Take it slowly and stop often.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Poon Hill Sunrise',
        detail: '2,874m â†’ 3,210m â€¢ 04:45 AM start â€¢ 45 min climb',
        note:
        'Reach the viewpoint before dawn. It is cold and busy, so find your spot early.',
        crux: true,
      ),
      ExpeditionStage(
        number: '03',
        title: 'Ghorepani â†’ Ghandruk (optional)',
        detail: 'Via Tadapani â€¢ rhododendron forest',
        note:
        'Easier walking with big views. Ghandruk is a large Gurung village with a museum.',
      ),
    ],
    advisoryTitle: 'Cold Pre-Dawn Start',
    advisoryText:
    'The summit is cold and windy at sunrise. Carry a warm layer, headlamp and gloves. Stone steps can be icy in winter.',
    permits: [
      'ACAP (Annapurna Conservation Area Permit)',
      'TIMS card',
      'Fees change. Confirm current prices before you go',
    ],
    bestSeason: [
      'Mar â€“ May: rhododendron in bloom',
      'Oct â€“ Nov: clearest mountain views',
      'Dec â€“ Feb: cold, snow near Ghorepani',
      'Jun â€“ Sep: monsoon. Not recommended',
    ],
  ),
  'australian camp': _Curated(
    about:
    'One of the easiest ways to see the Annapurna range. A gentle climb through Dhampus village and forest leads to a grassy clearing at about 2,060m, with views of Machapuchare, Annapurna South and Dhaulagiri.',
    maxAlt: 'Max 2,060 m',
    stageNote:
    'Go up for sunrise and walk down through Dhampus for a village breakfast. Paths can be slippery after rain.',
    profile: [
      ExpeditionWaypoint('Phedi', 1130),
      ExpeditionWaypoint('Dhampus', 1650),
      ExpeditionWaypoint('Australian Camp', 2060),
    ],
    highlights: [
      ExpeditionHighlight(Icons.wb_twilight, 'Sunrise Views'),
      ExpeditionHighlight(Icons.home_outlined, 'Dhampus Village'),
      ExpeditionHighlight(Icons.family_restroom, 'Family Friendly'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    permits: [
      'ACAP and TIMS are normally required in the conservation area',
      'Confirm current rules and fees locally',
    ],
  ),
  'dhampus': _Curated(
    about:
    'A Gurung and Brahmin village on a ridge north of Pokhara, with terraced fields, stone-paved lanes and views of Machapuchare and the Annapurna range. A popular first village walk for new trekkers.',
    maxAlt: 'Max 1,650 m',
    stageNote:
    'Take the jeep to Phedi and walk up the steps. Keep some energy for the village views and tea.',
    profile: [
      ExpeditionWaypoint('Phedi', 1130),
      ExpeditionWaypoint('Dhampus', 1650),
    ],
    highlights: [
      ExpeditionHighlight(Icons.home_outlined, 'Gurung Village'),
      ExpeditionHighlight(Icons.visibility_outlined, 'Mountain Views'),
      ExpeditionHighlight(Icons.local_cafe_outlined, 'Village Teahouses'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
  ),
  'peace': _Curated(
    about:
    'A white-domed Buddhist stupa on Anadu Hill above Phewa Lake, built by Japanese monks and finished in the 1990s. Most people cross the lake by boat and walk up through forest, then enjoy views over Pokhara and the Annapurna range.',
    maxAlt: 'Max 1,113 m',
    stageNote:
    'Take a boat across Phewa Lake, then follow the forest path up. Good in the early morning or late afternoon.',
    profile: [
      ExpeditionWaypoint('Phewa Lakeshore', 822),
      ExpeditionWaypoint('Peace Pagoda', 1113),
    ],
    highlights: [
      ExpeditionHighlight(Icons.temple_buddhist_outlined, 'Buddhist Stupa'),
      ExpeditionHighlight(Icons.directions_boat_outlined, 'Boat Across Phewa'),
      ExpeditionHighlight(Icons.water, 'Lake & Mountain View'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    permits: [
      'No trekking permit needed',
      'Carry cash for the boat across the lake',
    ],
  ),
  'mardi': _Curated(
    about:
    'A rising ridge walk to the foot of Mardi Himal and Machapuchare, above the forest line. Quieter than Annapurna Base Camp, with big views from the high camps and a classic sunrise from the upper viewpoint.',
    maxAlt: 'Max 4,500 m',
    stageNote:
    'Sleep low, climb high. The teahouses are basic and often cold, so bring a warm sleeping bag.',
    profile: [
      ExpeditionWaypoint('Kande', 1770),
      ExpeditionWaypoint('Forest Camp', 2520),
      ExpeditionWaypoint('Low Camp', 3050),
      ExpeditionWaypoint('High Camp', 3580),
      ExpeditionWaypoint('Mardi Base Camp', 4500),
    ],
    highlights: [
      ExpeditionHighlight(Icons.landscape, 'Ridge Walking'),
      ExpeditionHighlight(Icons.forest_outlined, 'Rhododendron Forest'),
      ExpeditionHighlight(Icons.wb_twilight, 'Sunrise at High Camp'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Kande â†’ Forest Camp',
        detail: '1,770m â†’ 2,520m â€¢ steady forest climb',
        note:
        'Easy first day through oak and rhododendron forest, with several teahouses.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Forest Camp â†’ High Camp',
        detail: '2,520m â†’ 3,580m â€¢ open ridge above the trees',
        note:
        'The forest ends and the ridge begins. Weather can change quickly here.',
      ),
      ExpeditionStage(
        number: '03',
        title: 'High Camp â†’ Mardi Base Camp',
        detail: '3,580m â†’ 4,500m â€¢ start before sunrise',
        note:
        'A long day on a narrow ridge. Start early and turn back if wind or snow rises.',
        crux: true,
      ),
    ],
    advisoryTitle: 'High Ridge Conditions',
    advisoryText:
    'The upper ridge is exposed and can be icy, with limited shelter above High Camp. Watch for altitude symptoms and start early.',
    permits: [
      'ACAP (Annapurna Conservation Area Permit)',
      'TIMS card',
      'Fees change. Confirm current prices before you go',
    ],
  ),
  'ghandruk': _Curated(
    about:
    'One of the largest Gurung villages in the Annapurna region, with stone-paved lanes, slate roofs and a small museum of Gurung life. The village sits high above the Modi Khola with a clear view of Annapurna South and Machapuchare.',
    maxAlt: 'Max 1,940 m',
    stageNote:
    'Stay for a night to see the village at dawn. Visit the Gurung museum and try local food in a family teahouse.',
    profile: [
      ExpeditionWaypoint('Nayapul', 1070),
      ExpeditionWaypoint('Ghandruk', 1940),
    ],
    highlights: [
      ExpeditionHighlight(Icons.home_outlined, 'Gurung Culture'),
      ExpeditionHighlight(Icons.museum_outlined, 'Village Museum'),
      ExpeditionHighlight(Icons.visibility_outlined, 'Annapurna South View'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    permits: [
      'ACAP and TIMS are normally required in the conservation area',
      'Confirm current rules and fees locally',
    ],
  ),
  'langtang': _Curated(
    about:
    'A glacial valley north of Kathmandu, where oak and rhododendron forest gives way to yak pastures beneath Langtang Lirung (7,227m). Stay in Tamang villages, visit the cheese factory at Kyanjin Gompa and climb Kyanjin Ri for a panorama of the Langtang range.',
    maxAlt: 'Max 4,773 m',
    stageNote:
    'Retrace the valley downhill and keep poles handy for your knees.',
    profile: [
      ExpeditionWaypoint('Syabrubesi', 1503),
      ExpeditionWaypoint('Lama Hotel', 2470),
      ExpeditionWaypoint('Langtang', 3430),
      ExpeditionWaypoint('Kyanjin Gompa', 3870),
      ExpeditionWaypoint('Kyanjin Ri', 4773),
    ],
    highlights: [
      ExpeditionHighlight(Icons.temple_buddhist_outlined, 'Tamang Culture'),
      ExpeditionHighlight(Icons.icecream_outlined, 'Kyanjin Yak Cheese'),
      ExpeditionHighlight(Icons.forest_outlined, 'Langtang National Park'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Syabrubesi â†’ Lama Hotel',
        detail: '1,503m â†’ 2,470m â€¢ forest climb â€¢ ~6h',
        note:
        'Climb through oak and rhododendron forest along the Langtang Khola. Langur monkeys and, with luck, red pandas live here.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Lama Hotel â†’ Langtang Village',
        detail: '2,470m â†’ 3,430m â€¢ ~6h',
        note:
        'The forest opens into a wide U-shaped valley with big views of Langtang Lirung.',
      ),
      ExpeditionStage(
        number: '03',
        title: 'Langtang â†’ Kyanjin Gompa',
        detail: '3,430m â†’ 3,870m â€¢ ~3h',
        note:
        'A short day. Visit the cheese factory and gompa, and sleep here two nights to acclimatize.',
      ),
      ExpeditionStage(
        number: '04',
        title: 'Kyanjin Gompa â†’ Kyanjin Ri',
        detail: '3,870m â†’ 4,773m â€¢ 04:30 AM start â€¢ ~4h round trip',
        note:
        'Steep, but not technical. Leave in the dark to catch sunrise. Tserko Ri (4,984m) is a harder option.',
        crux: true,
      ),
      ExpeditionStage(
        number: '05',
        title: 'Kyanjin Gompa â†’ Lama Hotel',
        detail: '3,870m â†’ 2,470m â€¢ long descent â€¢ ~7h',
        note: 'Retrace the valley downhill. Poles help your knees.',
      ),
      ExpeditionStage(
        number: '06',
        title: 'Lama Hotel â†’ Syabrubesi',
        detail: '2,470m â†’ 1,503m â€¢ ~5h',
        note:
        'An easy descent through forest, then a bus or jeep back toward Kathmandu.',
      ),
    ],
    advisoryTitle: 'Gradual Ascent Protocol',
    advisoryText:
    'Altitude sickness can still strike above 3,500m. Keep the daily gain in sleeping altitude small and carry cash, since there are no ATMs past Syabrubesi.',
    permits: [
      'Langtang National Park entry permit',
      'TIMS card',
      'Fees change. Confirm current prices before you go',
    ],
    safetyTitle: 'Altitude & Safety',
    safety: [
      'Sleep two nights at Kyanjin Gompa before going higher',
      'Do Kyanjin Ri as a day hike, then sleep low',
      'Drink 3 litres of water daily',
      'Headache or nausea: rest or descend',
    ],
    tips: [
      'Take the early bus from Kathmandu to Syabrubesi',
      'Try the fresh yak cheese and apple pie at Kyanjin',
      'Pass mani walls on the left side',
    ],
  ),
  'shivapuri': _Curated(
    about:
    'On the northern rim of Kathmandu Valley, Shivapuri Nagarjun National Park protects oak and rhododendron forest, langur monkeys and many birds. This hike climbs from the valley edge through the forest toward Nagi Gompa, a quiet Buddhist nunnery with valley views. Longer options continue to Shivapuri Peak (2,732m) or to the Jamacho stupa (2,096m) on the Nagarjun side.',
    maxAlt: 'Max ~2,100 m',
    stageNote:
    'Rest at the gompa and enjoy the quiet. Keep to the path and respect the religious site.',
    profile: [
      ExpeditionWaypoint('Budhanilkantha', 1350),
      ExpeditionWaypoint('Nagi Gompa', 2100),
    ],
    highlights: [
      ExpeditionHighlight(Icons.forest_outlined, 'Forest Trail'),
      ExpeditionHighlight(Icons.temple_buddhist_outlined, 'Nagi Gompa'),
      ExpeditionHighlight(Icons.flutter_dash, 'Birds & Langurs'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stageTitles: [
      'Budhanilkantha â†’ Park Gate',
      'Park Gate â†’ Forest Climb',
      'Forest Climb â†’ Nagi Gompa',
    ],
    stageNotes: [
      'Start on the valley edge and register at the park gate. Carry your ID.',
      'Steady climb through oak and rhododendron forest. Shade makes it cooler in summer.',
      'The last stretch to the gompa. Look for langurs and listen for birds.',
    ],
    permits: [
      'National park entry fee at the gate',
      'Carry ID and some cash',
    ],
    bestSeason: [
      'Oct â€“ Nov and Mar â€“ Apr: clear air and good views',
      'Dec â€“ Feb: cold, mornings can be foggy',
      'Jun â€“ Sep: monsoon, leeches and slippery paths',
    ],
  ),
  'phewa': _Curated(
    about:
    'A mountain-bike loop on the ridges above Phewa Lake on the Pokhara rim, mixing singletrack, village paths and short punchy climbs, with the lake and the Annapurna range in view for much of the ride.',
    maxAlt: 'MTB Loop',
    stageNote: 'Take the descent slowly and give way to walkers.',
    highlights: [
      ExpeditionHighlight(Icons.pedal_bike, 'Singletrack MTB'),
      ExpeditionHighlight(Icons.water, 'Phewa Lake Views'),
      ExpeditionHighlight(Icons.terrain, 'Ridge Riding'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stageTitles: [
      'Lakeside â†’ Ridge Climb',
      'Ridge Climb â†’ Singletrack Section',
      'Singletrack â†’ Descent to Lake',
    ],
    stageNotes: [
      'Warm up on the approach, then settle into a steady climbing rhythm.',
      'The best riding on the ride. Walk any wet or rocky section you are unsure about.',
      'A fun descent. Check your brakes before you start and keep your speed under control.',
    ],
    permits: [
      'No permit needed for most ridge trails',
      'Carry some cash',
    ],
    packing: [
      'Helmet + gloves',
      'Spare tube, pump and multi-tool',
      'Water (1.5â€“2 litres)',
      'Sunglasses + sunscreen',
      'Light rain jacket',
      'Charged phone + power bank',
    ],
    safetyTitle: 'Ride Safety',
    safety: [
      'Wear a helmet and gloves on all descents',
      'Walk technical or wet sections',
      'Ride with a partner and share your route',
      'Carry puncture repair and a pump',
    ],
    tips: [
      'Check brakes and tyres before you start',
      'Start early to avoid afternoon cloud',
      'Respect hikers and give way on narrow paths',
    ],
  ),
  'phulchoki': _Curated(
    about:
    'Phulchoki (about 2,782m) is the highest hill on the Kathmandu Valley rim. A long forest road climbs from Godawari through oak and rhododendron forest, past a shrine near the top, to a summit with views over the valley and, on clear days, the Himalaya. It is famous for birds and the spring rhododendron bloom.',
    maxAlt: 'Max 2,782 m',
    stageNote:
    'Wrap up at the top, because it is much cooler than the valley. Descend carefully on the loose forest road.',
    profile: [
      ExpeditionWaypoint('Godawari', 1400),
      ExpeditionWaypoint('Phulchoki', 2782),
    ],
    highlights: [
      ExpeditionHighlight(Icons.pedal_bike, 'Forest Road Climb'),
      ExpeditionHighlight(Icons.local_florist_outlined, 'Rhododendron Bloom'),
      ExpeditionHighlight(Icons.flutter_dash, 'Birdwatching'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stageTitles: [
      'Godawari â†’ Forest Road Climb',
      'Forest Road â†’ Upper Ridge',
      'Upper Ridge â†’ Phulchoki Summit',
    ],
    stageNotes: [
      'A gentle start from Godawari. The Botanical Garden nearby is worth a visit.',
      'The long grind. Settle into a low gear and keep a steady rhythm.',
      'The final push to the summit shrine. Rest, eat and enjoy the view before the descent.',
    ],
    bestSeason: [
      'Mar â€“ Apr: rhododendrons in bloom',
      'Oct â€“ Nov: clear air and long views',
      'Jun â€“ Sep: monsoon, slippery road and leeches',
    ],
    permits: [
      'No trekking permit needed',
      'Carry ID and some cash',
    ],
    packing: [
      'Helmet + gloves',
      'Spare tube, pump and multi-tool',
      'Warm layer for the summit',
      'Water (2 litres) + snacks',
      'Sunglasses + sunscreen',
      'Charged phone + power bank',
    ],
    safetyTitle: 'Ride Safety',
    safety: [
      'Wear a helmet and keep to the left on the road',
      'Take care on loose gravel on the descent',
      'Turn back if rain or cloud sets in',
      'Tell someone your route and return time',
    ],
  ),
  'muktinath': _Curated(
    about:
    'A pilgrimage route through the Kali Gandaki valley in Mustang to Muktinath, a temple sacred to both Hindus and Buddhists. The route passes Kagbeni and Jharkot, with 108 water spouts and an eternal flame at the shrine. The air is thin and the landscape is dry and windswept.',
    maxAlt: 'Max 3,800 m',
    stageNote:
    'Take time at the temple. Dress respectfully and leave shoes at the entrance where asked.',
    profile: [
      ExpeditionWaypoint('Jomsom', 2720),
      ExpeditionWaypoint('Kagbeni', 2810),
      ExpeditionWaypoint('Jharkot', 3550),
      ExpeditionWaypoint('Muktinath', 3800),
    ],
    highlights: [
      ExpeditionHighlight(Icons.temple_hindu_outlined, 'Sacred Temple'),
      ExpeditionHighlight(Icons.water_drop_outlined, '108 Water Spouts'),
      ExpeditionHighlight(Icons.terrain, 'Kali Gandaki Valley'),
      ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
    ],
    stages: [
      ExpeditionStage(
        number: '01',
        title: 'Jomsom â†’ Kagbeni',
        detail: '2,720m â†’ 2,810m â€¢ windy river valley â€¢ ~3h',
        note:
        'A flat walk along the riverbed. The wind rises through the day, so start early.',
      ),
      ExpeditionStage(
        number: '02',
        title: 'Kagbeni â†’ Jharkot',
        detail: '2,810m â†’ 3,550m â€¢ steady climb â€¢ ~4h',
        note:
        'Leave the river and climb through dry hills to Jharkot, a village with an old fortified gompa.',
      ),
      ExpeditionStage(
        number: '03',
        title: 'Jharkot â†’ Muktinath',
        detail: '3,550m â†’ 3,800m â€¢ temple visit â€¢ ~2h',
        note:
        'A short last climb to the temple complex. Take it slowly because the altitude is noticeable.',
        crux: true,
      ),
    ],
    advisoryTitle: 'High Altitude & Wind',
    advisoryText:
    'Muktinath sits at about 3,800m, and strong afternoon winds blow in the valley. Start early, drink plenty of water and do not push on with altitude symptoms.',
    permits: [
      'ACAP (Annapurna Conservation Area Permit)',
      'TIMS card',
      'Fees change. Confirm current prices before you go',
    ],
    bestSeason: [
      'Mar â€“ May and Sep â€“ Nov: best weather',
      'Mustang sits in a rain shadow, so the monsoon is milder here',
      'Dec â€“ Feb: very cold, some snow',
    ],
    safetyTitle: 'Altitude & Safety',
    safety: [
      'Spend a night at Jomsom or Kagbeni before going up',
      'Drink 3 litres of water daily',
      'Stop and rest if you get a headache or nausea',
      'Start early because the wind rises in the afternoon',
    ],
    tips: [
      'Dress modestly and respectfully at the temple',
      'Carry cash. ATMs are unreliable here',
      'Try the local apple brandy and apple pie in Jharkot',
    ],
  ),
};

/// Builds an expedition page for ANY trail card on the home screen.
/// Distance, ascent, time, rating and difficulty always come from the trail
/// itself (TrailModel), so they stay consistent with the home card.
ExpeditionModel expeditionFromTrail(TrailModel t) {
  final name = t.name;
  final lower = name.toLowerCase();
  _Curated? c;
  for (final entry in _curated.entries) {
    if (lower.contains(entry.key)) {
      c = entry.value;
      break;
    }
  }

  final hard = t.difficulty == 'Hard';
  final easy = t.difficulty == 'Easy';

  final derived = _derive(t, c);
  final stages = c?.stages ?? derived.stages;
  final useRelative = !(c != null && c.profile.length >= 2);
  final profile = useRelative ? derived.profile : c!.profile;

  return ExpeditionModel(
    id: t.id,
    image: t.imageUrl ?? '',
    title: name,
    region: t.subtitle,
    levelBadge: '${t.difficulty} â€¢ Nearby Trail',
    maxAltLabel: c?.maxAlt ?? '${t.elevationLabel} gain',
    rankLabel: 'Nearby Trail',
    rating: double.tryParse(t.ratingLabel) ?? 0,
    reviewCount: t.reviewsLabel,
    photos: 1,
    offlineMb: 0,
    lat: t.lat,
    lng: t.lng,
    distance: t.distanceLabel,
    distanceSub: 'Trail length',
    gain: t.elevationLabel,
    gainSub: 'Total ascent',
    pace: t.durationLabel,
    paceSub: 'Estimated time',
    grade: t.difficulty,
    gradeSub: easy
        ? 'Beginner friendly'
        : hard
        ? 'Strong fitness needed'
        : 'Some experience helps',
    advisoryTitle: c?.advisoryTitle ?? 'Trail Safety Check',
    advisoryText: c?.advisoryText ??
        'Check the weather and start early. Carry water, a charged phone and the offline GPX, and tell someone your route before you go.${hard ? ' This is a demanding route: go with a partner or a guide.' : ''}',
    profile: profile,
    relativeProfile: useRelative && profile.isNotEmpty,
    totalLabel: '${t.distanceLabel} Total',
    avgClimb: 'Total ascent: ${t.elevationLabel}',
    descent: 'Est. time: ${t.durationLabel}',
    about: c?.about ??
        '$name is a ${t.difficulty.toLowerCase()} trail (${t.subtitle}). Distance ${t.distanceLabel}, ascent ${t.elevationLabel}, around ${t.durationLabel}. Download the GPX before you go and start early.',
    highlights: c?.highlights ??
        const [
          ExpeditionHighlight(Icons.cloud_done_outlined, 'Offline GPX'),
          ExpeditionHighlight(Icons.wb_twilight, 'Start Early'),
          ExpeditionHighlight(Icons.water_drop_outlined, 'Carry Water'),
        ],
    stagesTotal: stages.length == 1 ? '1 Stage' : '${stages.length} Stages',
    stages: stages,
    reviews: const [], // no invented reviews for real trails
    bestSeason: c?.bestSeason ??
        const [
          'Oct â€“ Nov and Mar â€“ Apr: clearest views, best conditions',
          'Dec â€“ Feb: cold mornings but crisp, clear skies',
          'Jun â€“ Sep: monsoon, slippery trail, leeches and cloud',
        ],
    permits: c?.permits ??
        const [
          'Most nearby day trails need no trekking permit',
          'Protected areas can have entry fees. Check locally',
          'Carry ID and some cash in NPR',
        ],
    packing: c?.packing ??
        const [
          'Water (1â€“2 litres)',
          'Sturdy shoes with good grip',
          'Rain jacket',
          'Sun hat + sunscreen',
          'Snacks',
          'Charged phone + power bank',
          'Headlamp if starting before sunrise',
        ],
    safetyTitle: c?.safetyTitle ?? 'Safety & Pacing',
    acclimatization: c?.safety ??
        const [
          'Start slowly and take breaks on the climbs',
          'Drink water regularly, even on cool mornings',
          'Turn back if rain, lightning or heavy cloud arrives',
          'Tell someone your route and expected return time',
        ],
    proTips: c?.tips ??
        const [
          'Download the offline GPX before you lose signal',
          'Start at first light to beat heat and crowds',
          'Take your rubbish back with you',
        ],
  );
}

// ---------------------------------------------------------------------------
// Helpers: turn a trail's own distance / ascent / time into key stages
// ---------------------------------------------------------------------------

class _Derived {
  final List<ExpeditionStage> stages;
  final List<ExpeditionWaypoint> profile;
  const _Derived(this.stages, this.profile);
}

double? _firstNum(String s) {
  final m = RegExp(r'\d+(?:\.\d+)?').firstMatch(s.replaceAll(',', ''));
  return m == null ? null : double.tryParse(m.group(0)!);
}

double? _hours(String s) {
  final low = s.toLowerCase().replaceAll(',', '');
  final h = RegExp(r'(\d+(?:\.\d+)?)\s*h').firstMatch(low);
  final m = RegExp(r'(\d+)\s*m(?:in)?\b').firstMatch(low);
  if (h != null || m != null) {
    return (double.tryParse(h?.group(1) ?? '0') ?? 0) +
        (double.tryParse(m?.group(1) ?? '0') ?? 0) / 60;
  }
  return _firstNum(low);
}

String _num(double v) =>
    v >= 10 ? v.round().toString() : v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');

String _time(double h) => h < 1 ? '${(h * 60).round()} min' : '${_num(h)} h';

/// Splits a trail into 3 sections (easy start, main climb, final push) using
/// the trail's own totals. Values are approximate and labelled with "â‰ˆ".
_Derived _derive(TrailModel t, _Curated? c) {
  final dist = _firstNum(t.distanceLabel);
  final gain = _firstNum(t.elevationLabel);
  final hrs = _hours(t.durationLabel);
  final hasProfile = c != null && c.profile.length >= 2;
  final start = hasProfile ? c!.profile.first.name : 'Trailhead';
  final end = hasProfile ? c!.profile.last.name : 'End of Trail';
  const df = [0.35, 0.40, 0.25];
  const gf = [0.30, 0.50, 0.20];

  String detail(int i) {
    final parts = <String>[];
    if (dist != null) parts.add('â‰ˆ ${_num(dist * df[i])} km');
    if (gain != null) parts.add('â‰ˆ +${(gain * gf[i]).round()} m');
    if (hrs != null) parts.add('â‰ˆ ${_time(hrs * df[i])}');
    return parts.isEmpty ? 'Section ${i + 1} of 3' : parts.join(' â€¢ ');
  }

  final titles = c?.stageTitles ??
      ['$start â†’ Midway Rest', 'Midway Rest â†’ Upper Section', 'Upper Section â†’ $end'];
  final notes = c?.stageNotes ??
      [
        'Warm up gently on the easier first section. Approximate split of this trail\'s distance, ascent and time.',
        'The main climb. Keep a steady pace, drink water and take short breaks rather than long ones.',
        c?.stageNote ??
            'Final push to the end of the trail. Turn back if the weather changes or the light fades.',
      ];

  final stages = [
    for (var k = 0; k < 3; k++)
      ExpeditionStage(
        number: '0${k + 1}',
        title: titles[k],
        detail: detail(k),
        note: notes[k],
        crux: k == 1,
      ),
  ];

  final profile = (gain != null && gain > 0)
      ? [
    const ExpeditionWaypoint('Trailhead', 0),
    ExpeditionWaypoint('Midway Rest', (gain * 0.3).round()),
    ExpeditionWaypoint('Upper Section', (gain * 0.8).round()),
    ExpeditionWaypoint(end, gain.round()),
  ]
      : <ExpeditionWaypoint>[];

  return _Derived(stages, profile);
}
