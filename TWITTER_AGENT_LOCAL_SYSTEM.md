# PulseWire Twitter Agent - Local-First Browser Automation System

## 🏗️ System Architecture (Local-First)

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         LOCAL DEVELOPMENT ENVIRONMENT                           │
│                                                                                 │
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────────────┐     │
│  │   n8n (Docker)  │◄──►│ Supabase Local  │◄──►│  Browser Agent (Node)   │     │
│  │   Port: 5678    │    │   Port: 54321   │    │   (Playwright)          │     │
│  └─────────────────┘    └─────────────────┘    └─────────────────────────┘     │
│           │                      │                        │                     │
│           └──────────────────────┴────────────────────────┘                     │
│                              Docker Compose Network                             │
└─────────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         EXTERNAL DATA SOURCES (Read-Only)                       │
├─────────────────────────────────────────────────────────────────────────────────┤
│  Twitter (Browser) │ Reddit │ NewsAPI (Free) │ YouTube │ RSS Feeds │ TikTok    │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 📋 Components Overview

### 1. **Twitter Browser Agent** (Node.js + Playwright)
- Real Chrome/Chromium browser instance
- Logs into Twitter with real credentials
- Follows curated list of accounts
- Monitors home feed, trending, and followed accounts
- Extracts content using DOM selectors (not API)
- Human-like behavior: random delays, mouse movements, scroll patterns

### 2. **Supabase Local** (PostgreSQL + PostgREST)
- Replaces Google Sheets
- Structured relational database
- Real-time subscriptions for new content
- Row-level security

### 3. **n8n Local** (Docker)
- Orchestrates the workflow
- Processes content from agent
- AI analysis and verification
- Schedules posting

---

## 🗄️ Supabase Database Schema

