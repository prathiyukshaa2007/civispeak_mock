import '../models/civic_issue.dart';

List<CivicIssue> buildSampleIssues() {
  final now = DateTime.now();

  return [
    CivicIssue(
      id: 'cs-101',
      title: 'Streetlight outage near Central Park',
      description:
          'Three consecutive streetlights along the east walkway have been '
          'out for two nights, reducing visibility for pedestrians.',
      category: 'Lighting',
      location: 'Central Park East Gate',
      status: IssueStatus.inProgress,
      createdAt: now.subtract(const Duration(hours: 5)),
      upvotes: 24,
    ),
    CivicIssue(
      id: 'cs-102',
      title: 'Pothole forming on Main Avenue',
      description:
          'A deep pothole near the intersection with 4th Street is causing '
          'traffic slowdowns and posing a hazard for cyclists.',
      category: 'Roads',
      location: 'Main Ave & 4th St',
      status: IssueStatus.open,
      createdAt: now.subtract(const Duration(days: 1)),
      upvotes: 41,
    ),
    CivicIssue(
      id: 'cs-103',
      title: 'Overflowing recycling bins at community center',
      description:
          'Public recycling containers behind the community center need '
          'an unscheduled pickup following the weekend event.',
      category: 'Sanitation',
      location: 'Civic Community Center',
      status: IssueStatus.open,
      createdAt: now.subtract(const Duration(days: 2)),
      upvotes: 13,
    ),
    CivicIssue(
      id: 'cs-104',
      title: 'Water leak repaired near Riverside Trail',
      description:
          'The municipal water team replaced the cracked valve feeding the '
          'drinking fountain along the trail.',
      category: 'Water',
      location: 'Riverside Trail Marker 3',
      status: IssueStatus.resolved,
      createdAt: now.subtract(const Duration(days: 4)),
      upvotes: 32,
    ),
  ];
}
