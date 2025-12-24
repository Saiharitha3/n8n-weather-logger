-- Create weather_logs table for n8n Daily Weather Logger workflow
-- Run this SQL in your Supabase SQL Editor

CREATE TABLE IF NOT EXISTS weather_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  run_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  run_at_local TEXT,
  timezone TEXT,
  city TEXT NOT NULL,
  temperature FLOAT NOT NULL,
  temperature_unit TEXT NOT NULL CHECK (temperature_unit IN ('C', 'F')),
  condition TEXT NOT NULL,
  humidity INT NOT NULL CHECK (humidity >= 0 AND humidity <= 100),
  wind_speed FLOAT NOT NULL CHECK (wind_speed >= 0),
  alert_type TEXT NOT NULL CHECK (alert_type IN ('precipitation', 'heat', 'frost', 'none', 'error')),
  extra_metrics JSONB,
  raw_response JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index on run_at for querying by date
CREATE INDEX IF NOT EXISTS idx_weather_logs_run_at ON weather_logs(run_at DESC);

-- Create index on city for filtering
CREATE INDEX IF NOT EXISTS idx_weather_logs_city ON weather_logs(city);

-- Create index on alert_type for filtering alerts
CREATE INDEX IF NOT EXISTS idx_weather_logs_alert_type ON weather_logs(alert_type);

-- Row Level Security (RLS) Policy
-- RLS is enabled for security best practices
-- Note: service_role key bypasses RLS, but enabling RLS is recommended for security

-- Enable RLS on the table
ALTER TABLE weather_logs ENABLE ROW LEVEL SECURITY;

-- Policy to allow INSERT for authenticated users and anonymous (for server-side workflows)
CREATE POLICY "Allow INSERT for weather logs"
  ON weather_logs
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Policy to allow SELECT for authenticated users and anonymous
CREATE POLICY "Allow SELECT for weather logs"
  ON weather_logs
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON weather_logs TO anon, authenticated;

-- Optional: Add a comment to the table
COMMENT ON TABLE weather_logs IS 'Daily weather logs from n8n automation workflow';