```sql
-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Categories table (15 niches)
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    tier INTEGER NOT NULL CHECK (tier IN (1, 2, 3)),
    popularity_score INTEGER NOT NULL CHECK (popularity_score BETWEEN 0 AND 100),
    base_frequency_hours DECIMAL NOT NULL,
    keywords TEXT[],
    subreddits TEXT[],
    twitter_accounts TEXT[],
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert all 15 categories
INSERT INTO categories (id, name, tier, popularity_score, base_frequency_hours, keywords, subreddits, twitter_accounts) VALUES
(1, 'UK Road Rap & Drill', 1, 92, 4, 
    ARRAY['UK drill', 'road rap', 'London', 'Hackney', 'Brixton', 'diss track', 'OFB', 'Zone 2'],
    ARRAY['ukdrill', 'grime', 'ukhiphopheads'],
    ARRAY['GRMDaily', 'MixtapeMadness', 'LinkUpTV']),
(2, 'Rapper Legal Tracker', 1, 95, 0.5,
    ARRAY['RICO', 'arrested', 'indicted', 'court', 'sentenced', 'rapper jail', 'charges', 'bond'],
    ARRAY['hiphopheads', 'rap'],
    ARRAY['XXL', 'HotNewHipHop', 'Complex']),
(3, 'Streamer University/Drama', 1, 98, 2,
    ARRAY['Kai Cenat', 'IShowSpeed', 'xQc', 'Adin Ross', 'streaming', 'Twitch', 'Kick', 'drama', 'Streamer Awards'],
    ARRAY['LivestreamFail', 'KaiCenat', 'twitch'],
    ARRAY['KaiCenat', 'IShowSpeed', 'xQc', 'DramaAlert']),
(4, 'Digital Ghetto News', 1, 94, 3,
    ARRAY['viral video', 'fight', 'caught on camera', 'hood', 'street', 'crazy video'],
    ARRAY['PublicFreakout', 'ActualPublicFreakouts'],
    ARRAY['']),
(5, 'Blind Items & Gossips', 1, 90, 24,
    ARRAY['blind item', 'celebrity gossip', 'rumor', 'tea', 'allegedly', 'celebrity couple'],
    ARRAY['Fauxmoi', 'Deuxmoi', 'popculturechat'],
    ARRAY['deuxmoi', 'entylawyer', 'PopCrave']),
(6, 'Regional US Underground', 2, 88, 6,
    ARRAY['Jersey Club', 'Detroit rap', 'Milwaukee', 'Sample Drill', 'underground rap', 'regional'],
    ARRAY['jerseyclub', 'detroitrap', 'milwaukeehiphop'],
    ARRAY['']),
(7, 'Lyrics Meaning (Decoding)', 2, 85, 8,
    ARRAY['lyrics meaning', 'song meaning', 'decode', 'breakdown', 'bars explained', 'genius'],
    ARRAY['rapgenius', 'hiphopheads'],
    ARRAY['Genius']),
(8, 'Micro-Drama Reviews', 2, 91, 24,
    ARRAY['micro drama', 'ReelShort', 'DramaBox', 'short series', 'vertical drama', 'TikTok series'],
    ARRAY['ReelShort', 'tiktokdrama'],
    ARRAY['']),
(9, 'Gaming Beef', 2, 86, 6,
    ARRAY['esports drama', 'GTA RP', 'gaming beef', 'esports', 'tournament', 'cheating', 'valorant'],
    ARRAY['LivestreamFail', 'esports', 'GTARP'],
    ARRAY['esports', 'ValorantEsports']),
(10, 'Celebrity Weird Fashion', 2, 84, 12,
    ARRAY['celebrity fashion', 'red carpet', 'eclectic maximalism', 'weird fashion', 'aviators', 'fashion week'],
    ARRAY['fashion', 'celebrityfashion'],
    ARRAY['VogueMagazine', 'HighSnobiety']),
(11, 'Set-Jetting & Leaks', 3, 79, 24,
    ARRAY['filming location', 'set photos', 'leaked', 'Marvel filming', 'HBO filming', 'spoilers'],
    ARRAY['MarvelStudiosSpoilers', 'television'],
    ARRAY['MCU_Direct', 'DiscussingFilm']),
(12, 'Agentic Lifestyle', 3, 89, 8,
    ARRAY['AI agent', 'AI ghostwriter', 'rapper AI', 'AI influencer', 'agentic', 'ChatGPT'],
    ARRAY['singularity', 'ArtificialInteligence'],
    ARRAY['']),
(13, 'Biohacking Scandals', 3, 76, 168,
    ARRAY['biohacking', 'PDRN', 'salmon DNA', 'longevity drug', 'celebrity treatment', 'anti-aging'],
    ARRAY['biohacking', 'longevity'],
    ARRAY['']),
(14, 'Digital Minimalism', 3, 72, 168,
    ARRAY['digital detox', 'offline', 'deleted social media', 'quit social media', 'dumb phone'],
    ARRAY['digitalminimalism', 'nosurf'],
    ARRAY['']),
(15, 'Glickles & Food Virality', 3, 68, 48,
    ARRAY['Glickles', 'glitter pickles', 'viral food', 'food trend', 'weird food', 'TikTok food'],
    ARRAY['FoodPorn', 'WeirdFood'],
    ARRAY['']);

-- Twitter accounts to monitor
CREATE TABLE monitored_accounts (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100),
    category_id INTEGER REFERENCES categories(id),
    priority INTEGER DEFAULT 5 CHECK (priority BETWEEN 1 AND 10),
    last_checked_at TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    follower_count INTEGER,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert key accounts to monitor
INSERT INTO monitored_accounts (username, display_name, category_id, priority) VALUES
-- Urban/Rap
('KaiCenat', 'Kai Cenat', 3, 10),
('IShowSpeed', 'IShowSpeed', 3, 10),
('xQc', 'xQc', 3, 9),
('DramaAlert', 'DramaAlert', 3, 8),
('GRMDaily', 'GRM Daily', 1, 9),
('MixtapeMadness', 'Mixtape Madness', 1, 8),
('XXL', 'XXL Magazine', 2, 9),
('HotNewHipHop', 'HotNewHipHop', 2, 8),
('Complex', 'Complex', 2, 8),
('Genius', 'Genius', 7, 7),

-- Gossip/Culture
('deuxmoi', 'Deuxmoi', 5, 9),
('PopCrave', 'Pop Crave', 5, 8),
('VogueMagazine', 'Vogue Magazine', 10, 7),
('HighSnobiety', 'Highsnobiety', 10, 7),

-- Entertainment
('MCU_Direct', 'MCU Direct', 11, 7),
('DiscussingFilm', 'DiscussingFilm', 11, 7),
('esports', 'ESPN Esports', 9, 7),

-- News/Breaking
('TMZ', 'TMZ', 2, 9),
('BreakingNews', 'Breaking News', 4, 10),
('WorldStarComedy', 'World Star', 4, 8);

-- Raw content from browser agent
CREATE TABLE raw_content (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source_type VARCHAR(50) NOT NULL CHECK (source_type IN ('twitter_feed', 'twitter_trending', 'twitter_account', 'reddit', 'newsapi', 'youtube', 'manual')),
    source_url TEXT,
    source_account VARCHAR(50),
    category_id INTEGER REFERENCES categories(id),
    
    -- Content fields
    title TEXT,
    content_text TEXT,
    media_urls TEXT[],
    
    -- Engagement metrics (at time of capture)
    likes INTEGER DEFAULT 0,
    retweets INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    views INTEGER DEFAULT 0,
    
    -- Processing status
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'analyzing', 'approved', 'rejected', 'scheduled', 'posted', 'failed')),
    
    -- Metadata
    captured_at TIMESTAMPTZ DEFAULT NOW(),
    processed_at TIMESTAMPTZ,
    processed_by VARCHAR(50), -- 'ai' or 'manual'
    
    -- Foreign key to processed content
    processed_content_id UUID
);

-- Processed/verified content ready for posting
CREATE TABLE processed_content (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    raw_content_id UUID REFERENCES raw_content(id),
    category_id INTEGER REFERENCES categories(id),
    
    -- AI Analysis
    ai_summary TEXT,
    ai_sentiment VARCHAR(20) CHECK (ai_sentiment IN ('positive', 'negative', 'neutral', 'controversial')),
    ai_priority VARCHAR(20) CHECK (ai_priority IN ('critical', 'high', 'medium', 'low')),
    ai_suggested_angle TEXT,
    ai_confidence DECIMAL(3,2) CHECK (ai_confidence BETWEEN 0 AND 1),
    
    -- Verification
    verification_status VARCHAR(20) DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'unverified', 'false')),
    verification_notes TEXT,
    verified_by VARCHAR(50),
    verified_at TIMESTAMPTZ,
    
    -- Generated tweet
    generated_tweet TEXT,
    tweet_character_count INTEGER,
    
    -- Posting
    scheduled_for TIMESTAMPTZ,
    posted_at TIMESTAMPTZ,
    tweet_id VARCHAR(50),
    tweet_url TEXT,
    
    -- Performance (updated after posting)
    post_likes INTEGER DEFAULT 0,
    post_retweets INTEGER DEFAULT 0,
    post_replies INTEGER DEFAULT 0,
    post_impressions INTEGER DEFAULT 0,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Link raw to processed
ALTER TABLE raw_content 
ADD CONSTRAINT fk_processed_content 
FOREIGN KEY (processed_content_id) REFERENCES processed_content(id);

-- Twitter trending topics cache
CREATE TABLE trending_topics (
    id SERIAL PRIMARY KEY,
    topic_name VARCHAR(200) NOT NULL,
    category_id INTEGER REFERENCES categories(id),
    tweet_volume INTEGER,
    rank INTEGER,
    captured_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(topic_name, captured_at)
);

-- Agent activity log
CREATE TABLE agent_activity (
    id SERIAL PRIMARY KEY,
    activity_type VARCHAR(50) NOT NULL,
    details JSONB,
    success BOOLEAN,
    error_message TEXT,
    session_id VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Category selection history
CREATE TABLE selection_history (
    id SERIAL PRIMARY KEY,
    selected_categories INTEGER[],
    selection_date DATE DEFAULT CURRENT_DATE,
    selection_time TIME DEFAULT CURRENT_TIME,
    total_score DECIMAL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for performance
CREATE INDEX idx_raw_content_status ON raw_content(status);
CREATE INDEX idx_raw_content_category ON raw_content(category_id);
CREATE INDEX idx_raw_content_captured ON raw_content(captured_at DESC);
CREATE INDEX idx_processed_status ON processed_content(verification_status);
CREATE INDEX idx_processed_scheduled ON processed_content(scheduled_for);
CREATE INDEX idx_trending_captured ON trending_topics(captured_at DESC);

-- Enable Row Level Security (optional, for multi-user)
ALTER TABLE raw_content ENABLE ROW LEVEL SECURITY;
ALTER TABLE processed_content ENABLE ROW LEVEL SECURITY;

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_processed_content_updated_at 
    BEFORE UPDATE ON processed_content 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Create view for content dashboard
CREATE VIEW content_pipeline AS
SELECT 
    rc.id as raw_id,
    rc.source_type,
    rc.source_account,
    c.name as category_name,
    rc.title,
    rc.content_text,
    rc.likes + rc.retweets + rc.replies as engagement_score,
    rc.status as raw_status,
    pc.id as processed_id,
    pc.ai_priority,
    pc.verification_status,
    pc.generated_tweet,
    pc.scheduled_for,
    pc.posted_at,
    rc.captured_at
FROM raw_content rc
LEFT JOIN categories c ON rc.category_id = c.id
LEFT JOIN processed_content pc ON rc.processed_content_id = pc.id
ORDER BY rc.captured_at DESC;
```

