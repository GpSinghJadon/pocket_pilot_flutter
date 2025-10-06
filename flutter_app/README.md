# flutter_app

# PocketPilot Flutter App

A comprehensive budget and expense management application built with Flutter.

## Features

- **User Authentication**: Secure login and registration
- **Expense Tracking**: Record and categorize your expenses
- **Income Management**: Track various income sources
- **Budget Creation**: Set and monitor monthly budgets
- **Visual Analytics**: Charts and graphs for expense analysis
- **Category Management**: Customize expense and income categories
- **Profile Management**: User settings and preferences

## Technology Stack

- **Frontend**: Flutter (Dart)
- **State Management**: BLoC Pattern
- **HTTP Client**: Dio
- **Local Storage**: SharedPreferences & Hive
- **Navigation**: GoRouter
- **Charts**: FL Chart
- **UI Components**: Material Design 3

## Project Structure

```
lib/
├── core/
│   ├── config/           # App configuration
│   ├── constants/        # App constants
│   ├── di/              # Dependency injection
│   ├── models/          # Data models
│   ├── network/         # API client
│   ├── services/        # Core services
│   └── theme/           # App theme
├── features/
│   ├── auth/            # Authentication feature
│   ├── expenses/        # Expenses management
│   ├── budgets/         # Budget management
│   ├── home/            # Dashboard
│   └── profile/         # User profile
└── main.dart           # App entry point
```

## API Integration

This app is designed to work with the PocketPilot API based on the OpenAPI specification. The API provides:

- User authentication (register, login)
- Expense CRUD operations
- Income tracking
- Budget management
- Category management

## Setup Instructions

### Prerequisites

1. Flutter SDK (latest stable version)
2. Dart SDK
3. Android Studio / VS Code
4. Android SDK (for Android development)
5. Xcode (for iOS development, macOS only)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd pocket_pilot_flutter/flutter_app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run code generation:
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```

4. Configure API base URL:
   - Open `lib/core/config/app_config.dart`
   - Update the `baseUrl` to point to your API server

5. Run the app:
   ```bash
   flutter run
   ```

### Alternative Setup (Windows)

Run the setup script:
```bash
setup.bat
```

## Configuration

### API Configuration

Update the API base URL in `lib/core/config/app_config.dart`:

```dart
static const String baseUrl = 'https://your-api-url.com';
```

### Environment Variables

The app uses the following configuration:
- API base URL
- Default currency (USD)
- Storage keys for authentication

## Features Overview

### Authentication
- Login with username/email and password
- Registration (coming soon)
- Secure token storage
- Automatic session management

### Dashboard
- Financial overview
- Monthly spending chart
- Recent transactions
- Budget alerts
- Quick actions

### Expenses
- Add/edit/delete expenses
- Category filtering
- Date range filtering
- Receipt attachment (coming soon)
- Search functionality

### Budgets
- Create monthly budgets
- Track spending progress
- Visual budget alerts
- Budget analytics
- Spending trends

### Profile
- User information management
- App preferences
- Security settings
- Support options

## Development

### Code Generation

When you modify model classes with `@JsonSerializable()`, run:

```bash
flutter packages pub run build_runner build
```

### Adding New Features

1. Create feature directory in `lib/features/`
2. Follow the established folder structure:
   ```
   feature_name/
   ├── data/
   ├── domain/
   └── presentation/
       ├── bloc/
       ├── pages/
       └── widgets/
   ```

### State Management

The app uses BLoC pattern for state management:
- Business logic separated from UI
- Reactive programming with streams
- Testable architecture

## Testing

Run tests with:
```bash
flutter test
```

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions:
- Create an issue on GitHub
- Contact the development team

## Roadmap

- [ ] Complete API integration
- [ ] Add receipt scanning
- [ ] Implement notifications
- [ ] Add data export features
- [ ] Multi-currency support
- [ ] Bank account integration
- [ ] Advanced analytics
- [ ] Dark theme optimization

## Architecture

The app follows Clean Architecture principles:

1. **Presentation Layer**: UI components, BLoCs
2. **Domain Layer**: Business logic, entities, use cases
3. **Data Layer**: API clients, repositories, data sources

This ensures:
- Separation of concerns
- Testability
- Maintainability
- Scalability
