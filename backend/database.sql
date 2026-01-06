-- ============================================
-- QUESTLOG DATABASE SCHEMA FOR SUPABASE
-- ============================================
-- Run this SQL in your Supabase SQL Editor
-- (Dashboard > SQL Editor > New Query)
-- ============================================

-- 1. CREATE USERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    username VARCHAR(100) NOT NULL,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. CREATE USER_GAMES TABLE (Library)
-- ============================================
CREATE TABLE IF NOT EXISTS user_games (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    game_id INTEGER NOT NULL,
    game_name VARCHAR(255) NOT NULL,
    game_image TEXT,
    status VARCHAR(20) DEFAULT 'backlog' CHECK (status IN ('playing', 'completed', 'backlog', 'dropped')),
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    added_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Ensure each user can only have one entry per game
    UNIQUE(user_id, game_id)
);

-- 3. DISABLE ROW LEVEL SECURITY (for development)
-- ============================================
-- This makes it easier during development
-- Enable RLS later for production security
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE user_games DISABLE ROW LEVEL SECURITY;

-- 3. CREATE REVIEWS TABLE (Social Journal)
-- ============================================
CREATE TABLE IF NOT EXISTS reviews (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    game_id INTEGER NOT NULL,
    game_name VARCHAR(255) NOT NULL,
    rating DOUBLE PRECISION NOT NULL CHECK (rating >= 1 AND rating <= 5),
    content TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Ensure one review per user per game
    UNIQUE(user_id, game_id)
);

ALTER TABLE reviews DISABLE ROW LEVEL SECURITY;

-- ============================================
-- DONE! Your tables are ready.
-- ============================================
-- To verify, go to: Table Editor in Supabase
-- You should see 'users' and 'user_games' tables
-- ============================================
