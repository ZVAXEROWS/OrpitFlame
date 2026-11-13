import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models/research.dart';
import 'services/api_client.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep Flutter Web controls available to screen readers and browser automation.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const OrbitFlameApp());
}

class OrbitFlameApp extends StatelessWidget {
  final ApiClient? api;
  const OrbitFlameApp({super.key, this.api});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'OrbitFlame',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: Workspace(api: api),
  );
}

class Workspace extends StatefulWidget {
  final ApiClient? api;
  const Workspace({super.key, this.api});
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  late final ApiClient api = widget.api ?? ApiClient();
  final search = TextEditingController();
  final question = TextEditingController();
  final selected = <String, Study>{};
  List<RankedStudy> studies = [];
  List<Study> catalog = [];
  List<Json> documents = [];
  List<Json>? sample;
  int passages = 0;
  int page = 0;
  String topic = 'all', family = '', material = '';
  bool loading = true, comparing = false, answering = false;
  String? error, comparisonError, answerError, sampleError;
  Json? comparison;
  Explanation? explanation, answer;
  Timer? debounce;
  int requestVersion = 0;
  int comparisonVersion = 0;
  int explanationVersion = 0;

  @override
  void initState() {
    super.initState();
    load();
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    try {
      final data = await api.get('/api/documents');
      if (mounted) {
        setState(() {
          documents = (data['documents'] as List).cast<Json>();
          passages = data['passages'] as int;
        });
      }
    } catch (_) {
      /* The explorer still exposes its own evidence if this request fails. */
    }
  }

