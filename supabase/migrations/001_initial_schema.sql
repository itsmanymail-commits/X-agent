-- =============================================================================
-- PulseWire Twitter Agent - Database Schema
-- =============================================================================
-- This schema creates all tables needed for the Twitter monitoring system
-- Run this in your Supabase/PostgreSQL database
-- =============================================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================================================
-- CATEGORIES TABLE (15 Content Niches)
-- =============================================================================
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    tier INTEGER NOT NULL CHECK (tier IN (1, 2, 3)),
    popularity_score INTEGER NOT NULL CHECK (popularity_score BETWEEN 0 AND 100),
    base_frequency_hours DECIMAL NOT NULL,
    keywords TEXT[] DEFAULT '{}',
    subreddits TEXT[] DEFAULT '{}',
    twitter_accounts TEXT[] DEFAULT '{}',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert all 15 categories with metadata
INSERT INTO categories (id, name, tier, popularity_score, base_frequency_hours, keywords, subreddits, twitter_accounts) VALUES
-- TIER 1: High Priority (90+ Popularity)
(1, 'UK Road Rap & Drill', 1, 92, 4, 
    ARRAY['UK drill', 'road rap', 'London', 'Hackney', 'Brixton', 'diss track', 'OFB', 'Zone 2', ' Harlem Spartans'],
    ARRAY['ukdrill', 'grime', 'ukhiphopheads'],
    ARRAY['GRMDaily', 'MixtapeMadness', 'LinkUpTV', 'PoundzOfficial']),

(2, 'Rapper Legal Tracker', 1, 95, 0.5,
    ARRAY['RICO', 'arrested', 'indicted', 'court', 'sentenced', 'rapper jail', 'charges', 'bond', 'plea', 'trial'],
    ARRAY['hiphopheads', 'rap', 'legaladvice'],
    ARRAY['XXL', 'HotNewHipHop', 'Complex', 'TMZ', 'SayCheeseDGTL']),

(3, 'Streamer University/Drama', 1, 98, 2,
    ARRAY['Kai Cenat', 'IShowSpeed', 'xQc', 'Adin Ross', 'streaming', 'Twitch', 'Kick', 'drama', 'Streamer Awards', 'subathon'],
    ARRAY['LivestreamFail', 'KaiCenat', 'twitch', 'xqcow'],
    ARRAY['KaiCenat', 'IShowSpeed', 'xQc', 'DramaAlert', 'Trainwreckstv']),

(4, 'Digital Ghetto News', 1, 94, 3,
    ARRAY['viral video', 'fight', 'caught on camera', 'hood', 'street', 'crazy video', 'wild', 'insane clip'],
    ARRAY['PublicFreakout', 'ActualPublicFreakouts', 'StreetFights'],
    ARRAY['WorldStarComedy', 'SayCheeseDGTL', 'DailyLoud']),

(5, 'Blind Items & Gossips', 1, 90, 24,
    ARRAY['blind item', 'celebrity gossip', 'rumor', 'tea', 'allegedly', 'celebrity couple', 'breakup', 'dating'],
    ARRAY['Fauxmoi', 'Deuxmoi', 'popculturechat', 'celebgossip'],
    ARRAY['deuxmoi', 'PopCrave', 'entylawyer', 'TheShadeRoom']),

-- TIER 2: Medium Priority (80-89 Popularity)
(6, 'Regional US Underground', 2, 88, 6,
    ARRAY['Jersey Club', 'Detroit rap', 'Milwaukee', 'Sample Drill', 'underground rap', 'regional', 'Philly drill', 'Chicago drill'],
    ARRAY['jerseyclub', 'detroitrap', 'milwaukeehiphop', 'trapmuzik'],
    ARRAY['']),

(7, 'Lyrics Meaning (Decoding)', 2, 85, 8,
    ARRAY['lyrics meaning', 'song meaning', 'decode', 'breakdown', 'bars explained', 'genius', 'annotated', 'diss breakdown'],
    ARRAY['rapgenius', 'hiphopheads'],
    ARRAY['Genius']),