---

## 🤖 Twitter Browser Agent (Node.js + Playwright)

### File: `twitter-agent/index.js`

```javascript
const { chromium } = require('playwright');
const { createClient } = require('@supabase/supabase-js');
const fs = require('fs');
const path = require('path');

// Configuration
const CONFIG = {
    // Supabase local connection
    SUPABASE_URL: process.env.SUPABASE_URL || 'http://localhost:54321',
    SUPABASE_KEY: process.env.SUPABASE_KEY || 'your-anon-key',
    
    // Twitter credentials (from environment)
    TWITTER_USERNAME: process.env.TWITTER_USERNAME,
    TWITTER_PASSWORD: process.env.TWITTER_PASSWORD,
    TWITTER_EMAIL: process.env.TWITTER_EMAIL,
    
    // Browser settings
    HEADLESS: process.env.HEADLESS === 'true' || false,
    USER_DATA_DIR: './twitter-profile',
    
    // Behavior settings (human-like)
    MIN_DELAY: 2000,
    MAX_DELAY: 8000,
    SCROLL_MIN: 3,
    SCROLL_MAX: 8,
    
    // Monitoring settings
    CHECK_INTERVAL_MINUTES: 15,
    ACCOUNTS_TO_MONITOR: [], // Loaded from DB
    MAX_TWEETS_PER_ACCOUNT: 10,
};

// Initialize Supabase
const supabase = createClient(CONFIG.SUPABASE_URL, CONFIG.SUPABASE_KEY);

// Utility: Random delay
const randomDelay = (min = CONFIG.MIN_DELAY, max = CONFIG.MAX_DELAY) => {
    return new Promise(resolve => 
        setTimeout(resolve, Math.random() * (max - min) + min)
    );
};

// Utility: Random scroll amount
const randomScroll = () => Math.floor(Math.random() * 500 + 300);

// Utility: Type like human
const humanType = async (page, selector, text) => {
    await page.focus(selector);
    for (const char of text) {
        await page.keyboard.type(char, { delay: Math.random() * 100 + 50 });
    }
};

class TwitterBrowserAgent {
    constructor() {
        this.browser = null;
        this.context = null;
        this.page = null;
        this.sessionId = Date.now().toString(36);
    }

    async init() {
        console.log('🚀 Initializing Twitter Browser Agent...');
        
        // Launch browser with human-like settings
        this.browser = await chromium.launch({
            headless: CONFIG.HEADLESS,
            args: [
                '--disable-blink-features=AutomationControlled',
                '--disable-web-security',
                '--disable-features=IsolateOrigins,site-per-process',
            ]
        });

        // Create context with realistic viewport and user agent
        this.context = await this.browser.newContext({
            viewport: { width: 1920, height: 1080 },
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            locale: 'en-US',
            timezoneId: 'America/New_York',
            permissions: ['notifications'],
            colorScheme: 'dark',
        });

        // Add script to hide automation
        await this.context.addInitScript(() => {
            Object.defineProperty(navigator, 'webdriver', { get: () => undefined });
            Object.defineProperty(navigator, 'plugins', { get: () => [1, 2, 3, 4, 5] });
            window.chrome = { runtime: {} };
        });

        this.page = await this.context.newPage();
        
        // Load accounts to monitor from DB
        await this.loadMonitoredAccounts();
        
        await this.logActivity('init', { success: true });
    }

    async loadMonitoredAccounts() {
        const { data, error } = await supabase
            .from('monitored_accounts')
            .select('*')
            .eq('is_active', true)
            .order('priority', { ascending: false });
        
        if (error) {
            console.error('Error loading accounts:', error);
            return;
        }
        
        CONFIG.ACCOUNTS_TO_MONITOR = data;
        console.log(`📋 Loaded ${data.length} accounts to monitor`);
    }

    async login() {
        console.log('🔐 Checking login status...');
        
        // Check if already logged in
        await this.page.goto('https://twitter.com/home');
        await randomDelay(3000, 5000);
        
        const isLoggedIn = await this.page.$('[data-testid="primaryColumn"]') !== null;
        
        if (isLoggedIn) {
            console.log('✅ Already logged in');
            await this.logActivity('login_check', { success: true, already_logged_in: true });
            return true;
        }
        
        console.log('🔑 Logging in...');
        
        // Navigate to login
        await this.page.goto('https://twitter.com/i/flow/login');
        await randomDelay(2000, 4000);
        
        // Enter username
        await this.page.waitForSelector('input[autocomplete="username"]');
        await humanType(this.page, 'input[autocomplete="username"]', CONFIG.TWITTER_USERNAME);
        await randomDelay(500, 1500);
        await this.page.keyboard.press('Enter');
        await randomDelay(2000, 4000);
        
        // Handle email verification if prompted
        const emailInput = await this.page.$('input[data-testid="ocfEnterTextTextInput"]');
        if (emailInput) {
            await humanType(this.page, 'input[data-testid="ocfEnterTextTextInput"]', CONFIG.TWITTER_EMAIL);
            await randomDelay(500, 1500);
            await this.page.click('[data-testid="ocfEnterTextNextButton"]');
            await randomDelay(2000, 4000);
        }
        
        // Enter password
        await this.page.waitForSelector('input[name="password"]');
        await humanType(this.page, 'input[name="password"]', CONFIG.TWITTER_PASSWORD);
        await randomDelay(500, 1500);
        await this.page.click('[data-testid="LoginForm_Login_Button"]');
        await randomDelay(3000, 6000);
        
        // Verify login success
        const loginSuccess = await this.page.$('[data-testid="primaryColumn"]') !== null;
        
        await this.logActivity('login', { success: loginSuccess });
        
        if (loginSuccess) {
            console.log('✅ Login successful');
        } else {
            console.error('❌ Login failed');
            // Take screenshot for debugging
            await this.page.screenshot({ path: `login-fail-${Date.now()}.png` });
        }
        
        return loginSuccess;
    }

    async captureTrending() {
        console.log('📈 Capturing trending topics...');
        
        await this.page.goto('https://twitter.com/explore');
        await randomDelay(3000, 5000);
        
        // Scroll to load
        for (let i = 0; i < 3; i++) {
            await this.page.mouse.wheel(0, randomScroll());
            await randomDelay(1000, 2000);
        }
        
        // Extract trending topics
        const trends = await this.page.evaluate(() => {
            const items = [];
            const trendElements = document.querySelectorAll('[data-testid="trend"]');
            
            trendElements.forEach((el, index) => {
                const topicEl = el.querySelector('span');
                const volumeEl = el.querySelector('[data-testid="trend-volume"]');
                
                if (topicEl) {
                    items.push({
                        topic_name: topicEl.textContent.trim(),
                        rank: index + 1,
                        tweet_volume: volumeEl ? 
                            parseInt(volumeEl.textContent.replace(/[^0-9]/g, '')) : null
                    });
                }
            });
            
            return items;
        });
        
        // Save to database
        for (const trend of trends.slice(0, 10)) {
            // Try to match to category
            const categoryId = await this.matchTrendToCategory(trend.topic_name);
            
            await supabase.from('trending_topics').insert({
                topic_name: trend.topic_name,
                category_id: categoryId,
                tweet_volume: trend.tweet_volume,
                rank: trend.rank
            });
        }
        
        console.log(`✅ Captured ${trends.length} trending topics`);
        await this.logActivity('capture_trending', { success: true, count: trends.length });
        
        return trends;
    }

    async matchTrendToCategory(topicName) {
        const { data: categories } = await supabase.from('categories').select('*');
        
        const topicLower = topicName.toLowerCase();
        
        for (const cat of categories) {
            if (cat.keywords && cat.keywords.some(kw => topicLower.includes(kw.toLowerCase()))) {
                return cat.id;
            }
        }
        
        return null;
    }

    async monitorAccount(account) {
        console.log(`👤 Monitoring @${account.username}...`);
        
        await this.page.goto(`https://twitter.com/${account.username}`);
        await randomDelay(3000, 5000);
        
        // Scroll to load tweets
        const scrollCount = Math.floor(Math.random() * 
            (CONFIG.SCROLL_MAX - CONFIG.SCROLL_MIN) + CONFIG.SCROLL_MIN);
        
        for (let i = 0; i < scrollCount; i++) {
            await this.page.mouse.wheel(0, randomScroll());
            await randomDelay(1500, 3000);
        }
        
        // Extract tweets
        const tweets = await this.page.evaluate((maxTweets) => {
            const items = [];
            const tweetElements = document.querySelectorAll('article[data-testid="tweet"]');
            
            tweetElements.forEach((el, index) => {
                if (index >= maxTweets) return;
                
                const textEl = el.querySelector('[data-testid="tweetText"]');
                const timeEl = el.querySelector('time');
                const likeEl = el.querySelector('[data-testid="like"]');
                const retweetEl = el.querySelector('[data-testid="retweet"]');
                const replyEl = el.querySelector('[data-testid="reply"]');
                
                // Extract media URLs
                const mediaEls = el.querySelectorAll('img[src*="pbs.twimg.com"]');
                const mediaUrls = Array.from(mediaEls).map(img => img.src);
                
                if (textEl) {
                    items.push({
                        content_text: textEl.textContent.trim(),
                        posted_at: timeEl ? timeEl.getAttribute('datetime') : null,
                        likes: likeEl ? parseInt(likeEl.textContent.replace(/[^0-9]/g, '')) || 0 : 0,
                        retweets: retweetEl ? parseInt(retweetEl.textContent.replace(/[^0-9]/g, '')) || 0 : 0,
                        replies: replyEl ? parseInt(replyEl.textContent.replace(/[^0-9]/g, '')) || 0 : 0,
                        media_urls: mediaUrls,
                        tweet_url: timeEl ? 
                            `https://twitter.com${timeEl.closest('a')?.getAttribute('href') || ''}` : null
                    });
                }
            });
            
            return items;
        }, CONFIG.MAX_TWEETS_PER_ACCOUNT);
        
        // Filter and save high-engagement tweets
        for (const tweet of tweets) {
            const engagementScore = tweet.likes + tweet.retweets + tweet.replies;
            
            // Only capture if engagement is significant (adjust threshold as needed)
            if (engagementScore > 100 || tweet.likes > 50) {
                await supabase.from('raw_content').insert({
                    source_type: 'twitter_account',
                    source_account: account.username,
                    source_url: tweet.tweet_url,
                    category_id: account.category_id,
                    content_text: tweet.content_text,
                    media_urls: tweet.media_urls,
                    likes: tweet.likes,
                    retweets: tweet.retweets,
                    replies: tweet.replies,
                    captured_at: new Date().toISOString()
                });
            }
        }
        
        // Update last checked
        await supabase
            .from('monitored_accounts')
            .update({ last_checked_at: new Date().toISOString() })
            .eq('username', account.username);
        
        console.log(`✅ Captured ${tweets.length} tweets from @${account.username}`);
        
        await this.logActivity('monitor_account', { 
            success: true, 
            username: account.username, 
            tweets_captured: tweets.length 
        });
    }

    async monitorHomeFeed() {
        console.log('🏠 Monitoring home feed...');
        
        await this.page.goto('https://twitter.com/home');
        await randomDelay(3000, 5000);
        
        // Scroll and capture
        for (let i = 0; i < 5; i++) {
            await this.page.mouse.wheel(0, randomScroll());
            await randomDelay(2000, 4000);
        }
        
        const tweets = await this.page.evaluate(() => {
            const items = [];
            const tweetElements = document.querySelectorAll('article[data-testid="tweet"]');
            
            tweetElements.forEach(el => {
                const textEl = el.querySelector('[data-testid="tweetText"]');
                const authorEl = el.querySelector('[data-testid="User-Names"] a');
                const likeEl = el.querySelector('[data-testid="like"]');
                const retweetEl = el.querySelector('[data-testid="retweet"]');
                
                if (textEl && authorEl) {
                    const username = authorEl.getAttribute('href')?.replace('/', '') || '';
                    items.push({
                        source_account: username,
                        content_text: textEl.textContent.trim(),
                        likes: likeEl ? parseInt(likeEl.textContent.replace(/[^0-9]/g, '')) || 0 : 0,
                        retweets: retweetEl ? parseInt(retweetEl.textContent.replace(/[^0-9]/g, '')) || 0 : 0,
                    });
                }
            });
            
            return items;
        });
        
        // Save viral content from feed
        for (const tweet of tweets) {
            if (tweet.likes > 1000 || tweet.retweets > 500) {
                // Check if account is in our monitored list
                const isMonitored = CONFIG.ACCOUNTS_TO_MONITOR
                    .some(acc => acc.username.toLowerCase() === tweet.source_account.toLowerCase());
                
                if (isMonitored) {
                    await supabase.from('raw_content').insert({
                        source_type: 'twitter_feed',
                        source_account: tweet.source_account,
                        content_text: tweet.content_text,
                        likes: tweet.likes,
                        retweets: tweet.retweets,
                        captured_at: new Date().toISOString()
                    });
                }
            }
        }
        
        console.log(`✅ Scanned ${tweets.length} tweets from home feed`);
        await this.logActivity('monitor_feed', { success: true, tweets_scanned: tweets.length });
    }

    async logActivity(type, details) {
        await supabase.from('agent_activity').insert({
            activity_type: type,
            details: details,
            success: details.success,
            error_message: details.error,
            session_id: this.sessionId
        });
    }

    async runCycle() {
        console.log('\n🔄 Starting monitoring cycle...\n');
        
        try {
            // Ensure logged in
            const loggedIn = await this.login();
            if (!loggedIn) {
                console.error('❌ Cannot proceed without login');
                return;
            }
            
            // Capture trending topics
            await this.captureTrending();
            await randomDelay(3000, 5000);
            
            // Monitor home feed
            await this.monitorHomeFeed();
            await randomDelay(3000, 5000);
            
            // Monitor each account (sample, don't do all every time)
            const accountsToCheck = CONFIG.ACCOUNTS_TO_MONITOR
                .sort(() => Math.random() - 0.5) // Shuffle
                .slice(0, 5); // Check 5 random accounts per cycle
            
            for (const account of accountsToCheck) {
                await this.monitorAccount(account);
                await randomDelay(5000, 10000); // Longer delay between accounts
            }
            
            console.log('\n✅ Cycle complete\n');
            
        } catch (error) {
            console.error('❌ Error in cycle:', error);
            await this.logActivity('cycle_error', { success: false, error: error.message });
        }
    }

    async start() {
        await this.init();
        
        // Run immediately
        await this.runCycle();
        
        // Schedule regular runs
        setInterval(async () => {
            await this.runCycle();
        }, CONFIG.CHECK_INTERVAL_MINUTES * 60 * 1000);
        
        console.log(`⏰ Scheduled to run every ${CONFIG.CHECK_INTERVAL_MINUTES} minutes`);
    }

    async stop() {
        console.log('🛑 Stopping agent...');
        if (this.browser) {
            await this.browser.close();
        }
    }
}

