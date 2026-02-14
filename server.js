const express = require('express');
const axios = require('axios');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const path = require('path');
const fs = require('fs');

const app = express();

// Middleware
app.use(helmet({
  contentSecurityPolicy: false,
}));
app.use(cors());
app.use(compression());
app.use(express.json({ limit: '10mb' }));

// Serve static files
app.use(express.static('.'));

// Proxy endpoint for fetching web content
app.get('/api/fetch', async (req, res) => {
  const { url } = req.query;
  if (!url) {
    return res.status(400).json({ error: 'URL is required' });
  }

  try {
    const response = await axios.get(url, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
        'Accept-Language': 'en-US,en;q=0.5'
      },
      timeout: 15000,
      maxRedirects: 5
    });
    res.set('Content-Type', 'text/html; charset=utf-8');
    res.send(response.data);
  } catch (error) {
    console.error('Fetch error:', error.message);
    res.status(500).json({ error: error.message, url });
  }
});

// Proxy image endpoint
app.get('/api/image', async (req, res) => {
  const { url } = req.query;
  if (!url) {
    return res.status(400).json({ error: 'URL is required' });
  }

  try {
    const response = await axios.get(url, {
      responseType: 'stream',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        'Referer': new URL(url).origin
      },
      timeout: 15000
    });
    
    const contentType = response.headers['content-type'] || 'image/jpeg';
    res.set('Content-Type', contentType);
    res.set('Cache-Control', 'public, max-age=86400');
    response.data.pipe(res);
  } catch (error) {
    console.error('Image proxy error:', error.message);
    res.status(500).json({ error: 'Failed to load image' });
  }
});

// LibreTranslate proxy
app.post('/api/translate/libretranslate', async (req, res) => {
  const services = [
    'https://libretranslate.de/translate',
    'https://translate.fedilab.app/translate',
    'https://libretranslate.pussthecat.org/translate'
  ];

  for (const service of services) {
    try {
      const response = await axios.post(service, req.body, {
        headers: { 'Content-Type': 'application/json' },
        timeout: 10000
      });
      return res.json(response.data);
    } catch (e) {
      console.log(`Service ${service} failed, trying next...`);
      continue;
    }
  }
  
  res.status(503).json({ error: 'All translation services unavailable' });
});

// Google Translate proxy
app.post('/api/translate/google', async (req, res) => {
  const { text } = req.body;
  if (!text) {
    return res.status(400).json({ error: 'Text is required' });
  }

  try {
    const encodedText = encodeURIComponent(text);
    const url = `https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=zh-CN&dt=t&q=${encodedText}`;
    
    const response = await axios.get(url, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      },
      timeout: 10000
    });
    
    const data = response.data;
    let translatedText = '';
    if (data && data[0]) {
      translatedText = data[0].map(item => item[0]).join('');
    }
    
    res.json({ translatedText });
  } catch (error) {
    console.error('Google Translate error:', error.message);
    res.status(500).json({ error: error.message });
  }
});

// AI Translation proxy
app.post('/api/translate/ai', async (req, res) => {
  const { endpoint, model, messages, apiKey } = req.body;
  
  if (!endpoint || !model || !messages || !apiKey) {
    return res.status(400).json({ error: 'Missing required fields' });
  }
  
  try {
    const isAnthropic = endpoint.includes('anthropic');
    
    let response;
    if (isAnthropic) {
      response = await axios.post(endpoint, {
        model,
        max_tokens: 4096,
        messages
      }, {
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01'
        },
        timeout: 60000
      });
    } else {
      response = await axios.post(endpoint, {
        model,
        messages,
        temperature: 0.3
      }, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${apiKey}`
        },
        timeout: 60000
      });
    }
    
    res.json(response.data);
  } catch (error) {
    console.error('AI Translation error:', error.response?.data || error.message);
    res.status(error.response?.status || 500).json({
      error: error.response?.data || error.message
    });
  }
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    timestamp: new Date().toISOString(),
    version: '1.0.0'
  });
});

// Default route - serve the translator
app.get('/', (req, res) => {
  const htmlPath = path.join(__dirname, 'bilingual-translator-v2.html');
  if (fs.existsSync(htmlPath)) {
    res.sendFile(htmlPath);
  } else {
    res.send('Bilingual Translator Server is running. Please upload bilingual-translator-v2.html');
  }
});

// Local development
if (process.env.NODE_ENV !== 'production') {
  const PORT = process.env.PORT || 3000;
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server running on http://localhost:${PORT}`);
  });
}

// Export for Vercel
module.exports = app;
