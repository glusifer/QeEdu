import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/stats/presentation/historical_session_loader.dart';
import 'package:qe_edu/features/stats/presentation/retention_screen.dart';
import 'package:qe_edu/features/stats/presentation/sessions_history_screen.dart';
import 'package:qe_edu/features/stats/presentation/stats_screen.dart';
import 'package:qe_edu/features/stats/presentation/topics_screen.dart';

import '../../features/certifications/presentation/certifications_screen.dart';
import '../../features/collections/presentation/collection_detail_screen.dart';
import '../../features/gamification/presentation/achievements_screen.dart'
    as qe_achievements;
import '../../features/home/presentation/home_screen.dart';
import '../../features/import/presentation/import_wizard_screen.dart';
import '../../features/learning/presentation/session_screen.dart';
import '../../features/learning/presentation/session_summary_screen.dart';
import '../../features/library/presentation/ai_prompt_screen.dart';
import '../../features/library/presentation/chapter_detail_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/library/presentation/pack_detail_screen.dart';
import '../../features/library/presentation/question_browser_screen.dart';
import '../../features/library/presentation/question_editor_screen.dart';
import '../../features/library/presentation/word_editor_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stats/presentation/heatmap_screen.dart';
import '../../features/stats/presentation/velocity_screen.dart';
import 'app_shell.dart';
import 'deep_links.dart';
import 'routes.dart';

/// Persistent root navigator key preventing overlay key collisions during state changes.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// The main router provider for the app.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/${QeRoutes.home}',
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final external = deepLinkRedirect(state.matchedLocation, state.extra);
      if (external != null) return external;
      return null;
    },
    routes: [
      GoRoute(
        path: '/${QeRoutes.session}',
        name: QeRoutes.session,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final args = SessionArgs(
            mode: extra['mode'] as String? ?? 'daily',
            limit: extra['limit'] as int?,
            packId: extra['packId'] as int?,
            topicId: extra['topicId'] as int?,
            includeNew: extra['includeNew'] as bool? ?? false,
            disableSrsRepeats: extra['disableSrsRepeats'] as bool? ?? false,
            resumeSessionId: extra['resumeSessionId'] as int?,
            questionIds: (extra['questionIds'] as List?)?.cast<int>(),
          );
          return SessionScreen(args: args);
        },
      ),
      GoRoute(
        path: '/${QeRoutes.sessionSummary}',
        name: QeRoutes.sessionSummary,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return SessionSummaryScreen(
            totalQuestions: extra['totalQuestions'] as int,
            correctAnswers: extra['correctAnswers'] as int,
            finalXp: extra['finalXp'] as int? ?? 0,
            currentStreak: extra['currentStreak'] as int,
            previousXp: extra['previousXp'] as int,
            userResponses:
                extra['userResponses'] as List<QuestionReviewItem>? ?? const [],
            isSingleRun: extra['isSingleRun'] as bool? ?? false,
          );
        },
      ),
      GoRoute(
        path: '/achievements',
        builder: (context, state) {
          return const qe_achievements.AchievementsScreen();
        },
      ),
      GoRoute(
        path: '/${QeRoutes.import}',
        name: QeRoutes.import,
        builder: (context, state) {
          final extra = state.extra;
          final isSample = extra is Map && extra['sample'] == true;
          return ImportWizardScreen(isSample: isSample);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/${QeRoutes.home}',
                name: QeRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/${QeRoutes.library}',
                name: QeRoutes.library,
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  GoRoute(
                    path: 'generate',
                    name: QeRoutes.aiPrompt,
                    builder: (context, state) => const AiPromptScreen(),
                  ),
                  GoRoute(
                    path: 'search',
                    name: QeRoutes.search,
                    builder: (context, state) => const SearchScreen(),
                  ),
                  GoRoute(
                    path: 'certifications',
                    name: QeRoutes.certifications,
                    builder: (context, state) => const CertificationsScreen(),
                  ),
                  GoRoute(
                    path: 'collections/:id',
                    name: QeRoutes.collectionDetail,
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return CollectionDetailScreen(collectionId: id);
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return PackDetailScreen(packId: id);
                    },
                    routes: [
                      GoRoute(
                        path: 'questions',
                        builder: (context, state) {
                          final id = int.parse(state.pathParameters['id']!);
                          return QuestionBrowserScreen(packId: id);
                        },
                      ),
                      GoRoute(
                        path: 'notes',
                        name: QeRoutes.packNotes,
                        builder: (context, state) {
                          final id = int.parse(state.pathParameters['id']!);
                          return NotesScreen(packId: id);
                        },
                      ),
                      GoRoute(
                        path: 'questions/:questionId',
                        builder: (context, state) => QuestionEditorScreen(
                          questionId: int.parse(
                            state.pathParameters['questionId']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'words/new',
                        builder: (context, state) => WordEditorScreen(
                          packId: int.parse(state.pathParameters['id']!),
                          topicId: int.tryParse(
                            state.uri.queryParameters['chapter'] ?? '',
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'words/:questionId',
                        builder: (context, state) => WordEditorScreen(
                          packId: int.parse(state.pathParameters['id']!),
                          questionId: int.parse(
                            state.pathParameters['questionId']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'chapter/:topicId',
                        builder: (context, state) {
                          final packId = int.parse(state.pathParameters['id']!);
                          final topicId = int.parse(
                            state.pathParameters['topicId']!,
                          );
                          return ChapterDetailScreen(
                            packId: packId,
                            topicId: topicId,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/${QeRoutes.stats}',
                name: QeRoutes.stats,
                builder: (context, state) => const StatsScreen(),
                routes: [
                  GoRoute(
                    path: 'retention',
                    builder: (context, state) => const RetentionScreen(),
                  ),
                  GoRoute(
                    path: 'topics',
                    builder: (context, state) => const TopicsScreen(),
                  ),
                  GoRoute(
                    path: 'velocity',
                    builder: (context, state) => const VelocityScreen(),
                  ),
                  GoRoute(
                    path: 'heatmap',
                    builder: (context, state) => const HeatmapScreen(),
                  ),
                  GoRoute(
                    path: 'sessions',
                    builder: (context, state) => const SessionsHistoryScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (context, state) {
                          // deepLinkRedirect guarantees a Session here.
                          final session = state.extra! as Session;
                          return HistoricalSessionLoader(session: session);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/${QeRoutes.profile}',
                name: QeRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: QeRoutes.settings,
                    name: QeRoutes.settings,
                    builder: (context, state) => const SettingsScreen(),
                    routes: [
                      GoRoute(
                        path: QeRoutes.about,
                        name: QeRoutes.about,
                        builder: (context, state) => const AboutScreen(),
                      ),
                      // backup will be added here in M23
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