(8, 'Micro-Drama Reviews', 2, 91, 24,
    ARRAY['micro drama', 'ReelShort', 'DramaBox', 'short series', 'vertical drama', 'TikTok series', '60 second drama'],
    ARRAY['ReelShort', 'tiktokdrama', 'shortdrama'],
    ARRAY['']),

(9, 'Gaming Beef', 2, 86, 6,
    ARRAY['esports drama', 'GTA RP', 'gaming beef', 'esports', 'tournament', 'cheating', 'valorant', 'CS2', 'League of Legends'],
    ARRAY['LivestreamFail', 'esports', 'GTARP', 'gaming'],
    ARRAY['esports', 'ValorantEsports', 'CSGO', 'LeagueOfLegends']),

(10, 'Celebrity Weird Fashion', 2, 84, 12,
    ARRAY['celebrity fashion', 'red carpet', 'eclectic maximalism', 'weird fashion', 'aviators', 'fashion week', 'Met Gala'],
    ARRAY['fashion', 'celebrityfashion', 'redcarpet'],
    ARRAY['VogueMagazine', 'HighSnobiety', 'HYPEBEAST']),

-- TIER 3: Experimental (60-79 Popularity)
(11, 'Set-Jetting & Leaks', 3, 79, 24,
    ARRAY['filming location', 'set photos', 'leaked', 'Marvel filming', 'HBO filming', 'spoilers', 'on set'],
    ARRAY['MarvelStudiosSpoilers', 'television', 'DC_Cinematic'],
    ARRAY['MCU_Direct', 'DiscussingFilm', 'Deadline', 'Variety']),

(12, 'Agentic Lifestyle', 3, 89, 8,
    ARRAY['AI agent', 'AI ghostwriter', 'rapper AI', 'AI influencer', 'agentic', 'ChatGPT', 'Claude', 'AI music'],
    ARRAY['singularity', 'ArtificialInteligence', 'ChatGPT', 'ClaudeAI'],
    ARRAY['']),

(13, 'Biohacking Scandals', 3, 76, 168,
    ARRAY['biohacking', 'PDRN', 'salmon DNA', 'longevity drug', 'celebrity treatment', 'anti-aging', 'TRT', 'peptides'],
    ARRAY['biohacking', 'longevity', 'supplements'],
    ARRAY['']),

(14, 'Digital Minimalism', 3, 72, 168,
    ARRAY['digital detox', 'offline', 'deleted social media', 'quit social media', 'dumb phone', 'flip phone'],
    ARRAY['digitalminimalism', 'nosurf', 'simpleliving'],
    ARRAY['']),

(15, 'Glickles & Food Virality', 3, 68, 48,
    ARRAY['Glickles', 'glitter pickles', 'viral food', 'food trend', 'weird food', 'TikTok food', 'mukbang'],
    ARRAY['FoodPorn', 'WeirdFood', 'mukbang'],
    ARRAY['']);

-- =============================================================================
-- MONITORED ACCOUNTS TABLE
-- =============================================================================
CREATE TABLE monitored_accounts (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100),
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
    priority INTEGER DEFAULT 5 CHECK (priority BETWEEN 1 AND 10),
    last_checked_at TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    follower_count INTEGER,
    following_count INTEGER,
    tweet_count INTEGER,
    verified BOOLEAN DEFAULT false,
    bio TEXT,
    profile_image_url TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert key accounts to monitor
INSERT INTO monitored_accounts (username, display_name, category_id, priority) VALUES
-- Streamers (Priority 9-10)
('KaiCenat', 'Kai Cenat', 3, 10),
('IShowSpeed', 'IShowSpeed', 3, 10),
('xQc', 'xQc', 3, 9),
('DramaAlert', 'DramaAlert', 3, 8),
('Trainwreckstv', 'Trainwrecks', 3, 7),
('HasanAbi', 'HasanAbi', 3, 7),

