# QuestLog Backend

Node.js + Express backend for QuestLog Flutter app with Supabase PostgreSQL.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create `.env` file with your Supabase credentials:
```
SUPABASE_URL=your_supabase_url
SUPABASE_KEY=your_supabase_anon_key
JWT_SECRET=your_jwt_secret_key
PORT=3000
```

3. Run the server:
```bash
npm start
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/register | Register new user |
| POST | /api/auth/login | Login user |
| GET | /api/library | Get user's game library |
| POST | /api/library | Add game to library |
| PATCH | /api/library/:id/progress | Update game progress |
| PATCH | /api/library/:id/status | Update game status |
| DELETE | /api/library/:id | Remove game from library |
