#!/usr/bin/env node
/**
 * PulseWire Twitter Browser Agent
 * 
 * A human-like browser automation agent that monitors Twitter content
 * without using the Twitter API. Uses Playwright for browser control
 * and Supabase for data storage.
 */

const { chromium } = require('playwright');
const { createClient } = require('@supabase/supabase-js');
const cron = require('node-cron');
const winston = require('winston');
require('dotenv').config();

// Configure logger
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.combine(
        winston.format.timestamp(),
        winston.format.colorize(),
        winston.format.printf(({ level, message, timestamp }) => {
            return `[${timestamp}] ${level}: ${message}`;
        })
    ),
    transports: [
        new winston.transports.Console(),
        new winston.transports.File({ filename: 'logs/agent.log' })
    ]
});

// Configuration
const CONFIG = {
    // Supabase connection
    SUPABASE_URL: process.env.SUPABASE_URL || 'http://localhost:54321',
    SUPABASE_KEY: process.env.SUPABASE_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB1bHNld2lyZSIsInJvbGUiOiJhbm9uIiwiaWF0IjoxNzAwMDAwMDAwLCJleHAiOjIwMTUzNjAwMDB9.demo',
    
    // Twitter credentials
    TWITTER_USERNAME: process.env.TWITTER_USERNAME,
    TWITTER_PASSWORD: process.env.TWITTER_PASSWORD,
    TWITTER_EMAIL: process.env.TWITTER_EMAIL,
    
    // Browser settings
    HEADLESS: process.env.HEADLESS === 'true',
    USER_DATA_DIR: process.env.USER_DATA_DIR || './twitter-profile',
    
    // Human behavior settings
    MIN_DELAY: parseInt(process.env.MIN_DELAY) || 2000,
    MAX_DELAY: parseInt(process.env.MAX_DELAY) || 8000,
    SCROLL_MIN: parseInt(process.env.SCROLL_MIN) || 3,
    SCROLL_MAX: parseInt(process.env.SCROLL_MAX) || 8,
    
    // Monitoring settings
    CHECK_INTERVAL_MINUTES: parseInt(process.env.CHECK_INTERVAL_MINUTES) || 15,
    MAX_TWEETS_PER_ACCOUNT: parseInt(process.env.MAX_TWEETS_PER_ACCOUNT) || 10,
    MIN_ENGAGEMENT_THRESHOLD: parseInt(process.env.MIN_ENGAGEMENT_THRESHOLD) || 100,
};

// Validate config
if (!CONFIG.TWITTER_USERNAME || !CONFIG.TWITTER_PASSWORD) {
    logger.error('❌ Twitter credentials not configured. Set TWITTER_USERNAME and TWITTER_PASSWORD in .env');
    process.exit(1);
}

// Initialize Supabase
const supabase = createClient(CONFIG.SUPABASE_URL, CONFIG.SUPABASE_KEY);

// Utility functions
const utils = {
    // Random delay between min and max milliseconds
    randomDelay: (min = CONFIG.MIN_DELAY, max = CONFIG.MAX_DELAY) => {
        return new Promise(resolve => 
            setTimeout(resolve, Math.random() * (max - min) + min)
        );
    },

    // Random scroll amount
    randomScroll: () => Math.floor(Math.random() * 500 + 300),

    // Random number of scrolls
    randomScrollCount: () => Math.floor(Math.random() * (CONFIG.SCROLL_MAX - CONFIG.SCROLL_MIN) + CONFIG.SCROLL_MIN),

    // Type like human (per character with random delays)
    humanType: async (page, selector, text) => {
        await page.focus(selector);
        for (const char of text) {
            await page.keyboard.type(char, { delay: Math.random() * 100 + 30 });
        }
    },

    // Generate content hash for deduplication
    contentHash: (text) => {
        return text.toLowerCase()
            .replace(/[^a-z0-9]/g, '')
            .substring(0, 50);
    },

    // Format number from Twitter (handles K, M suffixes)
    parseCount: (text) => {
        if (!text) return 0;
        const clean = text.replace(/,/g, '').trim();
        if (clean.endsWith('K')) return parseFloat(clean) * 1000;
        if (clean.endsWith('M')) return parseFloat(clean) * 1000000;
        return parseInt(clean) || 0;
    }
};

