import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TopHeroSection extends StatelessWidget {
  const TopHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSavedPapersCard(),
                Expanded(
                  flex: 3,
                  child: _buildDocumentReorderingCard(
                    num: "1",
                    content:
                        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Ut et massa mi. Aliquam in hendrerit urna. Pellentesque sit amet sapien fringilla, mattis ligula consectetur, ultrices mauris.',
                    from: "12",
                    to: "97",
                    description: 'Document\nReordering for E...',
                  ),
                ),
                Expanded(
                  child: _buildDocumentReorderingCard(
                    cardColor: AppColors.darkTerracotta,
                    num: '2',
                    content:
                        'Lorem ipsum dolor sit amet consectetur adipiscing elit Ut et massa mi. Aliquam in hendr...',
                    from: '12',
                    to: '97',
                  ),
                ),
                Expanded(
                  child: _buildDocumentReorderingCard(
                    cardColor: AppColors.droplet,
                    num: '3',
                    content:
                        'Lorem ipsum dolor sit amet consectetur adipiscing elit Ut et massa mi. Aliquam in hendr...',
                    from: '12',
                    to: '97',
                  ),
                ),
                _buildHighlightsCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildArrowButton({bool isLight = false}) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: isLight ? AppColors.line : Colors.white.withValues(alpha: 0.35),
        width: 1.2,
      ),
    ),
    child: Icon(
      Icons.arrow_outward,
      size: 14,
      color: isLight ? AppColors.ink : Colors.white,
    ),
  );

  Widget _buildSavedPapersCard() => Container(
    width: 220,
    padding: const EdgeInsets.all(20),
    decoration: const BoxDecoration(
      color: AppColors.darkTerracotta,
      borderRadius: BorderRadius.horizontal(left: Radius.circular(18)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Saved Papers',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _buildArrowButton(),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          '8',
          style: TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Text(
              '• Lorem ipsum dolor sit amet conse...',
              style: TextStyle(
                color: Color(0xFFF0A78F),
                fontStyle: FontStyle.italic,
                fontSize: 10,
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFFF0A78F),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildDocumentReorderingCard({
    required String num,
    String? description,
    required String content,
    required String from,
    required String to,
    Color cardColor = AppColors.espresso,
  }) => SizedBox(
    width: 235,
    child: ColoredBox(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  num,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
                if (description != null)
                  Expanded(
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              content,
              style: const TextStyle(
                color: Color(0xFFD6C2B8),
                fontSize: 10.5,
                height: 1.5,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            const SizedBox(height: 10),
            Text(
              'Page $from of $to',
              style: TextStyle(color: Color(0xFFA58D82), fontSize: 10),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildHighlightsCard() => Container(
    width: 220,
    padding: const EdgeInsets.all(20),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.horizontal(right: Radius.circular(18)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Highlights',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _buildArrowButton(isLight: true),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          '10',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        _buildHighlightItem(
          '4',
          'Lorem ipsum dolor sit amet consectetur adipiscing elit Ut et....',
          'lorem ipsum 2014.pdf',
          'Page 12 of 97',
        ),
        const SizedBox(height: 8),
        _buildHighlightItem(
          '5',
          'Lorem ipsum dolor sit amet consectetur adipiscing elit Ut et....',
          'lorem ipsum 2022.pdf',
          'Page 45 of 146',
        ),
      ],
    ),
  );

  Widget _buildHighlightItem(
    String num,
    String text,
    String file,
    String page,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          num,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: AppColors.muted,
          ),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 9.5,
                color: AppColors.ink,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    file,
                    style: const TextStyle(fontSize: 8, color: AppColors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  page,
                  style: const TextStyle(fontSize: 8, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