  Future<void> load() async {
    final version = ++requestVersion;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await api.get('/api/investigations', {
        'topic': topic,
        'fuelFamily': family,
        'q': search.text.trim(),
        'material': material,
      });
      if (!mounted || version != requestVersion) return;
      final rows = (result['investigations'] as List)
          .map((s) => RankedStudy.fromJson(s as Json))
          .toList();
      setState(() {
        studies = rows;
        if (topic == 'all' &&
            family.isEmpty &&
            material.isEmpty &&
            search.text.isEmpty) {
          catalog = rows.map((s) => s.study).toList();
        }
        loading = false;
      });
    } catch (failure) {
      if (mounted && version == requestVersion) {
        setState(() {
          error = '$failure';
          loading = false;
        });
      }
    }
  }

  void toggle(Study study) {
    setState(() {
      if (selected.containsKey(study.id)) {
        selected.remove(study.id);
      } else if (selected.length < 3) {
        selected[study.id] = study;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select up to three investigations.')),
        );
      }
      comparison = null;
      explanation = null;
      comparisonError = null;
      comparisonVersion++;
      explanationVersion++;
      answer = null;
      answerError = null;
      comparing = false;
      answering = false;
    });
  }

  Future<void> openComparison() async {
    setState(() {
      page = 1;
    });
    if (selected.length < 2) return;
    final ids = selected.keys.toList();
    final version = ++comparisonVersion;
    setState(() {
      comparing = true;
      comparisonError = null;
      explanation = null;
    });
    try {
      final result = await api.post('/api/compare', {
        'investigationIds': ids,
        'researchTopic': topic,
      });
      if (mounted && version == comparisonVersion) {
        setState(() {
          comparison = result;
          comparing = false;
        });
      }
    } catch (failure) {
      if (mounted && version == comparisonVersion) {
        setState(() {
          comparisonError = '$failure';
          comparing = false;
        });
      }
    }
  }

  Future<void> explain() async {
    final version = ++explanationVersion;
    final ids = selected.keys.toList();
    setState(() {
      answering = true;
      comparisonError = null;
    });
    try {
      final result = Explanation.fromJson(
        await api.post('/api/explain', {
          'investigationIds': ids,
          'researchTopic': topic,
        }),
      );
      if (mounted && version == explanationVersion) {
        setState(() {
          explanation = result;
          answering = false;
        });
      }
    } catch (failure) {
      if (mounted && version == explanationVersion) {
        setState(() {
          comparisonError = '$failure';
          answering = false;
        });
      }
    }
  }

  Future<void> ask() async {
    if (question.text.trim().length < 8) {
      setState(() {
        answerError = 'Please enter a question of at least eight characters.';
      });
      return;
    }
    final version = ++explanationVersion;
    setState(() {
      answering = true;
      answer = null;
      answerError = null;
    });
    try {
      final result = await api.post('/api/ask', {
        'question': question.text.trim(),
        'investigationIds': selected.keys.toList(),
      });
      if (mounted && version == explanationVersion) {
        setState(() {
          answer = Explanation.fromJson(result);
          answering = false;
        });
      }
    } catch (failure) {
      if (mounted && version == explanationVersion) {
        setState(() {
          answerError = '$failure';
          answering = false;
        });
      }
    }
  }

  Future<void> loadSample() async {
    setState(() {
      page = 4;
      sampleError = null;
    });
    if (sample != null) return;
    try {
      final result = await api.get('/api/experiments/flex');
      if (mounted) {
        setState(() {
          sample = (result['records'] as List).cast<Json>();
        });
      }
    } catch (failure) {
      if (mounted) {
        setState(() {
          sampleError = '$failure';
        });
      }
    }
  }

  void navigate(int index) {
    if (index == 1) {
      openComparison();
      return;
    }
    if (index == 4) {
      loadSample();
      return;
    }
    setState(() {
      page = index;
    });
  }

  Future<void> openSource(Evidence source) async {
    final uri = api.evidenceUri(source);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open ${source.url}')));
    }
  }

  void showEvidence(Study study) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 740),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Tag(study.id, color: orange),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Close evidence',
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  study.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Source evidence · DOI ${study.doi}',
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      Text(study.summary),
                      const SizedBox(height: 20),
                      ...study.evidence.map(sourceCard),
                      const SizedBox(height: 12),
                      const Text(
                        'INTERPRETATION LIMITS',
                        style: TextStyle(
                          fontSize: 11,
                          color: muted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ...study.limitations.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('• $s'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    question.dispose();
    if (widget.api == null) api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1000;
      return Scaffold(
        drawer: wide ? null : Drawer(backgroundColor: navy, child: sidebar()),
        body: Row(
          children: [
            if (wide) Container(width: 228, color: navy, child: sidebar()),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 72,
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 16),
                    child: Row(
                      children: [
                        if (!wide)
                          Builder(
                            builder: (context) => IconButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                              tooltip: 'Open navigation',
                              icon: const Icon(Icons.menu),
                            ),
                          ),
                        const Text(
                          'Workspace',
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: muted,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            [
                              'Explore research',
                              'Compare investigations',
                              'Research assistant',
                              'Source library',
                              'FLEX measurements',
                            ][page],
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (constraints.maxWidth > 700)
                          const Tag('NASA OPEN DATA', color: Color(0xFF377D80)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SelectionArea(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(wide ? 36 : 18),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: switch (page) {
                              0 => explorer(),
                              1 => comparisonView(),
                              2 => assistant(),
                              3 => sourceLibrary(),
                              _ => sampleView(),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (selected.isNotEmpty && page == 0) selectionBar(),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget sidebar() => SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 18, 42),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: orange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_fire_department_outlined,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OrbitFlame',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'RESEARCH INTELLIGENCE',
                        style: TextStyle(
                          color: Color(0xFF9AAABB),
                          fontSize: 8,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 24, bottom: 16),
          child: Text(
            'RESEARCH WORKSPACE',
            style: TextStyle(
              color: Color(0xFF8090A4),
              fontSize: 10,
              letterSpacing: 1.4,
            ),
          ),
        ),
        navItem(0, Icons.grid_view_outlined, 'Explore research'),
        navItem(1, Icons.compare_arrows, 'Compare studies'),
        navItem(2, Icons.auto_awesome_outlined, 'Research assistant'),
        navItem(3, Icons.menu_book_outlined, 'Source library'),
        navItem(4, Icons.scatter_plot_outlined, 'FLEX measurements'),
        const Spacer(),
        Container(
          margin: const EdgeInsets.all(18),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1B2A3D),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.public, color: Color(0xFFA7CFD1), size: 21),
              SizedBox(height: 10),
              Text(
                'From evidence to understanding.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Built with public NASA research. Independent hackathon project.',
                style: TextStyle(
                  color: Color(0xFF9AABBF),
                  fontSize: 11,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 12, 20),
          child: Text(
            'ORBITFLAME  /  2026',
            style: TextStyle(
              color: Color(0xFF8192A7),
              fontSize: 9,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  Widget navItem(int index, IconData icon, String title) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    child: Material(
      color: page == index ? const Color(0xFF2B2D32) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: Icon(
          icon,
          size: 20,
          color: page == index
              ? const Color(0xFFFFA581)
              : const Color(0xFF9AABBF),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: page == index ? Colors.white : const Color(0xFFB3BFD0),
            fontSize: 12,
          ),
        ),
        onTap: () {
          if (MediaQuery.sizeOf(context).width < 1000) Navigator.pop(context);
          navigate(index);
        },
      ),
    ),
  );

  Widget explorer() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 26),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF172D42), Color(0xFF254654)],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: LayoutBuilder(
          builder: (context, c) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MICROGRAVITY COMBUSTION RESEARCH',
                      style: TextStyle(
                        color: Color(0xFF9BC9CB),
                        fontSize: 10,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Clarity from combustion.\nEvidence for exploration.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: c.maxWidth > 650 ? 32 : 25,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Find the right investigation. Compare the evidence.\nUnderstand what the research can tell you.',
                      style: TextStyle(
                        color: Color(0xFFBFCFDA),
                        height: 1.7,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton.icon(
                      onPressed: () => navigate(2),
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Ask the research assistant'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFFB18C),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              if (c.maxWidth > 700) const FlameArtwork(),
            ],
          ),
        ),
      ),
      const SizedBox(height: 22),
      Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          stat('04', 'Curated investigations', Icons.science_outlined),
          stat(
            '${documents.length}',
            'Original NASA reports',
            Icons.description_outlined,
          ),
          stat('$passages', 'Searchable report passages', Icons.manage_search),
        ],
      ),
      const SizedBox(height: 30),
      Row(
        children: [
          Expanded(
            child: Text(
              'Explore investigations',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Tag('SOURCE-LINKED', color: Color(0xFF377D80)),
        ],
      ),
      const SizedBox(height: 7),
      const Text(
        'Choose a research need to see relevant studies and why they matter.',
        style: TextStyle(color: muted, fontSize: 13),
      ),
      const SizedBox(height: 20),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: topics.entries
            .map(
              (t) => ChoiceChip(
                label: Text(
                  t.value,
                  style: TextStyle(
                    fontSize: 12,
                    color: topic == t.key ? orange : ink,
                  ),
                ),
                selected: topic == t.key,
                selectedColor: const Color(0xFFFFEEE6),
                backgroundColor: Colors.white,
                showCheckmark: false,
                side: BorderSide(
                  color: topic == t.key ? orange.withValues(alpha: .5) : line,
                ),
                onSelected: (_) {
                  setState(() {
                    topic = t.key;
                    comparison = null;
                    explanation = null;
                  });
                  load();
                },
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 18),
      LayoutBuilder(
        builder: (context, c) => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: c.maxWidth > 680 ? c.maxWidth - 400 : c.maxWidth,
              child: TextField(
                controller: search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, size: 20),
                  hintText: 'Search fuel, material, or investigation…',
                ),
                onChanged: (_) {
                  debounce?.cancel();
                  debounce = Timer(const Duration(milliseconds: 300), load);
                },
                onSubmitted: (_) => load(),
              ),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<String>(
                key: ValueKey('family-$family'),
                isExpanded: true,
                initialValue: family,
                decoration: const InputDecoration(labelText: 'Fuel family'),
                items: const [
                  DropdownMenuItem(value: '', child: Text('All fuels')),
                  DropdownMenuItem(value: 'solid', child: Text('Solid fuel')),
                  DropdownMenuItem(
                    value: 'droplet',
                    child: Text('Liquid droplets'),
                  ),
                  DropdownMenuItem(value: 'gas_jet', child: Text('Gas flames')),
                ],
                onChanged: (s) {
                  setState(() {
                    family = s ?? '';
                  });
                  load();
                },
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  topic = 'all';
                  family = '';
                  material = '';
                  search.clear();
                });
                load();
              },
              icon: const Icon(Icons.restart_alt, size: 16),
              label: const Text('Reset'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      if (loading) const LinearProgressIndicator(minHeight: 2),
      if (error != null) errorBox(error!, load),
      if (!loading && error == null && studies.isEmpty)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.travel_explore, color: muted, size: 32),
              const SizedBox(height: 12),
              Text(
                topic == 'detection'
                    ? 'A research gap, not a guessed answer.'
                    : 'No studies match these filters.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                topic == 'detection'
                    ? 'This catalog does not yet include a detector-performance study. SPICE studies smoke formation, which is a different question.'
                    : 'Try a broader term or clear a fuel-family filter. Unknown coverage is shown explicitly.',
              ),
            ],
          ),
        ),
      if (!loading && error == null && studies.isNotEmpty) ...[
        Text(
          '${studies.length} investigations · Ordered by relevance, not fire danger',
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth > 760 ? (c.maxWidth - 18) / 2 : c.maxWidth;
            return Wrap(
              spacing: 18,
              runSpacing: 18,
              children: studies
                  .map((r) => SizedBox(width: width, child: studyCard(r)))
                  .toList(),
            );
          },
        ),
      ],
      const SizedBox(height: 24),
      footer(),
    ],
  );

  Widget stat(String number, String label, IconData icon) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: SizedBox(
      width: 200,
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF57848B), size: 25),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(label, style: const TextStyle(color: muted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget studyCard(RankedStudy ranked) {
    final s = ranked.study;
    final active = selected.containsKey(s.id);
    final color = s.fuelFamily == 'solid'
        ? const Color(0xFF487F88)
        : s.fuelFamily == 'droplet'
        ? orange
        : const Color(0xFF77619B);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  s.fuelFamily == 'solid'
                      ? Icons.layers_outlined
                      : s.fuelFamily == 'droplet'
                      ? Icons.water_drop_outlined
                      : Icons.air,
                  color: color,
                  size: 23,
                ),
              ),
              const Spacer(),
              Tag(familyLabel(s.fuelFamily), color: color),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                s.shortName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              Text(s.id, style: const TextStyle(color: muted, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 5),
          Text(s.title, style: const TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 14),
          Text(s.summary, style: const TextStyle(fontSize: 13, height: 1.65)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: s.researchTopics
                .map((t) => Tag(topics[t] ?? t, color: color))
                .toList(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(height: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ranked.topicMatch
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                size: 16,
                color: ranked.topicMatch ? color : muted,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  ranked.reasons.join(' '),
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showEvidence(s),
                  icon: const Icon(Icons.article_outlined, size: 16),
                  label: const Text(
                    'View evidence',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: active
                    ? 'Remove ${s.shortName} from comparison'
                    : 'Add ${s.shortName} to comparison',
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: active ? orange : ink,
                    side: BorderSide(color: active ? orange : line),
                  ),
                  onPressed: () => toggle(s),
                  icon: Icon(active ? Icons.check : Icons.add, size: 16),
                  label: Text(
                    active ? 'Selected' : 'Compare',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget selectionBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: line)),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${selected.length}/3 selected',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            ...selected.values.map(
              (s) => InputChip(
                label: Text(s.shortName, style: const TextStyle(fontSize: 11)),
                onDeleted: () => toggle(s),
              ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: selected.length < 2 ? null : openComparison,
          icon: const Icon(Icons.compare_arrows, size: 18),
          label: const Text('Compare selected'),
        ),
      ],
    ),
  );

  Widget comparisonView() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      pageTitle(
        'Compare investigations',
        'Understand differences in research scope before interpreting results.',
      ),
      if (selected.length < 2)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.compare_arrows, size: 36, color: orange),
              const SizedBox(height: 16),
              const Text('Select two or three studies to begin.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => navigate(0),
                child: const Text('Explore investigations'),
              ),
            ],
          ),
        )
      else ...[
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: selected.values
              .map(
                (s) => InputChip(
                  label: Text(s.shortName),
                  onDeleted: () {
                    toggle(s);
                    if (selected.length >= 2) openComparison();
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        if (comparing) const LinearProgressIndicator(),
        if (comparisonError != null) errorBox(comparisonError!, openComparison),
        if (comparison != null) ...[
          Panel(
            padding: EdgeInsets.zero,
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: math.max(c.maxWidth, 760),
                  child: Column(
                    children: [
                      Container(
                        color: const Color(0xFFF9FAFC),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              width: 155,
                              child: Text(
                                'RESEARCH ATTRIBUTE',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: muted,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ...selected.values.map(
                              (s) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.shortName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                      Text(
                                        s.title,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...(comparison!['rows'] as List).map(
                        (r) => Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            border: Border(top: BorderSide(color: line)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 155,
                                child: Text(
                                  r['label'] as String,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              ...(r['values'] as List).map(
                                (v) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      (v as List).join('\n'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.7,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Scope comparison only. Different measurements and experimental conditions are not pooled.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: answering ? null : explain,
            icon: answering
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Explain this comparison'),
          ),
          const SizedBox(height: 20),
          if (explanation != null) explanationView(explanation!),
        ],
      ],
    ],
  );

  Widget assistant() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      pageTitle(
        'Ask the evidence.',
        'Search NASA report passages and inspect the pages behind an answer.',
      ),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Tag('DOCUMENT-GROUNDED RESEARCH', color: Color(0xFF377D80)),
            const SizedBox(height: 18),
            TextField(
              controller: question,
              minLines: 2,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText:
                    'For example: What limitations affected FLEX droplet measurements?',
              ),
              onSubmitted: (_) {
                if (!answering) ask();
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                        'What caused fuel needle contamination in FLEX?',
                        'How does airflow affect solid flame extinction?',
                        'What is the smoke point in SPICE?',
                      ]
                      .map(
                        (q) => ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            question.text = q;
                          },
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: 20),
            Text(
              selected.isEmpty
                  ? 'Searching all three indexed reports · English questions'
                  : 'Restricted to selected studies: ${selected.values.map((s) => s.shortName).join(', ')}',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            if (selected.isNotEmpty)
              TextButton(
                onPressed: () => setState(() {
                  selected.clear();
                  comparison = null;
                  explanation = null;
                }),
                child: const Text('Search all reports instead'),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: answering ? null : ask,
              icon: answering
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.manage_search, size: 20),
              label: Text(
                answering ? 'Retrieving evidence…' : 'Search and explain',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      if (answerError != null) errorBox(answerError!, ask),
      if (answer != null) explanationView(answer!),
      const SizedBox(height: 24),
      footer(),
    ],
  );

  Widget explanationView(Explanation value) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome_outlined, color: orange, size: 21),
            const SizedBox(width: 10),
            Text(
              value.mode == 'ai_rag'
                  ? 'Evidence-grounded explanation'
                  : value.mode == 'retrieved'
                  ? 'Retrieved source excerpts'
                  : value.mode == 'insufficient_evidence'
                  ? 'More evidence is needed'
                  : 'Curated research summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: canvas,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value.status,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
        ...value.sections.map(
          (section) => Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.heading,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  section.text,
                  style: const TextStyle(height: 1.8, fontSize: 13),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: section.evidenceIds
                      .where((id) => value.sources.any((s) => s.id == id))
                      .map((id) {
                        final source = value.sources.firstWhere(
                          (s) => s.id == id,
                        );
                        return ActionChip(
                          avatar: const Icon(
                            Icons.open_in_new,
                            size: 13,
                            color: orange,
                          ),
                          label: Text(
                            source.documentId != null
                                ? '${source.documentId!.toUpperCase()} · p${source.pdfPage}'
                                : source.id,
                            style: const TextStyle(fontSize: 10),
                          ),
                          onPressed: () => openSource(source),
                        );
                      })
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        if (value.sources.isNotEmpty) ...[
          const SizedBox(height: 22),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Inspect evidence (${value.sources.length})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            children: value.sources.map(sourceCard).toList(),
          ),
        ],
      ],
    ),
  );

  Widget sourceCard(Evidence source) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          source.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 5),
        Text(
          source.location,
          style: const TextStyle(color: orange, fontSize: 11),
        ),
        const SizedBox(height: 9),
        Text(
          source.text,
          style: const TextStyle(color: muted, fontSize: 12, height: 1.7),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => openSource(source),
          icon: const Icon(Icons.open_in_new, size: 14),
          label: Text(
            source.documentId != null
                ? 'Open original PDF at page ${source.pdfPage}'
                : 'Open NASA source',
            style: const TextStyle(fontSize: 11),
          ),
        ),
      ],
    ),
  );

  Widget sourceLibrary() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      pageTitle(
        'A source behind every insight.',
        'Original reports, traceable pages, and clearly stated data availability.',
      ),
      ...documents.map(
        (doc) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Panel(
            child: Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: orange,
                  size: 34,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        (doc['investigationIds'] as List).join(' · '),
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Open original PDF',
                  onPressed: () => openSource(
                    Evidence.fromJson({
                      'id': doc['id'],
                      'title': doc['title'],
                      'url': doc['sourceUrl'],
                      'text': '',
                      'location': 'Original PDF',
                      'documentId': doc['id'],
                      'pdfPage': 1,
                    }),
                  ),
                  icon: const Icon(Icons.open_in_new, color: orange),
                ),
              ],
            ),
          ),
        ),
      ),
      if (documents.isEmpty)
        errorBox('Report library is not available yet.', loadDocuments),
      const SizedBox(height: 16),
      ...catalog.map(
        (s) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.shortName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => showEvidence(s),
                      child: const Text('View provenance'),
                    ),
                  ],
                ),
                Text(
                  'DOI ${s.doi}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(s.limitations.first, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      footer(),
    ],
  );

  Widget sampleView() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      pageTitle(
        'FLEX measurement explorer',
        'A small, source-checked view of reported droplet burning data.',
      ),
      const Panel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: orange),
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
      if (sampleError != null) errorBox(sampleError!, loadSample),
      if (sample == null && sampleError == null)
        const LinearProgressIndicator(),
      if (sample != null) ...[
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
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 260,
                width: double.infinity,
                child: CustomPaint(painter: _SamplePainter(sample!)),
              ),
              const Wrap(
                spacing: 12,
                children: [
                  Tag('Methanol', color: orange),
                  Tag('Heptane', color: Color(0xFF487F88)),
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
              rows: sample!
                  .map(
                    (r) => DataRow(
                      cells: [
                        DataCell(
                          TextButton(
                            onPressed: () => openSource(
                              Evidence.fromJson({
                                'id': r['record_id'],
                                'title': 'FLEX Table IX',
                                'url': r['source_report_url'],
                                'text': '',
                                'location': 'Table IX',
                                'documentId': 'flex',
                                'pdfPage': r['pdf_page'],
                              }),
                            ),
                            child: Text(r['report_test_id'] as String),
                          ),
                        ),
                        DataCell(Text(r['fuel'] as String)),
                        DataCell(Text('${r['pressure_mmhg']}')),
                        DataCell(
                          Text(
                            r['initial_diameter_mm']?.toString() ??
                                'Not listed',
                          ),
                        ),
                        DataCell(
                          Text(
                            r['burning_rate_constant_mm2_s']?.toString() ??
                                'Not listed',
                          ),
                        ),
                        DataCell(Text(r['test_end_raw'] as String)),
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

  Widget pageTitle(String title, String subtitle) => Padding(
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
        Text(subtitle, style: const TextStyle(color: muted, height: 1.7)),
      ],
    ),
  );

  Widget errorBox(String message, VoidCallback retry) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Panel(
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(message, style: const TextStyle(color: Color(0xFFAA472C))),
          OutlinedButton(onPressed: retry, child: const Text('Try again')),
        ],
      ),
    ),
  );

  Widget footer() => const Text(
    'PUBLIC NASA SOURCES  ·  Source files audited 7 Nov 2026  ·  Research support, with evidence you can inspect.',
    style: TextStyle(color: muted, fontSize: 10, height: 1.7),
  );
}

