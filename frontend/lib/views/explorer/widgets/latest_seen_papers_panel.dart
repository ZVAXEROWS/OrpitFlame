import 'package:flutter/material.dart';

class LatestSeenPapersPanel extends StatelessWidget {
  const LatestSeenPapersPanel({super.key});

  static const List<Map<String, String>> papers = [
    {'title': 'Develop API Endpoints', 'due': 'Due date: Nov 26, 2024'},
    {'title': 'Onboarding Flow', 'due': 'Due date: Nov 28, 2024'},
    {'title': 'Build Dashboard', 'due': 'Due date: Nov 30, 2024'},
    {'title': 'Optimize Page Load', 'due': 'Due date: Dec 5, 2024'},
    {'title': 'Cross-Browser Testing', 'due': 'Due date: Dec 6, 2024'},
    {'title': 'Develop API Endpoints', 'due': 'Due date: Nov 26, 2024'},
    {'title': 'Onboarding Flow', 'due': 'Due date: Nov 28, 2024'},
    {'title': 'Onboarding Flow', 'due': 'Due date: Nov 28, 2024'},
    {'title': 'Build Dashboard', 'due': 'Due date: Nov 30, 2024'},
    {'title': 'Build Dashboard', 'due': 'Due date: Nov 30, 2024'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF862705),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Latest Seen Papers',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: papers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = papers[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item['due']!,
                      style: const TextStyle(
                        color: Color(0xFFE8B6A5),
                        fontSize: 10,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
