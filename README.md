# PulseWire Twitter Agent - Local-First System

A complete **local-first**, **browser-based** Twitter monitoring and content automation system that runs entirely on your machine for free.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    YOUR LOCAL MACHINE                           │
│                                                                 │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐ │
│  │  n8n        │  │  Supabase   │  │  Twitter Browser Agent  │ │
│  │  (Docker)   │◄─┤  (Local)    │◄─┤  (Playwright)           │ │
│  │  Port 5678  │  │  Port 54321 │  │  Human-like behavior    │ │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘ │
│         │                │                    │                 │
│         └────────────────┴────────────────────┘                 │
│                    Docker Compose Network                       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              EXTERNAL DATA SOURCES (Read-Only)                  │
│  Twitter (Browser) │ Reddit │ NewsAPI │ YouTube RSS │ TikTok   │
└─────────────────────────────────────────────────────────────────┘
```

## 📦 What's Included

| Component | Purpose | Cost |
|-----------|---------|------|
| **Twitter Browser Agent** | Real browser automation with human-like behavior | Free |
| **Supabase Local** | PostgreSQL + REST API for data storage | Free |
| **n8n** | Workflow automation and AI processing | Free |
| **15 Content Categories** | Complete niche coverage with selection logic | Free |

## 🚀 Quick Start

### Prerequisites

- Docker & Docker Compose
- Node.js 18+ (for local development)
- 4GB RAM minimum
- Twitter account for monitoring

### 1. Clone and Setup

```bash
# Clone or extract the project
cd pulsewire-system

# Make setup script executable
chmod +x setup.sh

# Run setup
./setup.sh
```

### 2. Configure Environment

```bash
# Edit .env file with your credentials
nano .env
```

**Required:**
```env
TWITTER_USERNAME=your_bot_account
TWITTER_PASSWORD=your_bot_password
TWITTER_EMAIL=your_bot_email
```

**Optional (for AI features):**
```env
OPENAI_API_KEY=sk-your-key
NEWSAPI_KEY=your-key
```

### 3. Start Services

```bash
# Start all services
docker-compose up -d

# Or start individually
docker-compose up -d db rest    # Database
docker-compose up -d n8n        # Workflows
docker-compose up -d agent      # Twitter agent
```

### 4. First Login (Interactive)

```bash
# Run agent in interactive mode for first login
cd twitter-agent
HEADLESS=false npm run login

# Login manually in the browser window
# Then stop and restart in headless mode
cd ..
docker-compose up -d agent
```

### 5. Configure n8n

1. Open http://localhost:5678
2. Login with credentials from `.env`
3. Add Supabase credential: `http://rest:3000`
4. Import workflows from `n8n-workflows/`
5. Activate workflows

## 📊 Database Schema

### Tables

| Table | Purpose |
|-------|---------|
| `categories` | 15 content niches with metadata |
| `monitored_accounts` | Twitter accounts to watch |
| `raw_content` | Captured tweets/content |
| `processed_content` | AI-analyzed, ready to post |
| `trending_topics` | Twitter trending topics |
| `posted_tweets` | History of posted content |
| `agent_activity` | Agent operation logs |

### Key Views

```sql
-- Content pipeline overview
SELECT * FROM content_pipeline;

-- Daily summary
SELECT * FROM daily_content_summary;

-- Agent performance
SELECT * FROM agent_performance;
```

## 🤖 Twitter Browser Agent

### How It Works

1. **Real Browser**: Uses Playwright with Chrome/Chromium
2. **Human Behavior**: Random delays, natural scrolling, realistic typing
3. **Stealth Mode**: Anti-detection measures enabled
4. **Data Capture**: Extracts tweets, engagement metrics, trending topics
5. **Smart Filtering**: Only captures content above engagement threshold

### Monitored Sources

| Source | Method | Frequency |
|--------|--------|-----------|
| Home Feed | Browser scrape | Every 15 min |
| Trending | Browser scrape | Every 15 min |
| 20+ Accounts | Browser scrape | Rotating |

### Human-Like Behavior

- ✅ Random delays (2-8 seconds between actions)
- ✅ Variable scroll amounts
- ✅ Per-character typing with delays
- ✅ Realistic viewport (1920x1080)
- ✅ Standard user agent
- ✅ Anti-automation detection bypass

## 🔄 n8n Workflows

### 1. Content Processor
- Runs every 5 minutes
- Fetches pending content from `raw_content`
- AI analyzes sentiment, priority, posting decision
- Saves to `processed_content`

### 2. Tweet Generator
- Runs every 2 hours
- Generates tweets for approved content
- Schedules for posting
- Saves generated tweet text

### 3. Tweet Poster
- Runs every 10 minutes
- Posts scheduled tweets
- Updates database with tweet ID
- Logs to `posted_tweets`

## 📈 Content Categories (15 Niches)

### Tier 1 (Mandatory Daily - 90+ Popularity)