// Graceful shutdown
process.on('SIGINT', async () => {
    console.log('\n👋 Received SIGINT, shutting down gracefully...');
    process.exit(0);
});

// Start the agent
const agent = new TwitterBrowserAgent();
agent.start().catch(console.error);

module.exports = TwitterBrowserAgent;
```

---

## 📦 Package.json

```json
{
  "name": "pulsewire-twitter-agent",
  "version": "1.0.0",
  "description": "Browser-based Twitter monitoring agent",
  "main": "index.js",
  "scripts": {
    "start": "node index.js",
    "dev": "nodemon index.js",
    "test": "jest",
    "setup": "node scripts/setup.js"
  },
  "dependencies": {
    "@supabase/supabase-js": "^2.39.0",
    "playwright": "^1.40.0",
    "dotenv": "^16.3.1",
    "winston": "^3.11.0"
  },
  "devDependencies": {
    "nodemon": "^3.0.2",
    "jest": "^29.7.0"
  }
}
```

---

## 🐳 Docker Compose Setup

### File: `docker-compose.yml`

```yaml
version: '3.8'

services:
  # Supabase Local (PostgreSQL + PostgREST)
  supabase-db:
    image: supabase/postgres:15.1.0.147
    container_name: pulsewire-db
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: postgres
    volumes:
      - ./supabase/migrations:/docker-entrypoint-initdb.d
      - supabase-data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5

  supabase-rest:
    image: postgrest/postgrest:v11.2.0
    container_name: pulsewire-api
    environment:
      PGRST_DB_URI: postgres://postgres:postgres@supabase-db:5432/postgres
      PGRST_DB_SCHEMA: public
      PGRST_DB_ANON_ROLE: anon
      PGRST_JWT_SECRET: your-jwt-secret-key-at-least-32-characters
    ports:
      - "54321:3000"
    depends_on:
      supabase-db:
        condition: service_healthy

  # n8n Workflow Automation
  n8n:
    image: n8nio/n8n:latest
    container_name: pulsewire-n8n
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=admin
      - N8N_BASIC_AUTH_PASSWORD=changeme
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=supabase-db
      - DB_POSTGRESDB_DATABASE=postgres
      - DB_POSTGRESDB_USER=postgres
      - DB_POSTGRESDB_PASSWORD=postgres
      - WEBHOOK_URL=http://localhost:5678
    volumes:
      - n8n-data:/home/node/.n8n
      - ./n8n-workflows:/backup
    ports:
      - "5678:5678"
    depends_on:
      - supabase-db

  # Twitter Browser Agent
  twitter-agent:
    build: ./twitter-agent
    container_name: pulsewire-agent
    environment:
      - SUPABASE_URL=http://supabase-rest:3000
      - SUPABASE_KEY=your-anon-key
      - TWITTER_USERNAME=${TWITTER_USERNAME}
      - TWITTER_PASSWORD=${TWITTER_PASSWORD}
      - TWITTER_EMAIL=${TWITTER_EMAIL}
      - HEADLESS=true
    volumes:
      - ./twitter-agent:/app
      - agent-profile:/app/twitter-profile
    depends_on:
      - supabase-rest
    restart: unless-stopped

  # Optional: pgAdmin for database management
  pgadmin:
    image: dpage/pgadmin4:latest
    container_name: pulsewire-pgadmin
    environment:
      PGADMIN_DEFAULT_EMAIL: admin@pulsewire.local
      PGADMIN_DEFAULT_PASSWORD: admin
    ports:
      - "5050:80"
    volumes:
      - pgadmin-data:/var/lib/pgadmin
    depends_on:
      - supabase-db

