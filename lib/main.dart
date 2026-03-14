import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_feed/blocs/feed/feed_bloc.dart';
import 'package:instagram_feed/blocs/post_interaction/post_interaction_cubit.dart';
import 'package:instagram_feed/repositories/post_repository.dart';
import 'package:instagram_feed/screens/home_feed_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const InstagramFeedApp());
}

class InstagramFeedApp extends StatelessWidget {
  const InstagramFeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PostRepository>(
          create: (_) => PostRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<FeedBloc>(
            create: (ctx) => FeedBloc(repository: ctx.read<PostRepository>()),
          ),
          BlocProvider<PostInteractionCubit>(
            create: (_) => PostInteractionCubit(),
          ),
        ],
        child: MaterialApp(
          title: 'Instagram Feed',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE1306C),
              brightness: Brightness.light,
              primary: const Color(0xFFE1306C),
            ),
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
            ),
            iconTheme: const IconThemeData(size: 26, color: Colors.black87),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.black87, fontSize: 14),
              bodySmall: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE1306C),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF121212),
              foregroundColor: Colors.white,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
            ),
            iconTheme: const IconThemeData(size: 26, color: Colors.white),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white, fontSize: 14),
              bodySmall: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          themeMode: ThemeMode.light,
          home: const HomeFeedScreen(),
        ),
      ),
    );
  }
}