-- UK Rap/Drill (Priority 8-9)
('GRMDaily', 'GRM Daily', 1, 9),
('MixtapeMadness', 'Mixtape Madness', 1, 8),
('LinkUpTV', 'Link Up TV', 1, 8),
('PoundzOfficial', 'Poundz', 1, 7),

-- Hip-Hop News (Priority 8-9)
('XXL', 'XXL Magazine', 2, 9),
('HotNewHipHop', 'HotNewHipHop', 2, 8),
('Complex', 'Complex', 2, 8),
('SayCheeseDGTL', 'Say Cheese!', 2, 8),
('DailyLoud', 'Daily Loud', 2, 7),

-- Gossip/Culture (Priority 7-9)
('deuxmoi', 'Deuxmoi', 5, 9),
('PopCrave', 'Pop Crave', 5, 8),
('TheShadeRoom', 'The Shade Room', 5, 8),
('entylawyer', 'Enty Lawyer', 5, 7),

-- Fashion (Priority 7)
('VogueMagazine', 'Vogue Magazine', 10, 7),
('HighSnobiety', 'Highsnobiety', 10, 7),
('HYPEBEAST', 'HYPEBEAST', 10, 7),

-- Entertainment News (Priority 7-8)
('MCU_Direct', 'MCU Direct', 11, 7),
('DiscussingFilm', 'DiscussingFilm', 11, 7),
('Deadline', 'Deadline', 11, 7),
('Variety', 'Variety', 11, 7),

-- Viral/Gossip (Priority 8)
('TMZ', 'TMZ', 2, 9),
('WorldStarComedy', 'World Star', 4, 8),
('BreakingNews', 'Breaking News', 4, 9),

-- Gaming (Priority 7)
('esports', 'ESPN Esports', 9, 7),
('ValorantEsports', 'VALORANT Esports', 9, 7),
('CSGO', 'Counter-Strike', 9, 7),

-- Lyrics/Analysis (Priority 7)
('Genius', 'Genius', 7, 7);

-- =============================================================================
-- RAW CONTENT TABLE (Captured from browser agent)
-- =============================================================================
CREATE TABLE raw_content (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Source information
    source_type VARCHAR(50) NOT NULL CHECK (source_type IN ('twitter_feed', 'twitter_trending', 'twitter_account', 'reddit', 'newsapi', 'youtube', 'rss', 'manual')),
    source_url TEXT,
    source_account VARCHAR(50),
    source_id VARCHAR(100), -- Original ID from source (tweet ID, Reddit post ID, etc.)
    
    -- Category assignment
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
    
    -- Content fields
    title TEXT,
    content_text TEXT,
    media_urls TEXT[] DEFAULT '{}',
    has_video BOOLEAN DEFAULT false,
    
    -- Engagement metrics (at time of capture)
    likes INTEGER DEFAULT 0,
    retweets INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    views INTEGER DEFAULT 0,
    engagement_score INTEGER GENERATED ALWAYS AS (likes + retweets + replies) STORED,
    
    -- Processing status
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'analyzing', 'approved', 'rejected', 'scheduled', 'posted', 'failed')),
    
    -- Metadata
    captured_at TIMESTAMPTZ DEFAULT NOW(),
    posted_at TIMESTAMPTZ, -- Original post time from source
    processed_at TIMESTAMPTZ,
    processed_by VARCHAR(50), -- 'ai', 'manual', 'system'
    
    -- Deduplication
    content_hash VARCHAR(100) GENERATED ALWAYS AS (LOWER(REGEXP_REPLACE(LEFT(content_text, 100), '[^a-zA-Z0-9]', '', 'g'))) STORED,
    
    -- Foreign key to processed content
    processed_content_id UUID,
    
    -- Unique constraint to prevent duplicates
    UNIQUE(content_hash, source_account)
);

