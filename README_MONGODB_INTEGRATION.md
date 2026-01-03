# Recipe App - MongoDB Integration Guide

## Project Structure

```
Mobile-App/
├── flutter_application_2/          # Flutter Frontend
│   ├── lib/
│   │   ├── main.dart               # App entry point
│   │   ├── recipe.dart             # Recipe model with JSON serialization
│   │   ├── recipe_service.dart     # API service for backend communication
│   │   ├── recipe_list_page.dart   # Main page with recipe list
│   │   ├── add_recipe_page.dart    # Form to add new recipes
│   │   ├── recipe_details_page.dart # Recipe details view
│   │   └── _empty_state.dart       # Empty state widget
│   └── pubspec.yaml
└── recipe_backend/                 # Dart Backend Server
    ├── bin/
    │   └── server.dart             # Backend API server
    └── pubspec.yaml

```

## How It Works

### Backend (recipe_backend)
- **Technology**: Dart with Shelf web framework
- **Database**: MongoDB Atlas
- **Port**: localhost:8080
- **Endpoints**:
  - `GET /recipes` - Fetch all recipes
  - `POST /recipes` - Add a new recipe
  - `DELETE /recipes/<id>` - Delete a recipe by ID

### Frontend (flutter_application_2)
- **Technology**: Flutter
- **HTTP Client**: http package
- **Features**:
  - Fetch recipes from backend on app start
  - Add new recipes (saved to MongoDB)
  - Delete recipes
  - Beautiful UI with loading states

## Running the App

### 1. Start the Backend Server

```bash
cd recipe_backend
dart run bin/server.dart
```

You should see: `Server listening on localhost:8080`

### 2. Update Backend URL (if needed)

In `flutter_application_2/lib/recipe_service.dart`, change the URL based on where you run the app:

- **Android Emulator**: `http://10.0.2.2:8080` (default)
- **iOS Simulator**: `http://localhost:8080`
- **Real Device**: `http://<your-computer-ip>:8080`

### 3. Run the Flutter App

```bash
cd flutter_application_2
flutter run
```

## Testing

1. Start the backend server
2. Run the Flutter app
3. The app will automatically fetch existing recipes from MongoDB
4. Add a new recipe using the "+" button
5. The recipe will be saved to MongoDB and appear in your list
6. Delete recipes by viewing details and clicking the delete icon

## MongoDB Connection

The backend connects to MongoDB Atlas with the connection string in `server.dart`:
```dart
'mongodb+srv://Walid:walidorabi777@walid-db.dtsbsni.mongodb.net/?appName=Walid-DB'
```

**Note**: For security, consider moving credentials to environment variables in production.

## Troubleshooting

### Backend not accessible from Flutter app
- Check that backend is running on port 8080
- Verify the backend URL in `recipe_service.dart` matches your setup
- For Android emulator, use `10.0.2.2` instead of `localhost`

### Recipes not loading
- Check backend console for errors
- Verify MongoDB connection is successful
- Check network permissions in Flutter app

### Dependencies missing
```bash
# Backend
cd recipe_backend
dart pub get

# Frontend
cd flutter_application_2
flutter pub get
```

## Next Steps

- Add recipe editing functionality
- Implement search and filtering
- Add recipe images
- User authentication
- Error handling improvements
