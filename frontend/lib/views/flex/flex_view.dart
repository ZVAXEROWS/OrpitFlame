import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_launcher_utils.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../core/widgets/tag.dart';
import '../../data/models/models.dart';
import '../../data/repositories/research_repository.dart';
import '../../viewmodels/viewmodels.dart';
import 'widgets/sample_painter.dart';

class FlexView extends StatelessWidget {
  const FlexView({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ResearchRepository>().apiClient;

    return BlocBuilder<FlexBloc, FlexState>(
      builder: (context, flexState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => context.read<NavigationCubit>().setPage(5),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Back to Safety Insights'),
            ),
            const SizedBox(height: 12),
            _buildPageTitle(
              'FLEX measurement explorer',
              'A small, source-checked view of reported droplet burning data.',
            ),
            const Panel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: AppColors.orange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '12 transcribed records from Table IX. Descriptive only: missing controls, early imaging issues, and campaign contamination limit interpretation. Burning-rate constant K is in mm²/s.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (flexState.error != null)
              ErrorBox(
                message: flexState.error!,
                onRetry: () =>
                    context.read<FlexBloc>().add(const LoadFlexExperiments()),
              ),
            if (flexState.records == null && flexState.error == null)
              const LinearProgressIndicator(),
            if (flexState.records != null) ...[
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reported K versus initial droplet diameter',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Points are reported values; no trend or uncertainty is inferred.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 260,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: SamplePainter(flexState.records!),
                      ),
                    ),
                    const Wrap(
                      spacing: 12,
                      children: [
                        Tag('Methanol', color: AppColors.orange),
                        Tag('Heptane', color: AppColors.solidFuel),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Panel(
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Record')),
                      DataColumn(label: Text('Fuel')),
                      DataColumn(label: Text('p [mmHg]')),
                      DataColumn(label: Text('D₀ [mm]')),
                      DataColumn(label: Text('K [mm²/s]')),
                      DataColumn(label: Text('Test end')),
                    ],
                    rows: flexState.records!
                        .map(
                          (r) => DataRow(
                            cells: [
                              DataCell(
                                TextButton(
                                  onPressed: () => UrlLauncherUtils.openSource(
                                    context,
                                    Evidence(
                                      id: r.recordId,
                                      title: 'FLEX Table IX',
                                      url: r.sourceReportUrl,
                                      text: '',
                                      location: 'Table IX',
                                      documentId: 'flex',
                                      pdfPage: r.pdfPage,
                                    ),
                                    api,
                                  ),
                                  child: Text(r.reportTestId),
                                ),
                              ),
                              DataCell(Text(r.fuel)),
                              DataCell(Text('${r.pressureMmhg ?? ''}')),
                              DataCell(
                                Text(
                                  r.initialDiameterMm?.toString() ??
                                      'Not listed',
                                ),
                              ),
                              DataCell(
                                Text(
                                  r.burningRateConstantMm2s?.toString() ??
                                      'Not listed',
                                ),
                              ),
                              DataCell(Text(r.testEndRaw)),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPageTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, height: 1.7),
        ),
      ],
    ),
  );
}
