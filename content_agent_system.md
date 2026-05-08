# Twitter Virtual Content Agent - Complete System

## 📋 Category Inventory (15 Total Niches)

### Tier 1: High-Priority Core (Popularity 90+)
| # | Category | Sub-Segment | Popularity | Update Frequency |
|---|----------|-------------|------------|------------------|
| 1 | Urban, Rap & Crime | UK Road Rap & Drill | 92/100 | Every 4 hours |
| 2 | Urban, Rap & Crime | Rapper Legal Tracker | 95/100 | Real-time (webhooks) |
| 3 | Digital Culture | Streamer University/Drama | 98/100 | Every 2 hours |
| 4 | Digital Culture | Digital Ghetto News | 94/100 | Every 3 hours |
| 5 | Fashion & Gossip | Blind Items & Gossips | 90/100 | Daily digest |

### Tier 2: Strong Performers (Popularity 80-89)
| # | Category | Sub-Segment | Popularity | Update Frequency |
|---|----------|-------------|------------|------------------|
| 6 | Urban, Rap & Crime | Regional US Underground | 88/100 | Every 6 hours |
| 7 | Urban, Rap & Crime | Lyrics Meaning (Decoding) | 85/100 | Every 8 hours |
| 8 | Entertainment | Micro-Drama Reviews | 91/100 | Daily |
| 9 | Entertainment | Gaming "Beef" | 86/100 | Every 6 hours |
| 10 | Fashion & Gossip | Celebrity "Weird" Fashion | 84/100 | Twice daily |

### Tier 3: Emerging/Experimental (Popularity 60-79)
| # | Category | Sub-Segment | Popularity | Update Frequency |
|---|----------|-------------|------------|------------------|
| 11 | Entertainment | Set-Jetting & Leaks | 79/100 | Daily |
| 12 | 2026 Trends | Agentic Lifestyle (Tech-Urban) | 89/100 | Every 8 hours |
| 13 | Fashion & Gossip | Biohacking Scandals | 76/100 | Weekly |
| 14 | 2026 Trends | Digital Minimalism Activism | 72/100 | Weekly |
| 15 | 2026 Trends | Glickles & Food Virality | 68/100 | As viral |

---

## 🎯 Category Selection Logic

### Selection Algorithm: "Dynamic Weighted Rotation"

```
SELECTION_FORMULA = (Popularity_Score × 0.4) + 
                    (Trending_Velocity × 0.3) + 
                    (Time_Since_Last_Post × 0.2) + 
                    (Engagement_History × 0.1)
```

### Selection Rules

**Rule 1: Daily Category Count**
- **Weekdays**: Select 4-5 categories per day
- **Weekends**: Select 3-4 categories per day (reduced for lower engagement)
- **Breaking News Override**: Any category can be triggered instantly for major events

**Rule 2: Mandatory Daily Coverage**
These categories MUST be covered every day:
1. Streamer University/Drama (98/100) - Minimum 2 posts/day
2. Rapper Legal Tracker (95/100) - Real-time monitoring
3. Digital Ghetto News (94/100) - Minimum 1 post/day

**Rule 3: Rotation Pattern**
```
Monday:    [Tier1×3] + [Tier2×1] + [Tier3×1]
Tuesday:   [Tier1×3] + [Tier2×2]
Wednesday: [Tier1×2] + [Tier2×2] + [Tier3×1]
Thursday:  [Tier1×3] + [Tier2×1] + [Tier3×1]
Friday:    [Tier1×3] + [Tier2×2] (high engagement day)
Saturday:  [Tier1×2] + [Tier2×1] + [Tier3×1]
Sunday:    [Tier1×2] + [Tier2×2]
```

**Rule 4: Trending Velocity Boost**
If a category's trending velocity increases >50% in 2 hours:
- Automatically add to next posting slot
- Override normal rotation
- Send alert for immediate coverage

**Rule 5: Engagement-Based Adjustment**
After 7 days of data:
- If category engagement >15% above average → Increase frequency by 25%
- If category engagement >25% below average → Decrease frequency by 50%
- If category engagement >40% below average → Pause for 3 days

---

## 🤖 Twitter Virtual Agent Design

### Agent Identity
```yaml
Name: "PulseWire" / "@PulseWireHQ"
Tagline: "Where culture moves faster than the algorithm"
Personality Matrix:
  - Tone: Sharp, insider-knowledge, slightly irreverent
  - Voice: "The friend who knows everything before it breaks"
  - Humor: Dry wit, cultural references, meme-literate
  - Authority: Confident but not arrogant
  - Speed: First to break, last to speculate

Content Pillars:
  1. BREAKING: Legal/crime updates (urgent, factual)
  2. DEEP DIVE: Lyric breakdowns, cultural analysis
  3. TEA: Blind items, gossip (cautiously framed)
  4. WATCH: Trend predictions, emerging artists
  5. MEME: Cultural moments with humor
```

### Tweet Templates by Category

**UK Road Rap & Drill:**
```
🚨 NEW: [Artist] just dropped on [Platform] — 

The bar everyone's missing: "[Lyric snippet]"

Translation: [Slang meaning in context]

This references the [Location] situation from [Date].

Full breakdown 👇
```

**Rapper Legal Tracker:**
```
⚖️ UPDATE: [Rapper Name] court appearance

• Charges: [List]
• Plea: [Status]
• Next hearing: [Date]
• Key development: [Detail]

Sources: [Court docs/legal source]

Thread 🧵
```

