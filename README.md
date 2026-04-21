# ChatApp

ChatApp is a Flutter messaging demo with onboarding, login/signup flows, chat lists, one-to-one messaging, contacts, notifications, searchable users, profile management, media/file sharing, and a rounded white-and-teal visual style.

## Features

- Splash and onboarding flow
- Login, signup, and forgot password
- Bottom navigation for chats, contacts, user search, notifications, and profile
- Real-time style local chat updates with simulated instant replies
- User profiles, contacts, message timestamps, media/file messages, and shared files view
- Local persistence with `shared_preferences`

## Run

```bash
flutter pub get
flutter run
```

## Notes

- This project uses local storage and seeded sample data to keep the app self-contained.
- Media and files are represented as shareable message cards so the app works without external services.