/**
 * Twitter Browser Agent Class
 */
class TwitterBrowserAgent {
    constructor() {
        this.browser = null;
        this.context = null;
        this.page = null;
        this.sessionId = Date.now().toString(36) + Math.random().toString(36).substr(2);
        this.monitoredAccounts = [];
        this.processedHashes = new Set(); // In-memory dedup cache
    }

    /**
     * Initialize browser and context
     */
    async init() {
        logger.info('🚀 Initializing Twitter Browser Agent...');
        logger.info(`Session ID: ${this.sessionId}`);

        try {
            // Launch browser with anti-detection settings
            this.browser = await chromium.launch({
                headless: CONFIG.HEADLESS,
                args: [
                    '--disable-blink-features=AutomationControlled',
                    '--disable-web-security',
                    '--disable-features=IsolateOrigins,site-per-process',
                    '--disable-dev-shm-usage',
                    '--no-sandbox',
                    '--disable-setuid-sandbox',
                ]
            });

            // Create context with realistic settings
            this.context = await this.browser.newContext({
                viewport: { width: 1920, height: 1080 },
                userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                locale: 'en-US',
                timezoneId: 'America/New_York',
                geolocation: { latitude: 40.7128, longitude: -74.0060 }, // NYC
                permissions: ['geolocation'],
                colorScheme: 'dark',
                hasTouch: false,
            });

            // Inject anti-detection script
            await this.context.addInitScript(() => {
                // Override navigator properties
                Object.defineProperty(navigator, 'webdriver', { get: () => undefined });
                Object.defineProperty(navigator, 'plugins', { get: () => [1, 2, 3, 4, 5] });
                Object.defineProperty(navigator, 'languages', { get: () => ['en-US', 'en'] });
                
                // Override chrome object
                window.chrome = { runtime: {} };
                
                // Override permissions
                const originalQuery = window.navigator.permissions.query;
                window.navigator.permissions.query = (parameters) => (
                    parameters.name === 'notifications' 
                        ? Promise.resolve({ state: Notification.permission })
                        : originalQuery(parameters)
                );
            });

            // Create new page
            this.page = await this.context.newPage();
            
            // Set default timeout
            this.page.setDefaultTimeout(30000);
            
            // Load monitored accounts from database
            await this.loadMonitoredAccounts();
            
            // Load recent hashes for deduplication
            await this.loadRecentHashes();
            
            await this.logActivity('init', { success: true, headless: CONFIG.HEADLESS });
            
            logger.info('✅ Agent initialized successfully');
            return true;
            
        } catch (error) {
            logger.error(`❌ Initialization failed: ${error.message}`);
            await this.logActivity('init', { success: false, error: error.message });
            throw error;
        }
    }

    /**
     * Load monitored accounts from Supabase
     */
    async loadMonitoredAccounts() {
        try {
            const { data, error } = await supabase
                .from('monitored_accounts')
                .select('*')
                .eq('is_active', true)
                .order('priority', { ascending: false });
            
            if (error) throw error;
            
            this.monitoredAccounts = data || [];
            logger.info(`📋 Loaded ${this.monitoredAccounts.length} monitored accounts`);
            
        } catch (error) {
            logger.error(`Failed to load accounts: ${error.message}`);
            this.monitoredAccounts = [];
        }
    }

    /**
     * Load recent content hashes for deduplication
     */
    async loadRecentHashes() {
        try {
            const { data, error } = await supabase
                .from('raw_content')
                .select('content_text')
                .gte('captured_at', new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString())
                .limit(1000);
            
            if (error) throw error;
            
            data?.forEach(item => {
                if (item.content_text) {
                    this.processedHashes.add(utils.contentHash(item.content_text));
                }
            });
            
            logger.info(`📦 Loaded ${this.processedHashes.size} recent content hashes`);
            
        } catch (error) {
            logger.error(`Failed to load hashes: ${error.message}`);
        }
    }

