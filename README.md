# QuestLog 🎮

**A "Goodreads for Video Games" mobile application built with Flutter & Node.js.**

QuestLog allows users to track their video game collection, discover new titles, manage their backlog, and document their gaming journey with reviews and personal notes.

![QuestLog Banner](assets/icons/app_icon.png)

## 🚀 Features

### 📚 Library Management
*   **Organize Your Collection**: Categorize games into *Playing*, *Completed*, *Backlog*, and *Dropped*.
*   **Progress Tracking**: Update your progress percentage with a single tap.
*   **Sorting & Filtering**: Sort by Date Added, Alphabetical, or Progress.

### 🔍 Discovery & Search
*   **Power Search**: Instant search results powered by the RAWG.io API.
*   **Browse Categories**: Explore lists for *New Releases*, *Top Rated*, *Indie*, *RPG*, and more.
*   **Game Details**: View rich metadata, including release dates, developers, platforms, screenshots, and trailers.

### 📝 Social Journal
*   **Rate & Review**: Rate games on a 5-star scale and write detailed reviews.
*   **Community Reviews**: See what others are saying about a game.

### 📊 Profile & Statistics
*   **Visual Stats**: View charts and counts of your playing habits.
*   **Completion Rate**: Track how many games you've actually finished.
*   **Customization**: Upload a profile picture from your Gallery (Mobile) or PC (Desktop).

### ⚙️ Settings
*   **Theme Support**: Toggle between Light and Dark modes.
*   **Data Management**: Export your library data or clear local cache.

---

## 🛠️ Tech Stack

### Frontend (Mobile/Desktop)
*   **Framework**: [Flutter](https://flutter.dev/) (Dart) 3.6+
*   **State Management**: [GetX](https://pub.dev/packages/get) (MVC Pattern)
*   **Navigation**: GetX Named Routes
*   **Local Storage**: [GetStorage](https://pub.dev/packages/get_storage)

### Backend (API)
*   **Runtime**: [Node.js](https://nodejs.org/) & [Express](https://expressjs.com/)
*   **Database**: [Supabase](https://supabase.com/) (PostgreSQL)
*   **External API**: [RAWG.io](https://rawg.io/apidocs) (Game Metadata)

---

## 🏗️ Architecture

This project follows a strict **Clean Architecture / MVC** pattern using GetX Modules.

```
lib/
├── app/
│   ├── data/
│   │   ├── models/       # Data models (Game, Review, User)
│   │   ├── providers/    # API clients (Dio)
│   │   └── repositories/ # Data abstraction layer
│   ├── modules/
│   │   ├── home/         # Home (Dashboard) Logic & UI
│   │   ├── library/      # Library Logic & UI
│   │   ├── game_detail/  # Game Details Logic & UI
│   │   └── ...           # Other modules (Profile, Search, Auth)
│   └── routes/           # Centralized Routing (AppPages)
```

---

## ⚡ Getting Started

### Prerequisites
*   Flutter SDK
*   Node.js & npm
*   A Supabase Project
*   A RAWG.io API Key

### Backend Setup
1.  Navigate to the backend folder:
    ```bash
    cd backend
    ```
2.  Install dependencies:
    ```bash
    npm install
    ```
3.  Create a `.env` file in `backend/` and add your credentials:
    ```env
    PORT=3000
    SUPABASE_URL=your_supabase_url
    SUPABASE_KEY=your_supabase_key
    JWT_SECRET=your_jwt_secret
    RAWG_API_KEY=your_rawg_key
    ```
4.  Start the server:
    ```bash
    npm start
    ```

### Supabase Setup
1.  Create a new Supabase project.
2.  Run the following SQL snippet in the SQL Editor to set up the database schema (if not using migrations):
    *(Note: Refer to backend/schema.sql if available, otherwise just ensure you have the required tables).*
3.  **Storage Setup** (Crucial for Profile Pictures):
    *   Go to **Storage** in your Supabase dashboard.
    *   Create a new bucket named `avatars`.
    *   **IMPORTANT**: Toggle "Public Bucket" to **ON**.
    *   Add a policy to allow authenticated users to upload:
        *   Allowed operations: `INSERT`, `UPDATE`, `SELECT`
        *   Target roles: `authenticated` (or `anon` if testing without auth)

### Frontend Setup
1.  Navigate to the project root:
    ```bash
    cd ..
    ```
2.  Install Flutter dependencies:
    ```bash
    flutter pub get
    ```
3.  Run the app:
    ```bash
    flutter run
    ```
4.  **Configuration**:
    *   Open `lib/main.dart`.
    *   Locate the `Supabase.initialize` call (around line 40).
    *   Replace `url` and `anonKey` with your own Supabase project credentials.

### 🔑 Obtaining Credentials
*   **Supabase**:
    *   Go to your Project Dashboard -> Settings -> API.
    *   Copy **Project URL** and **anon public** key.
*   **RAWG**:
    *   Sign up at [rawg.io/apidocs](https://rawg.io/apidocs).
    *   Get your free API Key.

### ❓ Troubleshooting
*   **"Connection refused"**:
    *   Ensure your backend server is running (`npm start`).
    *   If running on an Android Emulator, ensure your backend uses `0.0.0.0` or your machine's IP, and the app points to `10.0.2.2`.
*   **Images not loading**:
    *   Check that your `avatars` bucket is set to **Public** in Supabase Storage settings.

