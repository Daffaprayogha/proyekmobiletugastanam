import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/firebase_bootstrap.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/database/local_database.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/user_data_repository.dart';
import 'features/authentication/viewmodels/auth_viewmodel.dart';
import 'features/authentication/views/login_screen.dart';
import 'features/authentication/views/onboarding_category_screen.dart';
import 'features/authentication/views/splash_screen.dart';
import 'features/authentication/views/verify_email_screen.dart';
import 'features/calendar/viewmodels/calendar_viewmodel.dart';
import 'features/garden/viewmodels/garden_viewmodel.dart';
import 'features/home/viewmodels/home_viewmodel.dart';
import 'features/home/views/main_shell.dart';
import 'features/inventory/viewmodels/inventory_viewmodel.dart';
import 'features/notes/viewmodels/notes_viewmodel.dart';
import 'features/profile/viewmodels/profile_viewmodel.dart';
import 'features/schedule/viewmodels/schedule_viewmodel.dart';
import 'features/study_goals/viewmodels/study_goals_viewmodel.dart';
import 'features/tasks/viewmodels/tasks_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  await NotificationService.instance.initialize();

  final localDb = LocalDatabase();
  final authRepo = AuthRepository(localDb: localDb);
  final dataRepo = UserDataRepository(localDb: localDb);

  runApp(
    StudyPlanApp(
      authRepo: authRepo,
      dataRepo: dataRepo,
    ),
  );
}

class StudyPlanApp extends StatelessWidget {
  const StudyPlanApp({
    super.key,
    required this.authRepo,
    required this.dataRepo,
  });

  final AuthRepository authRepo;
  final UserDataRepository dataRepo;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(
            authRepo: authRepo,
            dataRepo: dataRepo,
          )..initializeSession(),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => ProfileViewModel(dataRepo: dataRepo),
        ),
        ChangeNotifierProvider<InventoryViewModel>(
          create: (_) => InventoryViewModel(dataRepo: dataRepo),
        ),
        ChangeNotifierProvider<ScheduleViewModel>(
          create: (ctx) => ScheduleViewModel(
            dataRepo: dataRepo,
            profileVm: ctx.read<ProfileViewModel>(),
          ),
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (ctx) => TasksViewModel(
            dataRepo: dataRepo,
            inventoryVm: ctx.read<InventoryViewModel>(),
            profileVm: ctx.read<ProfileViewModel>(),
          ),
        ),
        ChangeNotifierProvider<NotesViewModel>(
          create: (_) => NotesViewModel(dataRepo: dataRepo),
        ),
        ChangeNotifierProvider<CalendarViewModel>(
          create: (_) => CalendarViewModel(dataRepo: dataRepo),
        ),
        ChangeNotifierProvider<StudyGoalsViewModel>(
          create: (ctx) => StudyGoalsViewModel(
            dataRepo: dataRepo,
            profileVm: ctx.read<ProfileViewModel>(),
          ),
        ),
        ChangeNotifierProvider<GardenViewModel>(
          create: (ctx) => GardenViewModel(
            dataRepo: dataRepo,
            inventoryVm: ctx.read<InventoryViewModel>(),
            profileVm: ctx.read<ProfileViewModel>(),
          ),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => HomeViewModel(),
        ),
      ],
      child: const _StudyPlanRoot(),
    );
  }
}

class _StudyPlanRoot extends StatefulWidget {
  const _StudyPlanRoot();

  @override
  State<_StudyPlanRoot> createState() => _StudyPlanRootState();
}

class _StudyPlanRootState extends State<_StudyPlanRoot> {
  String? _loadedUid;

  void _syncUserSession(String? uid, AuthFlowStatus status) {
    if (status == AuthFlowStatus.authenticated && uid != null) {
      if (_loadedUid == uid) return;
      _loadedUid = uid;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await context.read<ProfileViewModel>().loadForUser(uid);
        if (!mounted) return;
        await Future.wait([
          context.read<InventoryViewModel>().loadForUser(uid),
          context.read<ScheduleViewModel>().loadForUser(uid),
          context.read<TasksViewModel>().loadForUser(uid),
          context.read<NotesViewModel>().loadForUser(uid),
          context.read<CalendarViewModel>().loadForUser(uid),
          context.read<StudyGoalsViewModel>().loadForUser(uid),
        ]);
        if (!mounted) return;
        await context.read<GardenViewModel>().loadForUser(uid);
      });
    } else if (status == AuthFlowStatus.unauthenticated && _loadedUid != null) {
      _loadedUid = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final profileVm = context.watch<ProfileViewModel>();

    _syncUserSession(authVm.currentUid, authVm.status);

    return MaterialApp(
      title: 'StudyPlan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: profileVm.themeMode,
      home: switch (authVm.status) {
        AuthFlowStatus.initializing => const SplashScreen(),
        AuthFlowStatus.unauthenticated => const LoginScreen(),
        AuthFlowStatus.needsEmailVerification => const VerifyEmailScreen(),
        AuthFlowStatus.needsCategorySelection =>
          const OnboardingCategoryScreen(),
        AuthFlowStatus.authenticated => MainShell(uid: authVm.currentUid!),
      },
    );
  }
}
