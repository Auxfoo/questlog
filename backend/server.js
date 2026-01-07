/**
 * ============================================
 * QUESTLOG BACKEND SERVER
 * ============================================
 * Node.js + Express + Supabase
 * 
 * Run: npm install && npm start
 * ============================================
 */

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { createClient } = require('@supabase/supabase-js');

// ============================================
// CONFIGURATION
// ============================================

const app = express();
const PORT = process.env.PORT || 3000;

// Initialize Supabase client
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_KEY
);

// Middleware
app.use(cors());
app.use(express.json({ limit: '10mb' })); // Increase limit for avatar uploads
app.use(express.urlencoded({ limit: '10mb', extended: true }));

// ============================================
// AUTH MIDDLEWARE
// ============================================

const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access token required'
    });
  }

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({
        success: false,
        message: 'Invalid or expired token'
      });
    }
    req.user = user;
    next();
  });
};

// ============================================
// AUTH ROUTES
// ============================================

/**
 * POST /api/auth/register
 * Register a new user
 */
app.post('/api/auth/register', async (req, res) => {
  try {
    const { email, password, username } = req.body;

    // Validate input
    if (!email || !password || !username) {
      return res.status(400).json({
        success: false,
        message: 'Email, password, and username are required'
      });
    }

    // Check if user already exists
    const { data: existingUser } = await supabase
      .from('users')
      .select('id')
      .eq('email', email)
      .single();

    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: 'Email already registered'
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create user
    const { data: newUser, error } = await supabase
      .from('users')
      .insert([{
        email,
        password: hashedPassword,
        username
      }])
      .select('id, email, username, created_at')
      .single();

    if (error) {
      console.error('Registration error:', error);
      return res.status(500).json({
        success: false,
        message: 'Failed to create user'
      });
    }

    // Generate JWT token
    const token = jwt.sign(
      { userId: newUser.id, email: newUser.email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.status(201).json({
      success: true,
      data: {
        id: newUser.id,
        email: newUser.email,
        username: newUser.username,
        token
      }
    });

  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * POST /api/auth/login
 * Login user
 */
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validate input
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required'
      });
    }

    // Find user
    const { data: user, error } = await supabase
      .from('users')
      .select('*')
      .eq('email', email)
      .single();

    if (error || !user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password'
      });
    }

    // Check password
    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password'
      });
    }

    // Generate JWT token
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      success: true,
      data: {
        id: user.id,
        email: user.email,
        username: user.username,
        token
      }
    });

  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * GET /api/auth/me
 * Get current user profile
 */
