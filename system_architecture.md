# PulseWire System Architecture

## Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         PULSEWIRE TWITTER AGENT                             │
│                    Complete Automation System v1.0                          │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   INPUT LAYER   │────▶│  PROCESSING     │────▶│  OUTPUT LAYER   │
│  (Data Sources) │     │   (n8n Engine)  │     │  (X/Twitter)    │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

---

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              DATA SOURCES                                   │
├─────────────┬─────────────┬─────────────┬─────────────┬─────────────────────┤
│   Reddit    │  X/Twitter  │   NewsAPI   │   YouTube   │   RSS/Webhooks      │
│  (Hot/Top)  │  (Lists)    │  (Articles) │  (Trending) │   (Breaking)        │
└──────┬──────┴──────┬──────┴──────┬──────┴──────┬──────┴──────────┬──────────┘
       │             │             │             │                 │
       └─────────────┴─────────────┴─────────────┴─────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         CONTENT AGGREGATION PIPELINE                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │ Fetch from  │─▶│  Remove     │─▶│  AI Content │─▶│  Add to Content     │ │
│  │ All Sources │  │  Duplicates │  │  Curation   │  │  Queue (Sheets)     │ │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         CATEGORY SELECTION ENGINE                           │
│                                                                             │
│   Every 2 Hours:                                                            │
│   ┌─────────────────────────────────────────────────────────────────────┐   │
│   │  Formula: Score = (Popularity × 0.4) + (Velocity × 0.3) +          │   │
│   │                    (Time × 0.2) + (Engagement × 0.1)               │   │
│   └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐   │
│   │  Calculate  │─▶│   Select    │─▶│   Trigger   │─▶│  Log Selection  │   │
│   │   Scores    │  │ 4-5 Daily   │  │   Fetch     │  │   to Sheets     │   │
│   └─────────────┘  └─────────────┘  └─────────────┘  └─────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         TWEET GENERATION & POSTING                          │
│                                                                             │
│   Every 3 Hours:                                                            │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐   │
│   │  Fetch Next │─▶│  AI Generate│─▶│   Post to   │─▶│  Mark as Posted │   │
│   │  from Queue │  │    Tweet    │  │   X/Twitter │  │   & Notify      │   │
│   └─────────────┘  └─────────────┘  └─────────────┘  └─────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         ENGAGEMENT MONITORING                               │
│                                                                             │
│   Every 15 Minutes:                                                         │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐   │
│   │   Fetch     │─▶│  AI Analyze │─▶│   Post      │─▶│   Log Reply     │   │
│   │  Mentions   │  │  & Draft    │  │   Reply     │  │   to Sheets     │   │
│   └─────────────┘  └─────────────┘  └─────────────┘  └─────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         BREAKING NEWS ALERT                                 │
│                                                                             │
│   Real-time (Webhook):                                                      │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐   │
│   │  Receive    │─▶│   Assess    │─▶│  Auto-Post  │─▶│   or Request    │   │
│   │   Alert     │  │  Priority   │  │  (Critical) │  │   Approval      │   │
│   └─────────────┘  └─────────────┘  └─────────────┘  └─────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Category Selection Matrix

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         15 CONTENT CATEGORIES                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  TIER 1 (90+ Popularity) - MANDATORY DAILY                                  │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │ 1. Streamer University/Drama    98/100  │  Every 2 hours           │   │
│  │ 2. Rapper Legal Tracker         95/100  │  Real-time monitoring    │   │
│  │ 3. Digital Ghetto News          94/100  │  Every 3 hours           │   │
│  │ 4. UK Road Rap & Drill          92/100  │  Every 4 hours           │   │
│  │ 5. Blind Items & Gossips        90/100  │  Daily digest            │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  TIER 2 (80-89 Popularity) - ROTATING                                       │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │ 6. Micro-Drama Reviews          91/100  │  Daily                   │   │
│  │ 7. Regional US Underground      88/100  │  Every 6 hours           │   │
│  │ 8. Gaming Beef                  86/100  │  Every 6 hours           │   │
│  │ 9. Lyrics Meaning (Decoding)    85/100  │  Every 8 hours           │   │
│  │ 10. Celebrity Weird Fashion     84/100  │  Twice daily             │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  TIER 3 (60-79 Popularity) - EXPERIMENTAL                                   │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │ 11. Agentic Lifestyle           89/100  │  Every 8 hours           │   │
│  │ 12. Set-Jetting & Leaks         79/100  │  Daily                   │   │
│  │ 13. Biohacking Scandals         76/100  │  Weekly                  │   │
│  │ 14. Digital Minimalism          72/100  │  Weekly                  │   │
│  │ 15. Glickles & Food Virality    68/100  │  As viral                │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Weekly Rotation Pattern

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         WEEKLY CONTENT SCHEDULE                             │
├──────────┬──────────────────────────────────────────────────────────────────┤
│          │  Categories Selected (4-5 per day)                               │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ MONDAY   │  [T1×3] Streamer, Legal, Digital Ghetto                          │
│          │  [T2×1] Micro-Dramas                                             │
│          │  [T3×1] Agentic Lifestyle                                        │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ TUESDAY  │  [T1×3] Streamer, Legal, Digital Ghetto                          │
│          │  [T2×2] Regional US, Gaming Beef                                 │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ WEDNESDAY│  [T1×2] Streamer, Legal                                          │
│          │  [T2×2] UK Drill, Lyrics Decoding                                │
│          │  [T3×1] Set-Jetting                                              │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ THURSDAY │  [T1×3] Streamer, Legal, Digital Ghetto                          │
│          │  [T2×1] Celebrity Fashion                                        │
│          │  [T3×1] Biohacking                                               │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ FRIDAY   │  [T1×3] Streamer, Legal, Digital Ghetto                          │
│          │  [T2×2] Micro-Dramas, Gaming Beef  (High engagement day)         │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ SATURDAY │  [T1×2] Streamer, Legal                                          │
│          │  [T2×1] Blind Items                                              │
│          │  [T3×1] Digital Minimalism                                       │
├──────────┼──────────────────────────────────────────────────────────────────┤
│ SUNDAY   │  [T1×2] Streamer, Legal                                          │
│          │  [T2×2] UK Drill, Regional US                                    │
└──────────┴──────────────────────────────────────────────────────────────────┘
```

---

## Agent Personality Matrix

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         PULSEWIRE PERSONALITY                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  IDENTITY                                                                   │
│  ├── Name: PulseWire / @PulseWireHQ                                         │
│  ├── Tagline: "Where culture moves faster than the algorithm"               │
│  └── Avatar: [To be designed - suggest urban/digital aesthetic]            │
│                                                                             │
│  VOICE CHARACTERISTICS                                                      │
│  ├── Tone: Sharp, insider-knowledge, slightly irreverent                    │
│  ├── Style: "The friend who knows everything before it breaks"              │
│  ├── Humor: Dry wit, cultural references, meme-literate                     │
│  └── Authority: Confident but not arrogant                                  │
│                                                                             │
│  CONTENT PILLARS                                                            │
│  ├── 🚨 BREAKING: Legal/crime updates (urgent, factual)                     │
│  ├── 🔍 DEEP DIVE: Lyric breakdowns, cultural analysis                      │
│  ├── 🍵 TEA: Blind items, gossip (cautiously framed)                        │
│  ├── 👀 WATCH: Trend predictions, emerging artists                          │
│  └── 😂 MEME: Cultural moments with humor                                   │
│                                                                             │
│  TWEET TEMPLATES                                                            │
│  ├── Breaking: "🚨 BREAKING: [Fact] - [Context] - [Source]"                 │
│  ├── Analysis: "🔍 The bar everyone's missing: \"[Lyric]\" - [Translation]" │
│  ├── Gossip: "🍵 BLIND ITEM: \"[Hint]\" - Clues point to [Guess]"           │
│  └── Review: "📱 REVIEW: [Show] - [Rating]/10 - [Verdict]"                  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## API Integration Map

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         EXTERNAL API INTEGRATIONS                           │
├──────────────────┬──────────────────────────────────────────────────────────┤
│  X/Twitter API   │  Post tweets, fetch mentions, monitor engagement         │
│  (OAuth 2.0)     │  Rate limit: 300 tweets/day, 900 mentions/15min          │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  Reddit API      │  Fetch hot/top posts from target subreddits              │
│  (OAuth 2.0)     │  Rate limit: 60 requests/minute                          │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  NewsAPI         │  Search news articles by keywords                        │
│  (API Key)       │  Rate limit: 100 requests/day (free tier)                │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  YouTube Data    │  Search trending videos, fetch channel uploads           │
│  (API Key)       │  Rate limit: 10,000 units/day                            │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  OpenAI API      │  Generate tweets, analyze sentiment, curate content      │
│  (API Key)       │  Cost: ~$0.002-0.06 per 1K tokens                        │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  Google Sheets   │  Content queue, analytics, logging                       │
│  (OAuth 2.0)     │  Rate limit: 300 requests/60 seconds                     │
├──────────────────┼──────────────────────────────────────────────────────────┤
│  Slack API       │  Notifications, breaking news approval                   │
│  (Webhook/API)   │  Real-time messaging                                     │
└──────────────────┴──────────────────────────────────────────────────────────┘
```