    /**
     * Log activity to database
     */
    async logActivity(type, details) {
        try {
            await supabase.from('agent_activity').insert({
                activity_type: type,
                details: details,
                success: details.success ?? true,
                error_message: details.error || null,
                session_id: this.sessionId
            });
        } catch (error) {
            logger.error(`Failed to log activity: ${error.message}`);
        }
    }

    /**
     * Check if logged in, login if needed
     */
    async ensureLoggedIn() {
        logger.info('🔐 Checking login status...');
        
        try {
            // Navigate to home
            await this.page.goto('https://twitter.com/home', { waitUntil: 'networkidle' });
            await utils.randomDelay(3000, 5000);
            
            // Check if we're on the home feed
            const isLoggedIn = await this.page.$('[data-testid="primaryColumn"]') !== null &&
                              await this.page.$('input[placeholder*="Search"]') !== null;
            
            if (isLoggedIn) {
                logger.info('✅ Already logged in');
                return true;
            }
            
            // Need to login
            return await this.login();
            
        } catch (error) {
            logger.error(`Login check failed: ${error.message}`);
            return false;
        }
    }

    /**
     * Perform login
     */
    async login() {
        logger.info('🔑 Logging in to Twitter...');
        
        try {
            // Navigate to login
            await this.page.goto('https://twitter.com/i/flow/login', { waitUntil: 'networkidle' });
            await utils.randomDelay(2000, 4000);
            
            // Enter username
            logger.info('  Entering username...');
            await this.page.waitForSelector('input[autocomplete="username"]', { timeout: 10000 });
            await utils.humanType(this.page, 'input[autocomplete="username"]', CONFIG.TWITTER_USERNAME);
            await utils.randomDelay(500, 1500);
            await this.page.keyboard.press('Enter');
            await utils.randomDelay(2000, 4000);
            
            // Check for unusual activity / email verification
            const emailInput = await this.page.$('input[data-testid="ocfEnterTextTextInput"]');
            if (emailInput) {
                logger.info('  Email verification required...');
                await utils.humanType(this.page, 'input[data-testid="ocfEnterTextTextInput"]', CONFIG.TWITTER_EMAIL);
                await utils.randomDelay(500, 1500);
                await this.page.click('[data-testid="ocfEnterTextNextButton"]');
                await utils.randomDelay(2000, 4000);
            }
            
            // Enter password
            logger.info('  Entering password...');
            await this.page.waitForSelector('input[name="password"]', { timeout: 10000 });
            await utils.humanType(this.page, 'input[name="password"]', CONFIG.TWITTER_PASSWORD);
            await utils.randomDelay(500, 1500);
            await this.page.click('[data-testid="LoginForm_Login_Button"]');
            await utils.randomDelay(3000, 6000);
            
            // Verify login success
            const loginSuccess = await this.page.$('[data-testid="primaryColumn"]') !== null;
            
            await this.logActivity('login', { success: loginSuccess });
            
            if (loginSuccess) {
                logger.info('✅ Login successful');
            } else {
                logger.error('❌ Login failed - unexpected page state');
                await this.page.screenshot({ path: `logs/login-fail-${Date.now()}.png` });
            }
            
            return loginSuccess;
            
        } catch (error) {
            logger.error(`❌ Login error: ${error.message}`);
            await this.logActivity('login', { success: false, error: error.message });
            await this.page.screenshot({ path: `logs/login-error-${Date.now()}.png` });
            return false;
        }
    }

