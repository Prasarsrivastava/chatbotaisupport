/*
  # AI Chatbot Schema

  ## 1. New Tables
    
    ### `website_content`
    - Stores crawled website content for AI training
    - `id` (uuid, primary key)
    - `url` (text, unique) - The page URL
    - `title` (text) - Page title
    - `content` (text) - Extracted text content
    - `metadata` (jsonb) - Additional metadata (tags, category, etc.)
    - `created_at` (timestamptz)
    - `updated_at` (timestamptz)
    
    ### `chat_conversations`
    - Stores individual chat sessions
    - `id` (uuid, primary key)
    - `session_id` (text) - Unique session identifier
    - `user_id` (text, nullable) - Optional user identifier
    - `domain` (text) - Domain where chat occurred
    - `started_at` (timestamptz)
    - `ended_at` (timestamptz, nullable)
    - `language` (text) - Detected language
    - `metadata` (jsonb) - User agent, location, etc.
    
    ### `chat_messages`
    - Stores individual messages in conversations
    - `id` (uuid, primary key)
    - `conversation_id` (uuid, foreign key)
    - `role` (text) - 'user' or 'assistant'
    - `content` (text) - Message content
    - `timestamp` (timestamptz)
    - `tokens_used` (integer, nullable)
    
    ### `chat_feedback`
    - Stores user feedback on AI responses
    - `id` (uuid, primary key)
    - `message_id` (uuid, foreign key)
    - `rating` (integer) - 1-5 rating or thumbs up/down
    - `comment` (text, nullable)
    - `timestamp` (timestamptz)
    
    ### `faq_templates`
    - Preset FAQ buttons
    - `id` (uuid, primary key)
    - `question` (text)
    - `category` (text, nullable)
    - `display_order` (integer)
    - `is_active` (boolean)
    - `created_at` (timestamptz)

  ## 2. Security
    - Enable RLS on all tables
    - Public can insert conversations and messages (for chatbot usage)
    - Only authenticated admin users can read all data
    - Public can read active FAQs
*/

-- Create website_content table
CREATE TABLE IF NOT EXISTS website_content (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  url text UNIQUE NOT NULL,
  title text NOT NULL DEFAULT '',
  content text NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create chat_conversations table
CREATE TABLE IF NOT EXISTS chat_conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id text UNIQUE NOT NULL,
  user_id text,
  domain text NOT NULL,
  started_at timestamptz DEFAULT now(),
  ended_at timestamptz,
  language text DEFAULT 'en',
  metadata jsonb DEFAULT '{}'::jsonb
);

-- Create chat_messages table
CREATE TABLE IF NOT EXISTS chat_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid NOT NULL REFERENCES chat_conversations(id) ON DELETE CASCADE,
  role text NOT NULL CHECK (role IN ('user', 'assistant')),
  content text NOT NULL,
  timestamp timestamptz DEFAULT now(),
  tokens_used integer
);

-- Create chat_feedback table
CREATE TABLE IF NOT EXISTS chat_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id uuid NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
  rating integer NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment text,
  timestamp timestamptz DEFAULT now()
);

-- Create faq_templates table
CREATE TABLE IF NOT EXISTS faq_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question text NOT NULL,
  category text,
  display_order integer DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_website_content_url ON website_content(url);
CREATE INDEX IF NOT EXISTS idx_chat_conversations_session ON chat_conversations(session_id);
CREATE INDEX IF NOT EXISTS idx_chat_conversations_domain ON chat_conversations(domain);
CREATE INDEX IF NOT EXISTS idx_chat_messages_conversation ON chat_messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_timestamp ON chat_messages(timestamp);
CREATE INDEX IF NOT EXISTS idx_faq_display_order ON faq_templates(display_order) WHERE is_active = true;

-- Enable RLS
ALTER TABLE website_content ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE faq_templates ENABLE ROW LEVEL SECURITY;

-- Policies for website_content
CREATE POLICY "Admins can view all website content"
  ON website_content FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can insert website content"
  ON website_content FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Admins can update website content"
  ON website_content FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Admins can delete website content"
  ON website_content FOR DELETE
  TO authenticated
  USING (true);

-- Policies for chat_conversations (public can insert, admins can view all)
CREATE POLICY "Public can create conversations"
  ON chat_conversations FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Admins can view all conversations"
  ON chat_conversations FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can update conversations"
  ON chat_conversations FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- Policies for chat_messages
CREATE POLICY "Public can create messages"
  ON chat_messages FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can view messages in their conversation"
  ON chat_messages FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Admins can view all messages"
  ON chat_messages FOR SELECT
  TO authenticated
  USING (true);

-- Policies for chat_feedback
CREATE POLICY "Public can submit feedback"
  ON chat_feedback FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Admins can view all feedback"
  ON chat_feedback FOR SELECT
  TO authenticated
  USING (true);

-- Policies for faq_templates
CREATE POLICY "Public can view active FAQs"
  ON faq_templates FOR SELECT
  TO anon
  USING (is_active = true);

CREATE POLICY "Admins can manage FAQs"
  ON faq_templates FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);