---

## Error Handling & Fallbacks

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         ERROR HANDLING STRATEGY                             │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  WORKFLOW FAILURES                                                          │
│  ├── Retry 3 times with exponential backoff                                 │
│  ├── Log error to Google Sheets "Errors" tab                                │
│  ├── Send Slack alert to #alerts channel                                    │
│  └── Fallback: Queue item for manual review                                 │
│                                                                             │
│  API RATE LIMITS                                                            │
│  ├── Track usage in Google Sheets                                           │
│  ├── Switch to backup API keys if available                                 │
│  ├── Delay and retry after rate limit resets                                │
│  └── Fallback: Skip source, continue with others                            │
│                                                                             │
│  AI GENERATION FAILURES                                                     │
│  ├── Retry with simpler prompt                                              │
│  ├── Use template-based fallback                                            │
│  └── Queue for human review if all else fails                               │
│                                                                             │
│  POSTING FAILURES                                                           │
│  ├── Check character count (must be <280)                                   │
│  ├── Validate no banned content                                             │
│  ├── Retry once after 5 minutes                                             │
│  └── Mark as "failed" in queue for manual retry                             │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Cost Estimation (Monthly)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         ESTIMATED MONTHLY COSTS                             │
├──────────────────┬──────────────┬──────────────────────────────────────────┤
│  Service         │  Cost        │  Notes                                   │
├──────────────────┼──────────────┼──────────────────────────────────────────┤
│  n8n Cloud       │  $20-50      │  Starter plan sufficient                 │
│  OpenAI API      │  $30-80      │  Depends on volume (~500 tweets/month)   │
│  X/Twitter API   │  $0          │  Free tier for basic posting             │
│  NewsAPI         │  $0          │  Free tier (100 req/day)                 │
│  YouTube API     │  $0          │  Free tier                               │
│  Google Sheets   │  $0          │  Free                                    │
│  Slack           │  $0          │  Free tier                               │
├──────────────────┼──────────────┼──────────────────────────────────────────┤
│  TOTAL           │  $50-130/mo  │  Scales with tweet volume                │
└──────────────────┴──────────────┴──────────────────────────────────────────┘
```

---

## Security Checklist

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SECURITY CONSIDERATIONS                             │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  CREDENTIALS                                                                │
│  [ ] Store all API keys in n8n credentials (not in code)                    │
│  [ ] Rotate API keys every 90 days                                          │
│  [ ] Use OAuth 2.0 where available (more secure than API keys)              │
│  [ ] Enable 2FA on all accounts                                             │
│  [ ] Limit credential access in n8n                                        │
│                                                                             │
│  CONTENT SAFETY                                                             │
│  [ ] Review AI-generated content before posting (human gate)                │
│  [ ] Use "allegedly" for unconfirmed claims                                 │
│  [ ] Never post about minors by name                                        │
│  [ ] Have legal review process for sensitive topics                         │
│  [ ] Maintain correction log                                                │
│                                                                             │
│  DATA PRIVACY                                                               │
│  [ ] Don't store PII in Google Sheets                                       │
│  [ ] Anonymize engagement data                                              │
│  [ ] Comply with X/Twitter TOS                                              │
│  [ ] Document data retention policy                                         │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Success Metrics Dashboard

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         KEY PERFORMANCE INDICATORS                          │
├──────────────────┬──────────────┬──────────────────────────────────────────┤
│  Metric          │  Target      │  Measurement Method                      │
├──────────────────┼──────────────┼──────────────────────────────────────────┤
│  Follower Growth │  10%/week    │  X Analytics weekly export               │
│  Engagement Rate │  5%+         │  (Likes+RTs+Replies) / Impressions       │
│  Response Time   │  <15 min     │  Timestamp from breaking → posted        │
│  Content Accuracy│  >95%        │  Manual review sample (weekly)           │
│  System Uptime   │  >95%        │  n8n execution logs                      │
│  Tweet Volume    │  8-12/day    │  Google Sheets count                     │
│  Reply Rate      │  30%+        │  Replies sent / Mentions received        │
└──────────────────┴──────────────┴──────────────────────────────────────────┘
```

---

**This architecture provides a complete, scalable foundation for the PulseWire Twitter agent. All components are modular and can be adjusted independently based on performance data.**
