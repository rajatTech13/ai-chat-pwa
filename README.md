# AI Chat PWA

An installable AI chat assistant built with **Flutter Web**, powered by the **Google Gemini API**.
One codebase runs on Android, iOS, and desktop, and installs from the browser with no app store.

**Live demo:** https://rajat-ai-chat.netlify.app

## Screenshots
| Empty | Chat | Settings |
|---|---|---|
| ![Empty](docs/screenshots/01-empty-state.png) | ![Chat](docs/screenshots/02-chat.png) | ![Settings](docs/screenshots/03-settings.png) |

## Features
- Chat with conversation context (last 20 messages)
- Persistent chat history (works offline for reading)
- Settings: API key, model, system prompt, temperature, light/dark/system theme
- Typed error handling: network, invalid key, rate limit, blocked content, server errors, with a Retry button
- Responsive layout for phone and desktop; Enter to send, Shift+Enter for a new line
- Installable PWA (manifest + service worker)

## Architecture
Feature-first Clean Architecture:

```
lib/
├── app/        # App shell: router (go_router), theme (Material 3)
├── core/       # Shared: Result<T>, sealed Failures, constants, providers
└── features/
    ├── chat/
    │   ├── domain/        # Entities, repository contract, SendMessage use case
    │   ├── data/          # Gemini datasource (Dio), local datasource, repository impl
    │   └── presentation/  # Riverpod notifier, page, widgets
    └── settings/          # Same three layers
```

- **State management / DI:** Riverpod (`Notifier`)
- **Error handling:** repositories return `Result<T>`, never throw to the UI
- **Testing:** the use case is unit tested with a fake repository (`flutter test`)

## Run locally
```
flutter pub get
flutter run -d chrome
```
Open **Settings**, paste a Gemini API key from https://aistudio.google.com/apikey and start chatting.

## Build and deploy
```
flutter build web --release
```
Deploy `build/web` to Firebase Hosting, Netlify, or Vercel (HTTPS is required for PWA install).

## Security note
This is a client-side demo: each user enters **their own** API key, which is stored only in their browser.
Never ship your own key inside a web app. For production, call the AI through a small backend proxy.

## Tech
Flutter · Dart · Riverpod · go_router · Dio · shared_preferences · Gemini API
