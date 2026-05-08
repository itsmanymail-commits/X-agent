# Google Sheets Setup Guide

## Required Sheets Structure

Create a Google Sheets workbook named "PulseWire Content System" with the following sheets:

---

## Sheet 1: Content Queue
**Purpose**: Main queue for content waiting to be posted

| Column | Name | Description |
|--------|------|-------------|
| A | category_id | Category number (1-15) |
| B | category_name | Human-readable category name |
| C | title | Content title/headline |
| D | source_url | Original source URL |
| E | excerpt | Brief excerpt or summary |
| F | suggested_angle | AI-suggested angle for tweet |
| G | priority | high / medium / low |
| H | status | pending / ready_to_post / posted / rejected |
| I | generated_tweet | AI-generated tweet text |
| J | added_at | Timestamp when added |
| K | generated_at | Timestamp when tweet generated |
| L | tweet_id | X/Twitter tweet ID after posting |
| M | posted_at | Timestamp when posted |
| N | tweet_url | Full URL to posted tweet |

---

## Sheet 2: Selections
**Purpose**: Log of category selections over time

| Column | Name | Description |
|--------|------|-------------|
| A | timestamp | When selection was made |
| B | day_of_week | 0-6 (Sunday-Saturday) |
| C | is_weekend | TRUE/FALSE |
| D | selected_categories | JSON array of selected categories |

---

## Sheet 3: Breaking News Queue
**Purpose**: Breaking news awaiting approval

| Column | Name | Description |
|--------|------|-------------|
| A | received_at | When breaking news received |
| B | priority | critical / high / medium / low |
| C | title | News headline |
| D | content | Full content/details |
| E | source | Source of news |
| F | draft_tweet | AI-generated draft tweet |
| G | status | pending_approval / approved / rejected / posted |
| H | approved_by | Who approved (Slack username) |
| I | posted_at | When posted |

---

## Sheet 4: Replied Tweets
**Purpose**: Track which mentions have been replied to

| Column | Name | Description |
|--------|------|-------------|
| A | tweet_id | Original tweet ID |
| B | original_text | Text of mention |
| C | author | @username who mentioned |
| D | sentiment | positive / negative / neutral / question |
| E | priority | high / medium / low |
| F | response_text | What we replied |
| G | replied_at | Timestamp |
| H | reply_tweet_id | Our reply tweet ID |

---

## Sheet 5: Ignored Mentions
**Purpose**: Track mentions we chose not to reply to

| Column | Name | Description |
|--------|------|-------------|
| A | tweet_id | Original tweet ID |
| B | original_text | Text of mention |
| C | author | @username |
| D | sentiment | AI-determined sentiment |
| E | reason | Why ignored |
| F | ignored_at | Timestamp |

---

## Sheet 6: Analytics
**Purpose**: Track performance metrics

| Column | Name | Description |
|--------|------|-------------|
| A | date | Date of metrics |
| B | category_id | Category number |
| C | category_name | Category name |
| D | tweets_posted | Count |
| E | total_impressions | Sum of impressions |
| F | total_engagements | Likes + RTs + replies |
| G | engagement_rate | Engagements / Impressions |
| H | avg_likes | Average likes per tweet |
| I | avg_retweets | Average RTs per tweet |
| J | avg_replies | Average replies per tweet |
| K | follower_change | Net follower change |

---

## Google Sheets API Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable the Google Sheets API
4. Create OAuth 2.0 credentials
5. Download the credentials JSON
6. In n8n, add Google Sheets credentials using OAuth2
7. Authorize access to your sheets

---

## Sheet IDs

Get your Sheet ID from the URL:
```
https://docs.google.com/spreadsheets/d/SHEET_ID/edit#gid=0
```

Replace `YOUR_GOOGLE_SHEET_ID` in all workflow files with this ID.

---

## Sharing Permissions

Share the sheet with your service account email (found in credentials JSON):
- Viewer: For read-only operations
- Editor: For write operations