-- =============================================================================
-- PROCESSED CONTENT TABLE (AI-analyzed, ready for posting)
-- =============================================================================
CREATE TABLE processed_content (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    raw_content_id UUID REFERENCES raw_content(id) ON DELETE CASCADE,
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
    
    -- AI Analysis
    ai_summary TEXT,
    ai_sentiment VARCHAR(20) CHECK (ai_sentiment IN ('positive', 'negative', 'neutral', 'controversial')),
    ai_priority VARCHAR(20) CHECK (ai_priority IN ('critical', 'high', 'medium', 'low')),
    ai_suggested_angle TEXT,
    ai_confidence DECIMAL(3,2) CHECK (ai_confidence BETWEEN 0 AND 1),
    ai_should_post BOOLEAN,
    ai_reasoning TEXT,
    
    -- Verification
    verification_status VARCHAR(20) DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'unverified', 'false', 'needs_review')),
    verification_notes TEXT,
    verified_by VARCHAR(50),
    verified_at TIMESTAMPTZ,
    
    -- Generated tweet
    generated_tweet TEXT,
    tweet_character_count INTEGER,
    
    -- Posting schedule
    scheduled_for TIMESTAMPTZ,
    
    -- Posted content
    posted_at TIMESTAMPTZ,
    tweet_id VARCHAR(50),
    tweet_url TEXT,
    
    -- Performance metrics (updated after posting)
    post_likes INTEGER DEFAULT 0,
    post_retweets INTEGER DEFAULT 0,
    post_replies INTEGER DEFAULT 0,
    post_impressions INTEGER DEFAULT 0,
    post_engagement_rate DECIMAL(5,4),
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Link raw to processed
ALTER TABLE raw_content 
ADD CONSTRAINT fk_processed_content 
FOREIGN KEY (processed_content_id) REFERENCES processed_content(id) ON DELETE SET NULL;

-- =============================================================================
-- TRENDING TOPICS TABLE
-- =============================================================================
CREATE TABLE trending_topics (
    id SERIAL PRIMARY KEY,
    topic_name VARCHAR(200) NOT NULL,
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
    tweet_volume INTEGER,
    rank INTEGER,
    location VARCHAR(50) DEFAULT 'worldwide',
    captured_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(topic_name, captured_at)
);

