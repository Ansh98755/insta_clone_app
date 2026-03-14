# Instagram Home Feed Clone

A highly polished Flutter replication of the Instagram Home Feed with mirror-level visual fidelity, clean architecture, and advanced interactions (carousel, pinch-to-zoom, infinite scroll, like/save toggles).

## State Management

**Bloc (flutter_bloc)** is used for:

- **FeedBloc**: Loads initial feed (stories + first page of posts) and handles pagination. States: `initial`, `loading`, `loaded`, `failure`. Events: `FeedLoadRequested`, `FeedLoadMoreRequested`.
- **PostInteractionCubit**: Holds local UI state for **Like** and **Save** per post. State is in-memory only (not persisted). The feed UI uses `BlocBuilder<PostInteractionCubit, PostInteractionState>` so that only like/save icons rebuild when toggled.

This keeps the feed data flow and local interaction state separate and testable, and avoids a single large `StatefulWidget`.

## How to Run

1. **Prerequisites**: Flutter SDK (e.g. 3.8+).
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```
   Choose a device or emulator when prompted.

### Build for release

- **Android**: `flutter build apk` or `flutter build appbundle`
- **iOS**: `flutter build ios`

## Features Delivered

- **Top bar**: Logo (Instagram text), Notifications (heart), Messages (paper plane).
- **Stories tray**: Horizontal scroll with gradient rings and avatars.
- **Post feed**: Header (avatar, username), carousel with dot indicator, action row (like, comment, share, save), caption and time ago.
- **Carousel**: Multiple images per post with smooth horizontal `PageView` and synchronized dot indicator.
- **Pinch-to-zoom**: Pinch on an image opens a full-screen overlay that scales; on release it animates back to original scale and dismisses.
- **Like / Save**: Toggle state locally via `PostInteractionCubit`; heart and bookmark icons update immediately.
- **Share / Comments**: Show a custom SnackBar that persists for a few seconds.
- **Mock data**: All data from `PostRepository` (no hardcoded data in UI). Repository returns `Future` with 1.5s simulated delay for initial load.
- **Loading**: Shimmer placeholder (no spinners) for initial load.
- **Assets**: No images in `pubspec`; high-quality public URLs with `cached_network_image` for memory and disk caching.
- **Infinite scroll**: When the user is ~2 posts from the bottom, the next page of 10 posts is fetched and appended.

## Project Structure

- `lib/models/` — `User`, `Story`, `Post`
- `lib/repositories/` — `PostRepository` (mock data, delay, pagination)
- `lib/blocs/feed/` — `FeedBloc`, events, states
- `lib/blocs/post_interaction/` — `PostInteractionCubit` and state
- `lib/widgets/` — Top bar, stories tray, shimmer, carousel, pinch overlay, feed item, snackbar
- `lib/screens/` — `HomeFeedScreen` (list + infinite scroll)
