# Chirp

Chirp is a null-safe Flutter social app targeting Android and iOS. The app uses
Material 3, Riverpod, go_router, and Firebase services.

## Firebase setup

1. Install the FlutterFire CLI if it is not already installed:

   ```sh
   dart pub global activate flutterfire_cli
   ```

2. Create a Firebase project, then configure this Flutter app:

   ```sh
   flutterfire configure
   ```

   Select the Android and iOS platforms so FlutterFire adds the native Firebase
   configuration files. On Android, this includes
   `android/app/google-services.json`. Add the generated
   `GoogleService-Info.plist` to the Runner target in Xcode if it is not added
   automatically. Chirp initializes Firebase from these native configurations.
3. In Firebase Console, enable Email/Password under Authentication, create a
   Cloud Firestore database, and enable Firebase Storage.
4. Deploy the included Firestore rules:

   ```sh
   firebase deploy --only firestore:rules --project <your-firebase-project-id>
   ```

5. Fetch packages and run the app:

   ```sh
   flutter pub get
   flutter run
   ```

The configured Firebase project must also have Firestore composite indexes for
the chat-list and profile-post queries when Firebase prompts for them.

## Firestore data

- `users/{uid}`: `uid`, `username`, `usernameLowercase`, `email`, `photoUrl`,
  `bio`, `followers`, `following`, `createdAt`.
- `posts/{postId}`: `postId`, `userId`, `text`, `imageUrl`, `likes`,
  `commentsCount`, `createdAt`.
- `stories/{storyId}`: `storyId`, `userId`, `mediaUrl`, `createdAt`, `expiresAt`,
  `viewers`. Active story queries filter on `expiresAt`.
- `chats/{chatId}`: `chatId`, `participants`, `lastMessage`,
  `lastMessageTime`, `unreadCount` (a map keyed by participant UID).
- `chats/{chatId}/messages/{messageId}`: `messageId`, `senderId`, `text`,
  `imageUrl`, `createdAt`, `readBy`.

## Build stages

Stage 1 provides the dependency manifest, Firestore data models, backend
services, security rules, and Firebase setup instructions. Stage 2 adds
Riverpod providers for backend services, authentication/profile state, live
stories/chats/messages, and a paginated posts feed with optimistic likes.
Stage 3 adds auth flows, Material 3 themes, go_router navigation, the feed,
stories, search, chats, post creation, and profile screens. Configure Firebase
for Android and iOS with `flutterfire configure` before launching the app.
Follow/unfollow is available on user profiles, and followed users' active
stories appear in the home story strip.