    /**
     * Capture trending topics
     */
    async captureTrending() {
        logger.info('📈 Capturing trending topics...');
        
        try {
            await this.page.goto('https://twitter.com/explore', { waitUntil: 'networkidle' });
            await utils.randomDelay(3000, 5000);
            
            // Scroll to load trends
            for (let i = 0; i < 3; i++) {
                await this.page.mouse.wheel(0, utils.randomScroll());
                await utils.randomDelay(1000, 2000);
            }
            
            // Extract trending topics
            const trends = await this.page.evaluate(() => {
                const items = [];
                const trendElements = document.querySelectorAll('[data-testid="trend"]');
                
                trendElements.forEach((el, index) => {
                    const topicEl = el.querySelector('span');
                    const volumeEl = el.querySelector('[data-testid="trend-volume"]');
                    const categoryEl = el.querySelector('[data-testid="trend-category"]');
                    
                    if (topicEl) {
                        items.push({
                            topic_name: topicEl.textContent.trim(),
                            rank: index + 1,
                            category: categoryEl ? categoryEl.textContent.trim() : null,
                            tweet_volume: volumeEl ? volumeEl.textContent : null
                        });
                    }
                });
                
                return items;
            });
            
            // Save to database
            let savedCount = 0;
            for (const trend of trends.slice(0, 10)) {
                const categoryId = await this.matchTrendToCategory(trend.topic_name);
                
                const { error } = await supabase.from('trending_topics').insert({
                    topic_name: trend.topic_name,
                    category_id: categoryId,
                    tweet_volume: this.parseTweetVolume(trend.tweet_volume),
                    rank: trend.rank
                });
                
                if (!error) savedCount++;
            }
            
            logger.info(`✅ Captured ${savedCount} trending topics`);
            await this.logActivity('capture_trending', { success: true, count: savedCount });
            
            return trends;
            
        } catch (error) {
            logger.error(`Failed to capture trending: ${error.message}`);
            await this.logActivity('capture_trending', { success: false, error: error.message });
            return [];
        }
    }

    /**
     * Parse tweet volume string to number
     */
    parseTweetVolume(volumeText) {
        if (!volumeText) return null;
        const match = volumeText.match(/([0-9.]+)([KMB]?)/i);
        if (!match) return null;
        
        const num = parseFloat(match[1]);
        const suffix = match[2].toUpperCase();
        
        if (suffix === 'K') return Math.floor(num * 1000);
        if (suffix === 'M') return Math.floor(num * 1000000);
        if (suffix === 'B') return Math.floor(num * 1000000000);
        return Math.floor(num);
    }

    /**
     * Match trend to category
     */
    async matchTrendToCategory(topicName) {
        try {
            const { data: categories } = await supabase.from('categories').select('*');
            const topicLower = topicName.toLowerCase();
            
            for (const cat of categories || []) {
                if (cat.keywords && cat.keywords.some(kw => topicLower.includes(kw.toLowerCase()))) {
                    return cat.id;
                }
            }
            
            return null;
        } catch (error) {
            return null;
        }
    }