-- =============================================================================
-- AGENT ACTIVITY LOG
-- =============================================================================
CREATE TABLE agent_activity (
    id SERIAL PRIMARY KEY,
    activity_type VARCHAR(50) NOT NULL,
    details JSONB DEFAULT '{}',
    success BOOLEAN DEFAULT true,
    error_message TEXT,
    session_id VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- SELECTION HISTORY TABLE
-- =============================================================================
CREATE TABLE selection_history (
    id SERIAL PRIMARY KEY,
    selected_categories INTEGER[] NOT NULL,
    selection_date DATE DEFAULT CURRENT_DATE,
    selection_time TIME DEFAULT CURRENT_TIME,
    total_score DECIMAL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- POSTED TWEETS TABLE (For tracking what we've posted)
-- =============================================================================
CREATE TABLE posted_tweets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    processed_content_id UUID REFERENCES processed_content(id) ON DELETE SET NULL,
    tweet_id VARCHAR(50) UNIQUE NOT NULL,
    tweet_text TEXT NOT NULL,
    tweet_url TEXT,
    posted_at TIMESTAMPTZ DEFAULT NOW(),
    
    -- Performance (updated periodically)
    likes INTEGER DEFAULT 0,
    retweets INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    impressions INTEGER DEFAULT 0,
    
    -- Metadata
    category_id INTEGER REFERENCES categories(id),
    source_type VARCHAR(50),
    last_updated TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR PERFORMANCE
-- =============================================================================
CREATE INDEX idx_raw_content_status ON raw_content(status);
CREATE INDEX idx_raw_content_category ON raw_content(category_id);
CREATE INDEX idx_raw_content_captured ON raw_content(captured_at DESC);
CREATE INDEX idx_raw_content_hash ON raw_content(content_hash);
CREATE INDEX idx_raw_content_source ON raw_content(source_account, captured_at DESC);

CREATE INDEX idx_processed_status ON processed_content(verification_status);
CREATE INDEX idx_processed_scheduled ON processed_content(scheduled_for);
CREATE INDEX idx_processed_posted ON processed_content(posted_at);
CREATE INDEX idx_processed_category ON processed_content(category_id);

CREATE INDEX idx_trending_captured ON trending_topics(captured_at DESC);
CREATE INDEX idx_trending_topic ON trending_topics(topic_name);

CREATE INDEX idx_agent_activity_session ON agent_activity(session_id);
CREATE INDEX idx_agent_activity_type ON agent_activity(activity_type, created_at DESC);
CREATE INDEX idx_agent_activity_time ON agent_activity(created_at DESC);

CREATE INDEX idx_monitored_accounts_active ON monitored_accounts(is_active, priority DESC);
CREATE INDEX idx_monitored_accounts_category ON monitored_accounts(category_id);

CREATE INDEX idx_posted_tweets_time ON posted_tweets(posted_at DESC);

-- =============================================================================
-- VIEWS FOR COMMON QUERIES
-- =============================================================================

-- Content pipeline overview
CREATE VIEW content_pipeline AS
SELECT 
    rc.id as raw_id,
    rc.source_type,
    rc.source_account,
    c.name as category_name,
    rc.title,
    LEFT(rc.content_text, 200) as content_preview,
    rc.engagement_score,
    rc.likes,
    rc.retweets,
    rc.status as raw_status,
    pc.id as processed_id,
    pc.ai_priority,
    pc.ai_sentiment,
    pc.verification_status,
    LEFT(pc.generated_tweet, 100) as tweet_preview,
    pc.scheduled_for,
    pc.posted_at,
    rc.captured_at
FROM raw_content rc
LEFT JOIN categories c ON rc.category_id = c.id
LEFT JOIN processed_content pc ON rc.processed_content_id = pc.id
ORDER BY rc.captured_at DESC;

-- Daily content summary
CREATE VIEW daily_content_summary AS
SELECT 
    DATE(captured_at) as date,
    source_type,
    category_id,
    COUNT(*) as total_captured,
    SUM(CASE WHEN status = 'posted' THEN 1 ELSE 0 END) as posted,
    SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END) as rejected,
    AVG(engagement_score) as avg_engagement
FROM raw_content
GROUP BY DATE(captured_at), source_type, category_id
ORDER BY date DESC;

-- Agent performance metrics
CREATE VIEW agent_performance AS
SELECT 
    DATE(created_at) as date,
    activity_type,
    COUNT(*) as count,
    SUM(CASE WHEN success THEN 1 ELSE 0 END) as successful,
    SUM(CASE WHEN NOT success THEN 1 ELSE 0 END) as failed
FROM agent_activity
GROUP BY DATE(created_at), activity_type
ORDER BY date DESC;

-- =============================================================================
-- FUNCTIONS AND TRIGGERS
-- =============================================================================

-- Update timestamp trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply update trigger to tables
CREATE TRIGGER update_categories_updated_at 
    BEFORE UPDATE ON categories 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_monitored_accounts_updated_at 
    BEFORE UPDATE ON monitored_accounts 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_processed_content_updated_at 
    BEFORE UPDATE ON processed_content 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_posted_tweets_updated_at 
    BEFORE UPDATE ON posted_tweets 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Function to calculate engagement rate
CREATE OR REPLACE FUNCTION calculate_engagement_rate(
    likes INTEGER,
    retweets INTEGER,
    replies INTEGER,
    impressions INTEGER
) RETURNS DECIMAL AS $$
BEGIN
    IF impressions = 0 OR impressions IS NULL THEN
        RETURN 0;
    END IF;
    RETURN ROUND((likes + retweets + replies)::DECIMAL / impressions, 4);
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- ROW LEVEL SECURITY (Optional - for multi-user setups)
-- =============================================================================
-- Uncomment to enable RLS
-- ALTER TABLE raw_content ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE processed_content ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE posted_tweets ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- INITIAL DATA VERIFICATION
-- =============================================================================
SELECT 'Categories created: ' || COUNT(*) FROM categories;
SELECT 'Monitored accounts created: ' || COUNT(*) FROM monitored_accounts;
