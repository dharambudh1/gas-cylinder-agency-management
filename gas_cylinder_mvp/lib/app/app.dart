import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/repositories/agency_repository.dart';
import '../features/auth/agency_cubit.dart';
import '../features/auth/auth_cubit.dart';
import 'di.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class GasCylinderApp extends StatefulWidget {
  const GasCylinderApp({super.key});

  @override
  State<GasCylinderApp> createState() => _GasCylinderAppState();
}

class _GasCylinderAppState extends State<GasCylinderApp> {
  late final _router = createRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider(create: (_) => AgencyCubit(getIt<AgencyRepository>())),
      ],
      child: MaterialApp.router(
        title: 'Gas Cylinder Agency MVP',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
