import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/research_repository.dart';
import 'data/repositories/research_repository_impl.dart';
import 'data/services/api_client.dart';
import 'viewmodels/viewmodels.dart';
import 'viewmodels/library/library_cubit.dart';
import 'views/workspace_page.dart';

export 'views/workspace_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep Flutter Web controls available to screen readers and browser automation.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const OrbitFlameApp());
}

class OrbitFlameApp extends StatefulWidget {
  final ApiClient? api;
  final ResearchRepository? repository;

  const OrbitFlameApp({super.key, this.api, this.repository});

  @override
  State<OrbitFlameApp> createState() => _OrbitFlameAppState();
}

class _OrbitFlameAppState extends State<OrbitFlameApp> {
  late final ResearchRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        ResearchRepositoryImpl(apiClient: widget.api ?? ApiClient());
  }

  @override
  void dispose() {
    if (widget.api == null && widget.repository == null) {
      _repository.apiClient.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ResearchRepository>.value(
      value: _repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LibraryCubit>(create: (_) => LibraryCubit()),
          BlocProvider<NavigationCubit>(create: (_) => NavigationCubit()),
          BlocProvider<SelectionBloc>(create: (_) => SelectionBloc()),
          BlocProvider<ExplorerBloc>(
            create: (_) =>
                ExplorerBloc(repository: _repository)
                  ..add(const LoadInvestigations()),
          ),
          BlocProvider<ComparisonBloc>(
            create: (_) => ComparisonBloc(repository: _repository),
          ),
          BlocProvider<AssistantBloc>(
            create: (_) => AssistantBloc(repository: _repository),
          ),
          BlocProvider<SourceLibraryBloc>(
            create: (_) =>
                SourceLibraryBloc(repository: _repository)
                  ..add(const LoadDocuments()),
          ),
          BlocProvider<FlexBloc>(
            create: (_) => FlexBloc(repository: _repository),
          ),
        ],
        child: MaterialApp(
          title: 'OrbitFlame',
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          home: const WorkspacePage(),
        ),
      ),
    );
  }
}

/// Backwards compatibility alias
typedef Workspace = WorkspacePage;
