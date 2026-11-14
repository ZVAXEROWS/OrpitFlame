import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/research_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/viewmodels.dart';

/// A real horizontal track: mouse drag, wheel, touch, trackpad and scrollbar.
class ResearchTopicTabs extends StatefulWidget {
  final String currentTopic;
  const ResearchTopicTabs({super.key, required this.currentTopic});

  @override
  State<ResearchTopicTabs> createState() => _ResearchTopicTabsState();
}

class _ResearchTopicTabsState extends State<ResearchTopicTabs> {
  final _controller = ScrollController();
  final Map<String, GlobalKey> _keys = {
    for (final topic in researchTopics.keys) topic: GlobalKey(),
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        !_controller.hasClients ||
        _controller.position.maxScrollExtent <= 0 ||
        event.scrollDelta.dx != 0) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (signal) {
      final delta = (signal as PointerScrollEvent).scrollDelta.dy;
      _controller.jumpTo(
        (_controller.offset + delta).clamp(
          0.0,
          _controller.position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _onWheel,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      ),
      child: RawScrollbar(
        controller: _controller,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        thickness: 3,
        radius: const Radius.circular(2),
        thumbColor: AppColors.terracotta,
        trackColor: const Color(0xFFE5E7EB),
        trackBorderColor: Colors.transparent,
        scrollbarOrientation: ScrollbarOrientation.bottom,
        child: SingleChildScrollView(
          key: const Key('research-topic-scroll'),
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: researchTopics.entries.map((topic) {
              final selected = widget.currentTopic == topic.key;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  key: _keys[topic.key],
                  onTap: () {
                    context.read<ExplorerBloc>().add(ChangeTopic(topic.key));
                    context.read<ComparisonBloc>().add(const ResetComparison());
                    Scrollable.ensureVisible(
                      _keys[topic.key]!.currentContext!,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      alignmentPolicy:
                          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.terracotta : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? AppColors.terracotta : AppColors.line,
                      ),
                    ),
                    child: Text(
                      topic.key == 'all' ? 'All researches' : topic.value,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? Colors.white : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    ),
  );
}