class _SamplePainter extends CustomPainter {
  final List<Json> records;
  _SamplePainter(this.records);
  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(50, 15, size.width - 75, size.height - 60);
    void label(String value, Offset position) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: const TextStyle(fontSize: 10, color: muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, position);
    }

    for (var i = 0; i <= 4; i++) {
      final y = plot.bottom - plot.height * i / 4;
      canvas.drawLine(
        Offset(plot.left, y),
        Offset(plot.right, y),
        Paint()..color = line,
      );
      label((i / 4).toStringAsFixed(2), Offset(12, y - 6));
      final x = plot.left + plot.width * i / 4;
      label((1 + i).toString(), Offset(x - 3, plot.bottom + 8));
    }
    label('K [mm²/s]', const Offset(4, 0));
    label(
      'Initial diameter [mm]',
      Offset(math.max(50, plot.center.dx - 40), plot.bottom + 28),
    );
    for (final row in records) {
      final x = row['initial_diameter_mm'] as num?;
      final y = row['burning_rate_constant_mm2_s'] as num?;
      if (x == null || y == null) continue;
      final point = Offset(
        plot.left + (x - 1) / 4 * plot.width,
        plot.bottom - y * plot.height,
      );
      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = row['fuel'] == 'Methanol'
              ? orange
              : const Color(0xFF487F88),
      );
      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SamplePainter oldDelegate) =>
      oldDelegate.records != records;
}
