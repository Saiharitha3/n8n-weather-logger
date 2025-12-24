# n8n Daily Weather Logger Workflow

A complete daily automation workflow built with n8n that fetches weather data, detects alerts, saves to Supabase, and sends email notifications.

## Features

- ✅ Scheduled daily weather data retrieval (Cron trigger)
- ✅ Multi-city support (configurable cities with lat/lon)
- ✅ Weather alert detection (precipitation, heat, frost)
- ✅ Comprehensive weather metrics (temperature, humidity, wind, visibility, pressure, etc.)
- ✅ Automatic data storage to Supabase
- ✅ HTML email digest with weather summaries

## Prerequisites

1. **n8n Account**: Sign up for free at [https://n8n.io/](https://n8n.io/)
2. **OpenWeatherMap API Key**: Get your free API key from [https://openweathermap.org/api](https://openweathermap.org/api)
3. **Supabase Account**: Create a free account at [https://supabase.com](https://supabase.com)
4. **Email Account**: SMTP credentials for sending emails (Gmail, SendGrid, etc.)

## Setup Instructions

### 1. Supabase Setup

#### Create the Database Table

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Run the SQL script from `supabase_schema.sql` to create the `weather_logs` table

The schema includes:
- Core weather fields (city, temperature, condition, humidity, wind_speed)
- Alert types (precipitation, heat, frost, none)
- Timestamps (run_at, run_at_local, timezone)
- Extended metrics (JSONB field for extra data)
- Raw API response storage

#### Get Your Supabase Credentials

1. Go to **Settings** → **API**
2. Copy your **Project URL** (e.g., `https://xxxxx.supabase.co`)
3. Copy your **anon/public key** (starts with `eyJ...` or `sb_publishable_...`)

### 2. OpenWeatherMap API Setup

1. Sign up at [OpenWeatherMap](https://openweathermap.org/api)
2. Navigate to **API keys** section
3. Copy your API key (or generate a new one)
4. Note: Free tier allows 60 calls/minute and 1,000,000 calls/month

### 3. Email Configuration

Configure SMTP credentials in n8n:

1. In n8n, go to **Credentials** → **Add Credential**
2. Select **SMTP**
3. Enter your SMTP settings:
   - **SMTP Host**: `smtp.gmail.com` (for Gmail) or your provider's SMTP server
   - **SMTP Port**: `587` (or `465` for SSL)
   - **User**: Your email address
   - **Password**: Your email password or app-specific password
   - **Enable SSL/TLS**: Check if using port 587

**For Gmail:**
- Use an [App Password](https://support.google.com/accounts/answer/185833) instead of your regular password
- Enable 2-factor authentication first

### 4. Import and Configure the Workflow

#### Import the Workflow

1. In n8n, click **Workflows** → **Import from File**
2. Select `workflow.json`
3. The workflow will be imported with placeholder values

#### Configure the Workflow

**Step 1: Update OpenWeatherMap API Key**

1. Click on the **Get Weather** node
2. In the query parameters, find the `appid` parameter
3. Replace `YOUR_OPENWEATHER_API_KEY` with your actual API key
4. Update the `url` field to remove any hardcoded API key if present:
   - Should be: `https://api.openweathermap.org/data/2.5/weather`
   - The `appid` is passed as a query parameter

**Step 2: Update Supabase Configuration**

1. Click on the **Save to Supabase** node
2. Update the URL:
   - Replace `YOUR_SUPABASE_URL` with your Supabase project reference (e.g., `xxxxx.supabase.co`)
   - The full URL should be: `https://xxxxx.supabase.co/rest/v1/weather_logs`
3. Update the headers:
   - Replace both instances of `YOUR_SUPABASE_ANON_KEY` with your Supabase anon key
   - For the `Authorization` header, the format `Bearer YOUR_SUPABASE_ANON_KEY` is already set

**Step 3: Configure Email Settings**

1. Click on the **Send Email (Digest)** node
2. Update `fromEmail`: Replace `your-email@example.com` with your email address
3. Configure SMTP credentials:
   - Click on the credentials dropdown
   - Select or create your SMTP credential (configured in step 3 above)
4. The `toEmail` is dynamically set from the config node

**Step 4: Configure Cities and Settings**

1. Click on the **Config (Cities + TZ)** node
2. Update the following values:
   - `recipient_email`: Your email address for receiving weather reports
   - `timezone`: Your timezone (e.g., `America/Phoenix`, `Europe/London`)
   - `cities`: JSON array of cities with coordinates:
     ```json
     [
       {"city":"Flagstaff","lat":35.1981,"lon":-111.6513},
       {"city":"Phoenix","lat":33.4484,"lon":-112.0740}
     ]
     ```
   - `units`: `metric` (for Celsius) or `imperial` (for Fahrenheit)
   - `temperature_unit`: `C` or `F`

**Step 5: Configure Schedule (Optional)**

1. Click on the **Schedule Trigger1** node
2. The default cron expression is `0 0 8 * * *` (runs daily at 8:00 AM)
3. To change the schedule, update the cron expression:
   - Format: `second minute hour day month day-of-week`
   - Example: `0 0 8 * * *` = 8:00 AM daily
   - Example: `0 0 9 * * *` = 9:00 AM daily
   - Example: `0 0 12 * * 1-5` = 12:00 PM on weekdays

### 5. Test the Workflow

1. Click **Execute Workflow** (play button) to test manually
2. Check each node's output to verify data flow
3. Verify:
   - Weather data is fetched correctly
   - Data is formatted properly
   - Supabase insert succeeds (check Supabase table)
   - Email is sent successfully

### 6. Activate the Workflow

1. Toggle the **Active** switch at the top right of the workflow
2. The workflow will now run automatically based on the schedule

## Workflow Structure

```
Schedule Trigger1
    ↓
Config (Cities + TZ)
    ↓
Expand Cities to Items
    ↓
Get Weather (OpenWeatherMap API)
    ↓
Format + Alerts + Metrics
    ├──→ Build Email Digest → Send Email (Digest)
    └──→ Save to Supabase
```

### Node Descriptions

1. **Schedule Trigger1**: Cron trigger for daily execution
2. **Config (Cities + TZ)**: Centralized configuration (cities, timezone, email)
3. **Expand Cities to Items**: Splits city array into individual items for processing
4. **Get Weather**: Fetches weather data from OpenWeatherMap API
5. **Format + Alerts + Metrics**: 
   - Parses weather data
   - Detects alerts (precipitation, heat, frost)
   - Calculates additional metrics (visibility, pressure, sunrise/sunset)
   - Formats HTML summary
6. **Build Email Digest**: Aggregates all city weather reports into a single email
7. **Send Email (Digest)**: Sends the HTML email via SMTP
   - Note: When multiple cities are configured, the workflow sends a single consolidated email containing weather summaries for all cities.
8. **Save to Supabase**: Stores weather log to Supabase database

## Alert Detection Rules

The workflow automatically detects weather alerts:

- **Precipitation**: Condition contains rain, snow, drizzle, storm, or thunder
- **Heat**: Temperature > 32°C (90°F)
- **Frost**: Temperature < 0°C (32°F)
- **None**: No alerts detected

## Data Stored in Supabase

Each weather log entry contains:

- `run_at`: UTC timestamp of execution
- `run_at_local`: Local timestamp based on configured timezone
- `timezone`: Timezone used
- `city`: City name
- `temperature`: Temperature value
- `temperature_unit`: C or F
- `condition`: Weather condition description
- `humidity`: Humidity percentage (0-100)
- `wind_speed`: Wind speed in km/hr
- `alert_type`: Detected alert type
- `extra_metrics`: JSONB with additional data (feels_like, pressure, visibility, clouds, sunrise, sunset)
- `raw_response`: Complete API response from OpenWeatherMap

## Design Decisions

- **Code Node for Alert Detection**: Used a Code node for alert detection and formatting to keep logic centralized and maintainable.
- **Raw Response Storage**: Stored raw API responses for audit/debugging purposes.
- **Timestamp Handling**: Kept timestamps in UTC for storage and converted to local time for display.
- **Digest-Style Email**: Used a digest-style email to avoid multiple notifications when tracking multiple cities.

## Troubleshooting

### API Key Issues

- **OpenWeatherMap**: Verify your API key is active and has not exceeded rate limits
- **Supabase**: Ensure you're using the `anon/public` key (not the `service_role` key for security)

### Email Not Sending

- Verify SMTP credentials are correct
- Check spam folder
- For Gmail, ensure you're using an App Password, not your regular password
- Verify the `fromEmail` matches your SMTP account

### Supabase Insert Fails

- Verify the table schema matches `supabase_schema.sql`
- Check RLS (Row Level Security) policies are correctly configured
- Verify API key has INSERT permissions
- Check Supabase logs for detailed error messages

### Schedule Not Running

- Ensure workflow is **Active** (toggle at top right)
- Verify cron expression syntax is correct
- Check n8n execution logs for errors

## File Structure

```
.
├── workflow.json              # n8n workflow export (sanitized)
├── supabase_schema.sql        # Database schema for Supabase
├── README.md                  # This file
└── Workflow_Screenshot.png    # Visual representation of the workflow
```


## Notes

- Replace all `YOUR_*` placeholders with your actual credentials
- The workflow supports multiple cities and will send a consolidated email digest