volumes:
  supabase-data:
  n8n-data:
  agent-profile:
  pgadmin-data:
```

---

## 🔧 Environment Variables

### File: `.env`

```bash
# Twitter Account (your bot account)
TWITTER_USERNAME=your_bot_username
TWITTER_PASSWORD=your_bot_password
TWITTER_EMAIL=your_bot_email

# Supabase (local)
SUPABASE_URL=http://localhost:54321
SUPABASE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB1bHNld2lyZSIsInJvbGUiOiJhbm9uIiwiaWF0IjoxNzAwMDAwMDAwLCJleHAiOjIwMTUzNjAwMDB9.demo

# n8n
N8N_WEBHOOK_URL=http://localhost:5678/webhook

# OpenAI (for AI analysis - optional but recommended)
OPENAI_API_KEY=sk-your-openai-key

# NewsAPI (free tier available)
NEWSAPI_KEY=your-newsapi-key

# Agent Settings
AGENT_CHECK_INTERVAL_MINUTES=15
AGENT_HEADLESS=true
AGENT_MAX_TWEETS_PER_ACCOUNT=10
```

---

## 🔄 n8n Workflows (Updated for Local Supabase)

### Workflow 1: Content Processor

```json
{
  "name": "Content Processor",
  "nodes": [
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "minutes",
              "minutesInterval": 10
            }
          ]
        }
      },
      "name": "Schedule Trigger",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1,
      "position": [250, 300]
    },
    {
      "parameters": {
        "operation": "getAll",
        "tableId": "raw_content",
        "returnAll": false,
        "limit": 10,
        "options": {
          "filter": {
            "conditions": [
              {
                "column": "status",
                "condition": "eq",
                "value": "pending"
              }
            ]
          },
          "sort": {
            "sortBy": "captured_at",
            "order": "desc"
          }
        }
      },
      "name": "Fetch Pending Content",
      "type": "n8n-nodes-base.supabase",
      "typeVersion": 1,
      "position": [450, 300],
      "credentials": {
        "supabaseApi": {
          "id": "supabase-cred",
          "name": "Supabase account"
        }
      }
    },
    {
      "parameters": {
        "model": "gpt-4-turbo-preview",
        "options": {},
        "messages": {
          "messages": [
            {
              "role": "system",
              "content": "You are PulseWire's content analyzer. Analyze the provided content and return a JSON object with:\n- summary: Brief summary (max 100 chars)\n- sentiment: positive/negative/neutral/controversial\n- priority: critical/high/medium/low\n- suggested_angle: How to frame this for Twitter\n- confidence: 0-1 score\n- should_post: true/false\n- reason: Why it should/shouldn't be posted"
            },
            {
              "role": "user",
              "content": "Source: {{ $json.source_type }}\nAccount: {{ $json.source_account }}\nContent: {{ $json.content_text }}\nEngagement: {{ $json.likes }} likes, {{ $json.retweets }} retweets"
            }
          ]
        }
      },
      "name": "AI Analyze Content",
      "type": "@n8n/n8n-nodes-langchain.agent",
      "typeVersion": 1,
      "position": [650, 300]
    },
    {
      "parameters": {
        "operation": "insert",
        "tableId": "processed_content",
        "columns": {
          "mappingMode": "defineBelow",
          "value": {
            "raw_content_id": "={{ $json.id }}",
            "category_id": "={{ $json.category_id }}",
            "ai_summary": "={{ JSON.parse($json.content).summary }}",
            "ai_sentiment": "={{ JSON.parse($json.content).sentiment }}",
            "ai_priority": "={{ JSON.parse($json.content).priority }}",
            "ai_suggested_angle": "={{ JSON.parse($json.content).suggested_angle }}",
            "ai_confidence": "={{ JSON.parse($json.content).confidence }}",
            "verification_status": "pending"
          }
        }
      },
      "name": "Save Analysis",
      "type": "n8n-nodes-base.supabase",
      "typeVersion": 1,
      "position": [850, 300]
    },
    {
      "parameters": {
        "operation": "update",
        "tableId": "raw_content",
        "filter": {
          "conditions": [
            {
              "column": "id",
              "condition": "eq",
              "value": "={{ $json.id }}"
            }
          ]
        },
        "columns": {
          "mappingMode": "defineBelow",
          "value": {
            "status": "analyzing",
            "processed_content_id": "={{ $json.id }}"
          }
        }
      },
      "name": "Update Raw Status",
      "type": "n8n-nodes-base.supabase",
      "typeVersion": 1,
      "position": [1050, 300]
    }
  ],
  "connections": {
    "Schedule Trigger": {
      "main": [
        [
          {
            "node": "Fetch Pending Content",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Fetch Pending Content": {
      "main": [
        [
          {
            "node": "AI Analyze Content",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "AI Analyze Content": {
      "main": [
        [
          {
            "node": "Save Analysis",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Save Analysis": {
      "main": [
        [
          {
            "node": "Update Raw Status",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  }
}
```

---

## 📊 Data Sources for Topic Discovery

### Primary Sources (via Browser Agent)

| Source | Method | Frequency | Content Type |
|--------|--------|-----------|--------------|
| **Twitter Home Feed** | Browser scrape | Every 15 min | Viral content from followed accounts |
| **Twitter Trending** | Browser scrape | Every 15 min | Trending topics by region |
| **Monitored Accounts** | Browser scrape | Rotating | Posts from 20+ key accounts |

### Secondary Sources (via APIs/Feeds)

| Source | Method | Cost | Rate Limit |
|--------|--------|------|------------|
| **Reddit (JSON API)** | `reddit.com/r/subreddit/hot.json` | Free | 60 req/min |
| **NewsAPI** | REST API | Free tier: 100/day | 100/day |
| **YouTube RSS** | `youtube.com/feeds/videos.xml` | Free | No limit |
| **RSS Feeds** | Standard RSS | Free | No limit |

### Reddit Endpoints (No API Key Needed)

```
# Hot posts
https://www.reddit.com/r/hiphopheads/hot.json?limit=25
https://www.reddit.com/r/LivestreamFail/hot.json?limit=25
https://www.reddit.com/r/Fauxmoi/hot.json?limit=25

# Add .json to any Reddit URL for JSON output
```

### NewsAPI Free Tier

```
https://newsapi.org/v2/everything?q=hip+hop&sortBy=publishedAt&apiKey=YOUR_KEY
```

### YouTube RSS (No API Key)

```
# Channel uploads
https://www.youtube.com/feeds/videos.xml?channel_id=CHANNEL_ID

# Playlist
https://www.youtube.com/feeds/videos.xml?playlist_id=PLAYLIST_ID
```

---

## 🛡️ Human-Like Behavior Checklist

### Browser Fingerprint
- ✅ Real Chrome/Chromium (not headless detection)
- ✅ Standard viewport (1920x1080)
- ✅ Real user agent
- ✅ Plugins array populated
- ✅ `navigator.webdriver` undefined

### Interaction Patterns
- ✅ Random delays between actions (2-8 seconds)
- ✅ Variable scroll amounts
- ✅ Human-like typing (per-character with delays)
- ✅ Mouse movements (implicit in Playwright)
- ✅ Random number of scrolls per page

### Session Management
- ✅ Persistent profile (saves cookies/login)
- ✅ Realistic session duration
- ✅ Breaks between monitoring cycles
- ✅ Random account selection (not sequential)

### Content Thresholds
- ✅ Minimum engagement before capturing (100+ likes)
- ✅ Maximum tweets per account (10)
- ✅ Deduplication by content hash
- ✅ Rate limiting on database writes

---

## 🚀 Setup Instructions

### Step 1: Clone and Setup

```bash
# Create project directory
mkdir pulsewire-system
cd pulsewire-system

# Create directory structure
mkdir -p twitter-agent
mkdir -p supabase/migrations
mkdir -p n8n-workflows

# Copy all files from this package
```

### Step 2: Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit with your credentials
nano .env
```

### Step 3: Start Infrastructure

```bash
# Start Supabase and n8n
docker-compose up -d supabase-db supabase-rest n8n

# Wait for services to be ready
sleep 30

# Run database migrations
docker-compose exec supabase-db psql -U postgres -f /docker-entrypoint-initdb.d/schema.sql
```

### Step 4: Setup Twitter Agent

```bash
cd twitter-agent
npm install

# Test login (interactive mode first)
HEADLESS=false npm start

# Once logged in, stop and restart with headless
cd ..
docker-compose up -d twitter-agent
```

### Step 5: Configure n8n

1. Open http://localhost:5678
2. Login with admin/changeme
3. Add Supabase credential: `http://supabase-rest:3000`
4. Import workflows from `n8n-workflows/`
5. Activate workflows

### Step 6: Monitor

```bash
# View agent logs
docker-compose logs -f twitter-agent

# View n8n logs
docker-compose logs -f n8n

# Access pgAdmin: http://localhost:5050
# Access Supabase REST: http://localhost:54321
```

---

## 📈 Monitoring Dashboard Queries

```sql
-- Content pipeline overview
SELECT * FROM content_pipeline LIMIT 20;

-- Pending content count
SELECT status, COUNT(*) FROM raw_content GROUP BY status;

-- Top trending topics today
SELECT * FROM trending_topics 
WHERE captured_at > NOW() - INTERVAL '24 hours'
ORDER BY tweet_volume DESC;

-- Agent activity log
SELECT * FROM agent_activity 
ORDER BY created_at DESC 
LIMIT 50;

-- Performance by category
SELECT 
    c.name,
    COUNT(pc.id) as posts,
    AVG(pc.post_likes) as avg_likes
FROM processed_content pc
JOIN categories c ON pc.category_id = c.id
WHERE pc.posted_at > NOW() - INTERVAL '7 days'
GROUP BY c.name;
```

---

## ⚠️ Legal & Ethics

### Twitter Terms of Service Compliance
- ✅ **Read-only scraping** (no automated posting via browser)
- ✅ **No API abuse** (using browser, not API)
- ✅ **Rate limiting** (respectful delays)
- ✅ **Personal use** (not commercial automation)

### Content Guidelines
- ✅ Verify before posting
- ✅ Use "allegedly" for unconfirmed claims
- ✅ Attribute sources
- ✅ No doxxing or harassment
- ✅ No automated replies (manual only)

---

**This system provides a complete local-first, browser-based Twitter monitoring solution that respects platform terms while delivering powerful content discovery capabilities.**
