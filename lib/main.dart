import 'package:crypto_tracker/core/theme.dart';
import 'package:crypto_tracker/features/crypto%20list/bloc/crypto_bloc.dart';
import 'package:crypto_tracker/features/crypto%20list/bloc/crypto_event.dart';
import 'package:crypto_tracker/features/crypto%20list/data/crypto_repository.dart';
import 'package:crypto_tracker/features/crypto%20list/presentation/crypto_list_page.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_bloc.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_event.dart';
import 'package:crypto_tracker/features/favorites/data/favorites_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CryptoBloc(CryptoRepository())..add(FetchCryptoList()),
        ),
        BlocProvider(
          create: (context) => FavoritesBloc(FavoritesRepository())..add(LoadFavorites()),
        ),
      ],
      child: MaterialApp(
        title: 'CryptoTracker',
        themeMode: ThemeMode.system,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const CryptoListPage(),
      ),
    );
  }
}