**Streamer Drama:**
```
📺 KAI CENAT / ISHOWSPEED / [Streamer]

What happened: [Event summary]

The clip: [Link/context]

Why it matters: [Cultural significance]

Community reaction: [Notable comments]
```

**Digital Ghetto News:**
```
🎥 VIRAL: [Location] — [Brief description]

Footage shows: [What happened]

Context: [Background info]

Status: [Current situation]

⚠️ Viewer discretion advised
```

**Blind Items:**
```
🍵 BLIND ITEM (via [Source]):

"[Blind item text]"

Clues pointing to: [Celebrity guess with reasoning]

Previous similar blinds: [Context]

Your guess? 👇
```

**Micro-Dramas:**
```
📱 REVIEW: [Show Name] on [Platform]

Episodes: [Count]
Runtime: [Duration]
Plot: [Summary]

The twist everyone's talking about: [Spoiler-free hint]

Rating: [X]/10

Worth your 60 seconds? [Verdict]
```

---

## ⚙️ n8n Automation Architecture

### Workflow 1: Category Selection Engine
```
[Schedule Trigger: Every 2 hours]
    ↓
[HTTP Request: Fetch trending data]
    ↓
[Function Node: Calculate selection scores]
    ↓
[Switch Node: Route by time/day]
    ↓
[Set Node: Output selected categories]
    ↓
[Webhook: Trigger content fetch workflows]
```

### Workflow 2: News Aggregation
```
[Webhook: Category selected]
    ↓
[Parallel Execution:
  ├─ Reddit API (r/hiphopheads, r/Fauxmoi, etc.)
  ├─ X/Twitter API (trending, lists)
  ├─ NewsAPI (entertainment news)
  ├─ YouTube API (trending videos)
  └─ Custom RSS feeds]
    ↓
[Merge: Combine all sources]
    ↓
[Filter: Remove duplicates, apply quality threshold]
    ↓
[AI Node: Summarize and categorize]
    ↓
[Google Sheets: Store in content queue]
```

### Workflow 3: Content Generation
```
[Schedule: Posting times]
    ↓
[Google Sheets: Fetch next item from queue]
    ↓
[AI Node: Generate tweet text]
    ↓
[Human Review Gate (optional)]
    ↓
[X API: Post tweet]
    ↓
[Discord/Slack: Notify team]
    ↓
[Google Sheets: Mark as posted]
```

### Workflow 4: Engagement Monitoring
```
[X API: Mentions & replies stream]
    ↓
[Filter: Keywords, sentiment analysis]
    ↓
[AI Node: Generate response suggestions]
    ↓
[Human Review Gate]
    ↓
[X API: Post reply]
    ↓
[Notion/Sheets: Log engagement]
```

### Workflow 5: Breaking News Alert
```
[Webhook: Breaking news source]
    ↓
[Filter: Priority threshold check]
    ↓
[AI Node: Generate breaking tweet]
    ↓
[Notification: Alert admin]
    ↓
[Delay: 2 minutes for approval OR auto-post]
    ↓
[X API: Post immediately]
```

---

## 📊 Scoring System Details

### Popularity Score (Static)
Pre-assigned based on audience demand and traffic potential.

### Trending Velocity (Dynamic)
Calculated from:
- X trending topics API (weight: 40%)
- Google Trends (weight: 30%)
- Reddit upvote velocity (weight: 20%)
- YouTube trending (weight: 10%)

```javascript
// Velocity Calculation
velocity = (current_mentions - mentions_2h_ago) / mentions_2h_ago * 100
```

### Time Since Last Post
```javascript
time_bonus = Math.min(hours_since_last_post * 2, 20)
// Caps at 20 points (10 hours)
```

### Engagement History (7-day rolling)
```javascript
engagement_score = (
  (avg_likes / max_likes) * 40 +
  (avg_retweets / max_retweets) * 30 +
  (avg_replies / max_replies) * 20 +
  (click_rate / max_click_rate) * 10
)
```

---

## 🔧 Implementation Checklist

### Phase 1: Setup (Day 1)
- [ ] Create X Developer account & API keys
- [ ] Set up n8n instance (cloud or self-hosted)
- [ ] Create Google Sheets content database
- [ ] Configure news source APIs

### Phase 2: Core Workflows (Days 2-3)
- [ ] Build category selection engine
- [ ] Build news aggregation workflow
- [ ] Build content generation pipeline
- [ ] Test with manual triggers

### Phase 3: Automation (Days 4-5)
- [ ] Schedule posting workflows
- [ ] Set up engagement monitoring
- [ ] Configure breaking news alerts
- [ ] Add error handling & retries

### Phase 4: Optimization (Week 2+)
- [ ] Monitor engagement metrics
- [ ] Adjust selection weights
- [ ] Refine AI prompts
- [ ] Add new sources as needed

---

## 📈 Success Metrics

**Primary KPIs:**
- Follower growth rate: Target 10% weekly
- Engagement rate: Target 5%+ (likes + RTs / impressions)
- Response time to breaking news: <15 minutes
- Content accuracy: >95% (minimize corrections)

**Secondary KPIs:**
- Click-through rate on links: Target 3%+
- Reply sentiment: >70% positive/neutral
- Share rate: Target 2%+

---

## 🚨 Risk Management

**Legal Risks:**
- Always attribute sources
- Use "allegedly" for unconfirmed claims
- Avoid naming minors
- Have legal review for sensitive content

**Reputation Risks:**
- Fact-check before posting
- Issue corrections promptly
- Avoid speculation on serious matters
- Maintain editorial standards

**Technical Risks:**
- API rate limit monitoring
- Backup posting method (manual)
- Content queue overflow protection
- Error alerting system