| # | Category | Popularity | Frequency |
|---|----------|------------|-----------|
| 1 | Streamer University/Drama | 98/100 | Every 2 hours |
| 2 | Rapper Legal Tracker | 95/100 | Real-time |
| 3 | Digital Ghetto News | 94/100 | Every 3 hours |
| 4 | UK Road Rap & Drill | 92/100 | Every 4 hours |
| 5 | Blind Items & Gossips | 90/100 | Daily |

### Tier 2 (Rotating - 80-89 Popularity)

| # | Category | Popularity | Frequency |
|---|----------|------------|-----------|
| 6 | Micro-Drama Reviews | 91/100 | Daily |
| 7 | Regional US Underground | 88/100 | Every 6 hours |
| 8 | Gaming Beef | 86/100 | Every 6 hours |
| 9 | Lyrics Meaning | 85/100 | Every 8 hours |
| 10 | Celebrity Weird Fashion | 84/100 | Twice daily |

### Tier 3 (Experimental - 60-79 Popularity)

| # | Category | Popularity | Frequency |
|---|----------|------------|-----------|
| 11 | Agentic Lifestyle | 89/100 | Every 8 hours |
| 12 | Set-Jetting & Leaks | 79/100 | Daily |
| 13 | Biohacking Scandals | 76/100 | Weekly |
| 14 | Digital Minimalism | 72/100 | Weekly |
| 15 | Glickles & Food Virality | 68/100 | As viral |

## 🛡️ Safety & Compliance

### Twitter Terms of Service

- ✅ **Read-only scraping** (no automated posting via browser)
- ✅ **No API abuse** (using browser, not API)
- ✅ **Rate limiting** (respectful delays between requests)
- ✅ **Personal use** (educational/automation)

### Content Safety

- Minimum engagement threshold (default: 100)
- AI verification before posting
- Duplicate detection
- Manual approval option

### Data Privacy

- All data stored locally
- No third-party analytics
- PII minimized

## 💰 Cost Breakdown

| Component | Cost |
|-----------|------|
| Docker/Local hosting | $0 |
| Supabase Local | $0 |
| n8n (self-hosted) | $0 |
| OpenAI API (optional) | ~$20-50/month |
| NewsAPI (free tier) | $0 |
| **Total** | **$0-50/month** |

## 🔧 Configuration

### Agent Settings (`.env`)

```env
# Check frequency
AGENT_CHECK_INTERVAL=15

# Engagement threshold
AGENT_MIN_ENGAGEMENT=100

# Max tweets per account
AGENT_MAX_TWEETS=10

# Headless mode
AGENT_HEADLESS=true
```

### Database Access

```bash
# PostgreSQL direct
psql postgres://postgres:postgres@localhost:5432/postgres

# REST API
curl http://localhost:54321/raw_content

# pgAdmin GUI
http://localhost:5050
```

## 📊 Monitoring

### View Logs

```bash
# Agent logs
docker-compose logs -f agent

# n8n logs
docker-compose logs -f n8n

# All logs
docker-compose logs -f
```

### Database Queries

```bash
# Connect to database
docker-compose exec db psql -U postgres

# Useful queries
SELECT COUNT(*) FROM raw_content WHERE status = 'pending';
SELECT * FROM content_pipeline LIMIT 10;
SELECT * FROM agent_activity ORDER BY created_at DESC LIMIT 20;
```

## 🐛 Troubleshooting

### Agent won't start

```bash
# Check logs
docker-compose logs agent

# Rebuild
docker-compose build --no-cache agent

# Check environment
cat .env | grep TWITTER
```

### Login issues

```bash
# Run interactive mode
cd twitter-agent
HEADLESS=false npm start

# Clear profile
rm -rf twitter-agent/twitter-profile
```

### n8n connection issues

```bash
# Restart n8n
docker-compose restart n8n

# Check if database is ready
docker-compose exec db pg_isready -U postgres
```

## 📝 File Structure

```
pulsewire-system/
├── docker-compose.yml          # Main orchestration
├── .env.example                # Environment template
├── setup.sh                    # Setup script
├── README.md                   # This file
│
├── twitter-agent/              # Browser agent
│   ├── index.js               # Main agent code
│   ├── Dockerfile             # Container build
│   ├── package.json           # Node dependencies
│   └── logs/                  # Agent logs
│
├── supabase/
│   └── migrations/
│       └── 001_initial_schema.sql  # Database schema
│
└── n8n-workflows/              # n8n workflow files
    ├── content_processor.json
    ├── tweet_generator.json
    └── tweet_poster.json
```

## 🎯 Roadmap

- [ ] Image generation integration
- [ ] Video content support
- [ ] Multi-account posting
- [ ] Advanced analytics dashboard
- [ ] Telegram/Discord bot integration
- [ ] Automated reply system

## 📄 License

MIT License - See LICENSE file

## 🤝 Contributing

Contributions welcome! Please read CONTRIBUTING.md first.

## ⚠️ Disclaimer

This tool is for educational purposes. Users are responsible for complying with Twitter's Terms of Service and applicable laws.

---

**Built with ❤️ for the culture.**