app.get('/api/auth/me', authenticateToken, async (req, res) => {
  try {
    const { data: user, error } = await supabase
      .from('users')
      .select('id, email, username, avatar_url, created_at')
      .eq('id', req.user.userId)
      .single();

    if (error || !user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    res.json({
      success: true,
      data: user
    });

  } catch (error) {
    console.error('Profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * PATCH /api/auth/avatar
 * Update user's avatar (base64 image data)
 */
app.patch('/api/auth/avatar', authenticateToken, async (req, res) => {
  try {
    const { avatar_base64 } = req.body;

    // avatar_base64 can be null (to remove avatar) or a base64 string
    let avatarUrl = null;

    if (avatar_base64) {
      // Check if it's already a URL (e.g. Supabase Storage)
      if (avatar_base64.startsWith('http')) {
        avatarUrl = avatar_base64;
      } else {
        // Store as data URI in database
        // Format: data:image/png;base64,<base64data>
        avatarUrl = avatar_base64.startsWith('data:')
          ? avatar_base64
          : `data:image/png;base64,${avatar_base64}`;
      }
    }

    const { data: user, error } = await supabase
      .from('users')
      .update({ avatar_url: avatarUrl, updated_at: new Date() })
      .eq('id', req.user.userId)
      .select('id, email, username, avatar_url, created_at')
      .single();

    if (error) {
      console.error('Avatar update error:', error);
      return res.status(500).json({
        success: false,
        message: 'Failed to update avatar'
      });
    }

    res.json({
      success: true,
      data: user,
      message: avatar_base64 ? 'Avatar updated successfully' : 'Avatar removed'
    });

  } catch (error) {
    console.error('Avatar update error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

// ============================================
// LIBRARY ROUTES
// ============================================

/**
 * GET /api/library
 * Get user's game library
 */
app.get('/api/library', authenticateToken, async (req, res) => {
  try {
    const { data: games, error } = await supabase
      .from('user_games')
      .select('*')
      .eq('user_id', req.user.userId)
      .order('added_at', { ascending: false });

    if (error) {
      console.error('Library fetch error:', error);
      return res.status(500).json({
        success: false,
        message: 'Failed to fetch library'
      });
    }

    res.json({
      success: true,
      data: games || []
    });

  } catch (error) {
    console.error('Library error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * POST /api/library
 * Add game to library
 */
app.post('/api/library', authenticateToken, async (req, res) => {
  try {
    const { game_id, game_name, game_image, status = 'backlog', progress = 0 } = req.body;

    // Validate input
    console.log('Adding to library:', { game_id, game_name, status }); // DEBUG LOG

    if (!game_id || !game_name) {
      return res.status(400).json({
        success: false,
        message: 'game_id and game_name are required'
      });
    }

    // Validate status
    const validStatuses = ['playing', 'completed', 'backlog', 'dropped'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid status. Must be: playing, completed, backlog, or dropped'
      });
    }

    // Check if game already in library
    const { data: existingGame } = await supabase
      .from('user_games')
      .select('id')
      .eq('user_id', req.user.userId)
      .eq('game_id', game_id)
      .single();

    if (existingGame) {
      return res.status(409).json({
        success: false,
        message: 'Game already in library'
      });
    }

    // Add game
    const { data: newGame, error } = await supabase
      .from('user_games')
      .insert([{
        user_id: req.user.userId,
        game_id,
        game_name,
        game_image,
        status,
        progress: Math.min(100, Math.max(0, progress))
      }])
      .select()
      .single();

    if (error) {
      console.error('Add game error:', error);
      return res.status(500).json({
        success: false,
        message: 'Failed to add game'
      });
    }

    res.status(201).json({
      success: true,
      data: newGame
    });

  } catch (error) {
    console.error('Add game error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * PATCH /api/library/:id/progress
 * Update game progress
 */
app.patch('/api/library/:id/progress', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { progress } = req.body;

    // Validate progress
    if (progress === undefined || progress < 0 || progress > 100) {
      return res.status(400).json({
        success: false,
        message: 'Progress must be between 0 and 100'
      });
    }

    // Update progress
    const { data: updatedGame, error } = await supabase
      .from('user_games')
      .update({ progress: Math.round(progress) })
      .eq('id', id)
      .eq('user_id', req.user.userId)
      .select()
      .single();

    if (error || !updatedGame) {
      return res.status(404).json({
        success: false,
        message: 'Game not found in library'
      });
    }

    res.json({
      success: true,
      data: updatedGame
    });

  } catch (error) {
    console.error('Update progress error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * PATCH /api/library/:id/status
 * Update game status
 */
app.patch('/api/library/:id/status', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    // Validate status
    const validStatuses = ['playing', 'completed', 'backlog', 'dropped'];
    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid status. Must be: playing, completed, backlog, or dropped'
      });
    }

    // Update status
    const { data: updatedGame, error } = await supabase
      .from('user_games')
      .update({ status })
      .eq('id', id)
      .eq('user_id', req.user.userId)
      .select()
      .single();

    if (error || !updatedGame) {
      return res.status(404).json({
        success: false,
        message: 'Game not found in library'
      });
    }

    res.json({
      success: true,
      data: updatedGame
    });

  } catch (error) {
    console.error('Update status error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * DELETE /api/library/:id
 * Remove game from library
 */
app.delete('/api/library/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    const { error } = await supabase
      .from('user_games')
      .delete()
      .eq('id', id)
      .eq('user_id', req.user.userId);

    if (error) {
      return res.status(404).json({
        success: false,
        message: 'Game not found in library'
      });
    }

    res.json({
      success: true,
      message: 'Game removed from library'
    });

  } catch (error) {
    console.error('Delete game error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

// ============================================
// REVIEW ROUTES
// ============================================

/**
 * GET /api/reviews/:gameId
 * Get reviews for a game
 */
app.get('/api/reviews/:gameId', async (req, res) => {
  try {
    const { gameId } = req.params;

    const { data: reviews, error } = await supabase
      .from('reviews')
      .select(`
        id,
        user_id,
        game_id,
        game_name,
        rating,
        content,
        created_at,
        users (username, avatar_url)
      `)
      .eq('game_id', gameId)
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Fetch reviews error:', error);
      // Return empty list instead of error for smooth UI
      return res.json({
        success: true,
        data: []
      });
    }

    // Format data to flatten user details
    const formattedReviews = reviews.map(review => ({
      id: review.id,
      user_id: review.user_id,
      user_name: review.users?.username || 'Anonymous',
      game_id: review.game_id,
      game_name: review.game_name,
      rating: review.rating,
      content: review.content,
      created_at: review.created_at
    }));

    res.json({
      success: true,
      data: formattedReviews
    });

  } catch (error) {
    console.error('Fetch reviews error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

/**
 * POST /api/reviews
 * Creates or updates a review
 */
app.post('/api/reviews', authenticateToken, async (req, res) => {
  try {
    const { game_id, game_name, rating, content } = req.body;

    if (!game_id || !rating) {
      return res.status(400).json({
        success: false,
        message: 'Game ID and rating are required'
      });
    }

    // Upsert review (one review per game per user)
    const { data: review, error } = await supabase
      .from('reviews')
      .upsert({
        user_id: req.user.userId,
        game_id,
        game_name,
        rating,
        content,
        updated_at: new Date()
      }, {
        onConflict: 'user_id, game_id'
      })
      .select()
      .single();

    if (error) {
      console.error('Submit review error:', error);
      return res.status(500).json({
        success: false,
        message: 'Failed to submit review'
      });
    }

    res.json({
      success: true,
      data: review
    });

  } catch (error) {
    console.error('Submit review error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
});

// ============================================
// HEALTH CHECK
// ============================================

app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    message: 'QuestLog API is running',
    timestamp: new Date().toISOString()
  });
});

// ============================================
// START SERVER
// ============================================

app.listen(PORT, () => {
  console.log(`
╔═══════════════════════════════════════════╗
║     🎮 QUESTLOG API SERVER RUNNING 🎮     ║
╠═══════════════════════════════════════════╣
║  Port: ${PORT}                              ║
║  URL:  http://localhost:${PORT}             ║
╚═══════════════════════════════════════════╝
  `);
});
