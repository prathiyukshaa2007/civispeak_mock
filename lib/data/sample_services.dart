import 'package:material_ui/material_ui.dart';

import '../models/government_service.dart';

const List<GovernmentServiceOpportunity> governmentServiceOpportunities = [
  GovernmentServiceOpportunity(
    id: 'gov-1',
    domain: 'Urban Infrastructure',
    title: 'Smart Road & Pothole Repair Program',
    description:
        'Rapid citizen-reported road surface patching and resurfacing across '
        'high-traffic commuter corridors and school zones.',
    outcome: 'Safer daily commutes and 40% faster pothole turnaround.',
    icon: Icons.add_road_rounded,
    department: 'Public Works Dept',
  ),
  GovernmentServiceOpportunity(
    id: 'gov-2',
    domain: 'Public Energy & Lighting',
    title: 'LED Streetlight Modernization',
    description:
        'Upgrading aging streetlamps to energy-efficient smart LED fixtures '
        'with automated outage detection in residential neighborhoods.',
    outcome: 'Brighter walkways at night and 35% lower civic power costs.',
    icon: Icons.lightbulb_outline_rounded,
    department: 'Municipal Utilities',
  ),
  GovernmentServiceOpportunity(
    id: 'gov-3',
    domain: 'Water & Sanitation',
    title: 'Clean Water & Waste Pickup Initiative',
    description:
        'Scheduled leak inspections, public drinking fountain repairs, and '
        'expanded neighborhood recycling collection routes.',
    outcome: 'Reduced water waste and cleaner, healthier community blocks.',
    icon: Icons.water_drop_outlined,
    department: 'Sanitation Board',
  ),
  GovernmentServiceOpportunity(
    id: 'gov-4',
    domain: 'Parks & Recreation',
    title: 'Community Green Space Renewal',
    description:
        'Revitalizing local parks with accessible walking paths, shaded '
        'seating, safe playground gear, and native tree planting.',
    outcome: 'More welcoming, accessible outdoor spaces for all families.',
    icon: Icons.park_outlined,
    department: 'Parks Authority',
  ),
  GovernmentServiceOpportunity(
    id: 'gov-5',
    domain: 'Digital Governance',
    title: 'Unified Civic Permit & Feedback Portal',
    description:
        'One-stop online tracking for citizen service requests, local permits, '
        'and transparent department response timelines.',
    outcome: 'Clear status visibility and less paperwork for residents.',
    icon: Icons.hub_outlined,
    department: 'Civic IT Office',
  ),
];
