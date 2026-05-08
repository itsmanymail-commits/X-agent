# PulseWire Twitter Agent - Quick Start Guide

## 🚀 Deployment Checklist

### Phase 1: Prerequisites (30 minutes)

#### 1.1 X/Twitter Developer Account
- [ ] Apply at [developer.twitter.com](https://developer.twitter.com)
- [ ] Create a new app
- [ ] Generate API Key, API Secret, Access Token, Access Secret
- [ ] Enable OAuth 2.0 for posting
- [ ] Set app permissions to "Read and Write"

#### 1.2 n8n Setup
**Option A: n8n Cloud (Easiest)**
- [ ] Sign up at [n8n.io/cloud](https://n8n.io/cloud)
- [ ] Choose a plan (Starter is fine for testing)

**Option B: Self-Hosted**
- [ ] Install via Docker: `docker run -it --rm -p 5678:5678 n8nio/n8n`
- [ ] Or use Railway/Render for free hosting

#### 1.3 Google Sheets
- [ ] Create workbook using structure in `google_sheets_setup.md`
- [ ] Enable Google Sheets API in Google Cloud Console
- [ ] Create OAuth credentials
- [ ] Share sheet with service account

#### 1.4 API Keys Needed
- [ ] **OpenAI API Key**: [platform.openai.com](https://platform.openai.com)
- [ ] **NewsAPI Key**: [newsapi.org](https://newsapi.org) (free tier available)
- [ ] **YouTube Data API**: [Google Cloud Console](https://console.cloud.google.com)
- [ ] **Slack Webhook** (optional): For notifications

---

### Phase 2: Import Workflows (20 minutes)

1. Open n8n dashboard
2. Click **"Add Workflow"**
3. Click **"Import from File"**
4. Import in this order:
   - `n8n_workflow_category_selection.json`
   - `n8n_workflow_content_aggregation.json`
   - `n8n_workflow_tweet_posting.json`
   - `n8n_workflow_breaking_news.json`
   - `n8n_workflow_engagement_monitor.json`

---

### Phase 3: Configure Credentials (15 minutes)

In n8n, go to **Settings > Credentials** and add:

| Credential | Type | Where Used |
|------------|------|------------|
| X/Twitter OAuth2 | OAuth2 API | Posting tweets |
| Google Sheets OAuth2 | OAuth2 API | Content queue, logging |
| OpenAI API | API Key | Tweet generation, analysis |
| NewsAPI | API Key | News fetching |
| Slack API | API Key | Notifications (optional) |

---

### Phase 4: Update Workflow Variables (10 minutes)

In each workflow, update these placeholders:

**All Workflows:**
- `YOUR_GOOGLE_SHEET_ID` → Your actual Sheet ID
- `YOUR_CREDENTIAL_ID` → Your credential IDs from n8n

**Content Aggregation:**
- `YOUR_NEWSAPI_KEY` → Your NewsAPI key
- `YOUR_YOUTUBE_API_KEY` → Your YouTube API key
- `YOUR_TWITTER_CREDENTIAL` → Your Twitter API credential ID

**Category Selection:**
- `YOUR_WEBHOOK_URL` → Your n8n webhook URL (found in webhook node)

---

### Phase 5: Test & Activate (15 minutes)

1. **Test Category Selection**
   - Open "Category Selection Engine" workflow
   - Click "Execute Workflow"
   - Check Google Sheets "Selections" tab for entry

2. **Test Content Aggregation**
   - Open "Content Aggregation Pipeline"
   - Click "Test Workflow"
   - Send test webhook:
   ```bash
   curl -X POST YOUR_WEBHOOK_URL \
     -H "Content-Type: application/json" \
     -d '{"categoryId":3,"categoryName":"Streamer University/Drama","priority":"high"}'
   ```
   - Check "Content Queue" sheet for entries

3. **Test Tweet Generation**
   - Manually add a row to Content Queue with status="pending"
   - Run "Tweet Generation & Posting" workflow
   - Check if tweet posted to your account

4. **Activate All Workflows**
   - Toggle each workflow to "Active"
   - Verify schedules are running

---

## 📊 Daily Operation

### Automated (No Action Needed)
- Category selection runs every 2 hours
- Content aggregation triggers automatically
- Tweets post every 3 hours
- Engagement monitoring every 15 minutes

### Manual Intervention Required
- **Breaking News Approval**: Check Slack #breaking-news channel
- **Content Review**: Browse Google Sheets "Content Queue" periodically
- **Crisis Response**: Be available for urgent approvals

---

## 🛠️ Troubleshooting

### Issue: Tweets not posting
**Check:**
- X API credentials valid?
- Rate limits not exceeded?
- Tweet under 280 characters?

### Issue: No content in queue
**Check:**
- Category selection running?
- Webhook URLs correct?
- API keys valid and not expired?

### Issue: AI generation failing
**Check:**
- OpenAI API key has credits?
- Using correct model name?
- Prompt not too long?

---

## 📈 Optimization Tips

### Week 1: Baseline
- Let system run without changes
- Monitor all 5 workflows
- Note any errors or gaps

### Week 2: Tuning
- Review engagement rates by category
- Adjust selection weights in code
- Refine AI prompts for better tweets

### Week 3: Scaling
- Add more news sources
- Increase posting frequency if engagement good
- Consider adding image generation

---

## 🔒 Safety Measures

### Content Safety
- All tweets under 280 chars (enforced)
- Breaking news requires approval (except critical)
- AI responses reviewed before posting
- Duplicate detection active

### API Safety
- Rate limiting built into workflows
- Error handling with retries
- Fallback to manual if automation fails
- Daily backup of content queue

### Legal Safety
- "Allegedly" used for unconfirmed claims
- Sources attributed
- Minors not named
- Corrections posted promptly

---

## 🎯 Success Metrics (Week 4 Review)

| Metric | Target | How to Check |
|--------|--------|--------------|
| Follower Growth | 10% weekly | X Analytics |
| Engagement Rate | 5%+ | X Analytics |
| Response Time | <15 min for breaking | Slack logs |
| Accuracy | >95% | Manual review |
| Uptime | >95% | n8n execution logs |

---

## 🆘 Emergency Contacts

- **n8n Support**: [docs.n8n.io](https://docs.n8n.io)
- **X API Status**: [api.twitterstat.us](https://api.twitterstat.us)
- **OpenAI Status**: [status.openai.com](https://status.openai.com)

---

## 📝 Change Log

Track all manual changes here:

| Date | Change | Reason |
|------|--------|--------|
| YYYY-MM-DD | Example: Increased posting frequency | Higher engagement |

---

**Ready to launch? Start with Phase 1 and work through each step!**