    /**
     * Monitor a specific account
     */
    async monitorAccount(account) {
        logger.info(`👤 Monitoring @${account.username}...`);
        
        try {
            await this.page.goto(`https://twitter.com/${account.username}`, { waitUntil: 'networkidle' });
            await utils.randomDelay(3000, 5000);
            
            // Scroll to load tweets
            const scrollCount = utils.randomScrollCount();
            for (let i = 0; i < scrollCount; i++) {
                await this.page.mouse.wheel(0, utils.randomScroll());
                await utils.randomDelay(1500, 3000);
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
                    const analyticsEl = el.querySelector('[data-testid="analyticsButton"]');
                    
                    // Extract media
                    const mediaEls = el.querySelectorAll('img[src*="pbs.twimg.com"]');
                    const mediaUrls = Array.from(mediaEls).map(img => img.src);
                    
                    // Extract video
                    const videoEl = el.querySelector('video');
                    const hasVideo = !!videoEl;
                    
                    if (textEl) {
                        // Get tweet URL from time element
                        let tweetUrl = null;
                        if (timeEl) {
                            const linkEl = timeEl.closest('a');
                            if (linkEl) {
                                tweetUrl = 'https://twitter.com' + linkEl.getAttribute('href');
                            }
                        }
                        
                        items.push({
                            content_text: textEl.textContent.trim(),
                            posted_at: timeEl ? timeEl.getAttribute('datetime') : null,
                            likes: likeEl ? likeEl.textContent : '0',
                            retweets: retweetEl ? retweetEl.textContent : '0',
                            replies: replyEl ? replyEl.textContent : '0',
                            views: analyticsEl ? analyticsEl.textContent : '0',
                            media_urls: mediaUrls,
                            has_video: hasVideo,
                            tweet_url: tweetUrl
                        });
                    }
                });
                
                return items;
            }, CONFIG.MAX_TWEETS_PER_ACCOUNT);
            
            // Process and save tweets
            let savedCount = 0;
            for (const tweet of tweets) {
                const likes = utils.parseCount(tweet.likes);
                const retweets = utils.parseCount(tweet.retweets);
                const replies = utils.parseCount(tweet.replies);
                const views = utils.parseCount(tweet.views);
                const engagementScore = likes + retweets + replies;
                
                // Skip if below threshold
                if (engagementScore < CONFIG.MIN_ENGAGEMENT_THRESHOLD) continue;
                
                // Check for duplicates
                const contentHash = utils.contentHash(tweet.content_text);
                if (this.processedHashes.has(contentHash)) continue;
                
                // Save to database
                const { error } = await supabase.from('raw_content').insert({
                    source_type: 'twitter_account',
                    source_account: account.username,
                    source_url: tweet.tweet_url,
                    category_id: account.category_id,
                    content_text: tweet.content_text,
                    media_urls: tweet.media_urls,
                    likes: likes,
                    retweets: retweets,
                    replies: replies,
                    views: views,
                    captured_at: new Date().toISOString()
                });
                
                if (!error) {
                    savedCount++;
                    this.processedHashes.add(contentHash);
                }
            }
            
            // Update last checked
            await supabase
                .from('monitored_accounts')
                .update({ last_checked_at: new Date().toISOString() })
                .eq('username', account.username);
            
            logger.info(`✅ Saved ${savedCount} tweets from @${account.username}`);
            await this.logActivity('monitor_account', { 
                success: true, 
                username: account.username, 
                tweets_captured: savedCount 
            });
            
            return savedCount;
            
        } catch (error) {
            logger.error(`Failed to monitor @${account.username}: ${error.message}`);
            await this.logActivity('monitor_account', { 
                success: false, 
                username: account.username, 
                error: error.message 
            });
            return 0;
        }
    }

    /**
     * Monitor home feed for viral content
     */
    async monitorHomeFeed() {
        logger.info('🏠 Monitoring home feed...');
        
        try {
            await this.page.goto('https://twitter.com/home', { waitUntil: 'networkidle' });
            await utils.randomDelay(3000, 5000);
            
            // Scroll feed
            for (let i = 0; i < 5; i++) {
                await this.page.mouse.wheel(0, utils.randomScroll());
                await utils.randomDelay(2000, 4000);
            }
            
            // Extract tweets
            const tweets = await this.page.evaluate(() => {
                const items = [];
                const tweetElements = document.querySelectorAll('article[data-testid="tweet"]');
                
                tweetElements.forEach(el => {
                    const textEl = el.querySelector('[data-testid="tweetText"]');
                    const authorEl = el.querySelector('[data-testid="User-Names"] a');
                    const likeEl = el.querySelector('[data-testid="like"]');
                    const retweetEl = el.querySelector('[data-testid="retweet"]');
                    
                    if (textEl && authorEl) {
                        const href = authorEl.getAttribute('href') || '';
                        const username = href.replace('/', '').split('/')[0];
                        
                        items.push({
                            source_account: username,
                            content_text: textEl.textContent.trim(),
                            likes: likeEl ? likeEl.textContent : '0',
                            retweets: retweetEl ? retweetEl.textContent : '0'
                        });
                    }
                });
                
                return items;
            });
            
            // Filter for viral content from monitored accounts
            let savedCount = 0;
            for (const tweet of tweets) {
                const likes = utils.parseCount(tweet.likes);
                const retweets = utils.parseCount(tweet.retweets);
                
                // Only capture highly viral content
                if (likes < 1000 && retweets < 500) continue;
                
                // Check if account is monitored
                const isMonitored = this.monitoredAccounts
                    .some(acc => acc.username.toLowerCase() === tweet.source_account.toLowerCase());
                
                if (!isMonitored) continue;
                
                // Check for duplicates
                const contentHash = utils.contentHash(tweet.content_text);
                if (this.processedHashes.has(contentHash)) continue;
                
                // Find category
                const account = this.monitoredAccounts
                    .find(acc => acc.username.toLowerCase() === tweet.source_account.toLowerCase());
                
                // Save
                const { error } = await supabase.from('raw_content').insert({
                    source_type: 'twitter_feed',
                    source_account: tweet.source_account,
                    content_text: tweet.content_text,
                    likes: likes,
                    retweets: retweets,
                    category_id: account?.category_id || null,
                    captured_at: new Date().toISOString()
                });
                
                if (!error) {
                    savedCount++;
                    this.processedHashes.add(contentHash);
                }
            }
            
            logger.info(`✅ Saved ${savedCount} viral tweets from feed`);
            await this.logActivity('monitor_feed', { success: true, tweets_captured: savedCount });
            
            return savedCount;
            
        } catch (error) {
            logger.error(`Failed to monitor feed: ${error.message}`);
            await this.logActivity('monitor_feed', { success: false, error: error.message });
            return 0;
        }
    }

    /**
     * Run a complete monitoring cycle
     */
    async runCycle() {
        logger.info('\n🔄 === Starting monitoring cycle ===\n');
        const startTime = Date.now();
        
        try {
            // Ensure logged in
            const loggedIn = await this.ensureLoggedIn();
            if (!loggedIn) {
                logger.error('❌ Cannot proceed without login');
                return;
            }
            
            // Capture trending topics
            await this.captureTrending();
            await utils.randomDelay(3000, 5000);
            
            // Monitor home feed
            await this.monitorHomeFeed();
            await utils.randomDelay(3000, 5000);
            
            // Monitor accounts (sample, don't do all every time)
            const accountsToCheck = this.monitoredAccounts
                .filter(acc => {
                    // Prioritize accounts not checked recently
                    if (!acc.last_checked_at) return true;
                    const hoursSince = (Date.now() - new Date(acc.last_checked_at)) / (1000 * 60 * 60);
                    return hoursSince > 1; // Skip if checked within 1 hour
                })
                .sort(() => Math.random() - 0.5) // Shuffle
                .slice(0, 5); // Check max 5 accounts per cycle
            
            for (const account of accountsToCheck) {
                await this.monitorAccount(account);
                await utils.randomDelay(5000, 10000);
            }
            
            const duration = ((Date.now() - startTime) / 1000).toFixed(1);
            logger.info(`\n✅ === Cycle complete (${duration}s) ===\n`);
            
        } catch (error) {
            logger.error(`❌ Error in cycle: ${error.message}`);
            await this.logActivity('cycle_error', { success: false, error: error.message });
        }
    }

    /**
     * Start the agent with scheduled runs
     */
    async start() {
        await this.init();
        
        // Run immediately
        await this.runCycle();
        
        // Schedule regular runs
        const cronExpression = `*/${CONFIG.CHECK_INTERVAL_MINUTES} * * * *`;
        logger.info(`⏰ Scheduled to run every ${CONFIG.CHECK_INTERVAL_MINUTES} minutes`);
        
        cron.schedule(cronExpression, async () => {
            await this.runCycle();
        });
        
        // Keep process alive
        setInterval(() => {}, 1000 * 60 * 60);
    }

    /**
     * Stop the agent gracefully
     */
    async stop() {
        logger.info('🛑 Stopping agent...');
        if (this.browser) {
            await this.browser.close();
        }
        process.exit(0);
    }
}

// Graceful shutdown handlers
process.on('SIGINT', async () => {
    logger.info('\n👋 Received SIGINT, shutting down gracefully...');
    process.exit(0);
});

process.on('SIGTERM', async () => {
    logger.info('\n👋 Received SIGTERM, shutting down gracefully...');
    process.exit(0);
});

// Handle uncaught errors
process.on('uncaughtException', (error) => {
    logger.error(`Uncaught exception: ${error.message}`);
    logger.error(error.stack);
});

// Start the agent
const agent = new TwitterBrowserAgent();
agent.start().catch(error => {
    logger.error(`Fatal error: ${error.message}`);
    process.exit(1);
});

module.exports = TwitterBrowserAgent;
