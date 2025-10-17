import { createClient } from 'npm:@supabase/supabase-js@2.57.4';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Client-Info, Apikey',
};

interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

interface ChatRequest {
  sessionId: string;
  message: string;
  conversationId?: string;
  domain: string;
  language?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const geminiApiKey = Deno.env.get('GEMINI_API_KEY');

    if (!geminiApiKey) {
      throw new Error('GEMINI_API_KEY is not configured');
    }

    const supabase = createClient(supabaseUrl, supabaseKey);

    const { sessionId, message, conversationId, domain, language = 'en' }: ChatRequest = await req.json();

    // Get or create conversation
    let convId = conversationId;
    if (!convId) {
      const { data: conv, error: convError } = await supabase
        .from('chat_conversations')
        .insert({
          session_id: sessionId,
          domain: domain,
          language: language,
          started_at: new Date().toISOString(),
        })
        .select()
        .single();

      if (convError) throw convError;
      convId = conv.id;
    }

    // Store user message
    await supabase.from('chat_messages').insert({
      conversation_id: convId,
      role: 'user',
      content: message,
      timestamp: new Date().toISOString(),
    });

    // Get conversation history
    const { data: history } = await supabase
      .from('chat_messages')
      .select('role, content')
      .eq('conversation_id', convId)
      .order('timestamp', { ascending: true })
      .limit(10);

    // Get website content for context
    const { data: websiteContent } = await supabase
      .from('website_content')
      .select('title, content, url')
      .limit(20);

    // Build context from website content
    const contextText = websiteContent
      ?.map((item: any) => `Page: ${item.title}\nURL: ${item.url}\nContent: ${item.content}\n---`)
      .join('\n') || '';

    // Prepare messages for Gemini
    const systemPrompt = `You are a helpful customer support assistant for the website ${domain}. Answer questions based ONLY on the following website content. If the answer is not in the content, politely say you don't have that information and suggest contacting support.\n\nWebsite Content:\n${contextText}`;

    const messages = [
      { role: 'user', parts: [{ text: systemPrompt }] },
      { role: 'model', parts: [{ text: 'I understand. I will only answer based on the provided website content.' }] },
      ...(history?.map((msg: ChatMessage) => ({
        role: msg.role === 'user' ? 'user' : 'model',
        parts: [{ text: msg.content }],
      })) || []),
    ];

    // Call Gemini API
    const geminiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${geminiApiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ contents: messages }),
      }
    );

    if (!geminiResponse.ok) {
      const errorText = await geminiResponse.text();
      throw new Error(`Gemini API error: ${errorText}`);
    }

    const geminiData = await geminiResponse.json();
    const aiResponse = geminiData.candidates?.[0]?.content?.parts?.[0]?.text || 'I apologize, but I could not generate a response.';

    // Store AI response
    await supabase.from('chat_messages').insert({
      conversation_id: convId,
      role: 'assistant',
      content: aiResponse,
      timestamp: new Date().toISOString(),
    });

    return new Response(
      JSON.stringify({
        response: aiResponse,
        conversationId: convId,
      }),
      {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  } catch (error) {
    console.error('Error:', error);
    return new Response(
      JSON.stringify({
        error: error.message || 'An error occurred',
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  }
});