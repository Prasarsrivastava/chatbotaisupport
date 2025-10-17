import { useState } from 'react';
import { Upload, Globe, CheckCircle, AlertCircle, Loader } from 'lucide-react';
import { supabase } from '../lib/supabase';

interface CrawlResult {
  url: string;
  title: string;
  content: string;
  status: 'success' | 'error';
}

export function ContentIngestion() {
  const [sitemapUrl, setSitemapUrl] = useState('');
  const [manualUrl, setManualUrl] = useState('');
  const [manualTitle, setManualTitle] = useState('');
  const [manualContent, setManualContent] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [results, setResults] = useState<CrawlResult[]>([]);
  const [password, setPassword] = useState('');
  const [isAuthenticated, setIsAuthenticated] = useState(false);

  const handleLogin = (e: React.FormEvent) => {
    e.preventDefault();
    if (password === 'admin123') {
      setIsAuthenticated(true);
    } else {
      alert('Invalid password');
    }
  };

  const extractTextFromHTML = (html: string): string => {
    const doc = new DOMParser().parseFromString(html, 'text/html');

    const scripts = doc.querySelectorAll('script, style, nav, footer, header');
    scripts.forEach((el) => el.remove());

    const text = doc.body.textContent || '';
    return text.replace(/\s+/g, ' ').trim();
  };

  const crawlUrl = async (url: string): Promise<CrawlResult> => {
    try {
      const response = await fetch(url);
      const html = await response.text();

      const doc = new DOMParser().parseFromString(html, 'text/html');
      const title = doc.querySelector('title')?.textContent || 'Untitled';
      const content = extractTextFromHTML(html);

      const { error } = await supabase
        .from('website_content')
        .upsert({
          url,
          title,
          content: content.substring(0, 10000),
          updated_at: new Date().toISOString(),
        });

      if (error) throw error;

      return { url, title, content: content.substring(0, 200), status: 'success' };
    } catch (error) {
      return {
        url,
        title: '',
        content: error instanceof Error ? error.message : 'Failed to crawl',
        status: 'error',
      };
    }
  };

  const handleSitemapCrawl = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    setResults([]);

    try {
      const response = await fetch(sitemapUrl);
      const text = await response.text();

      const parser = new DOMParser();
      const xml = parser.parseFromString(text, 'text/xml');
      const urls = Array.from(xml.querySelectorAll('url > loc')).map(
        (loc) => loc.textContent || ''
      );

      const crawlPromises = urls.slice(0, 10).map((url) => crawlUrl(url));
      const crawlResults = await Promise.all(crawlPromises);

      setResults(crawlResults);
    } catch (error) {
      alert('Error crawling sitemap: ' + (error instanceof Error ? error.message : 'Unknown error'));
    } finally {
      setIsLoading(false);
    }
  };

  const handleManualAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);

    try {
      const { error } = await supabase
        .from('website_content')
        .upsert({
          url: manualUrl,
          title: manualTitle,
          content: manualContent,
          updated_at: new Date().toISOString(),
        });

      if (error) throw error;

      alert('Content added successfully!');
      setManualUrl('');
      setManualTitle('');
      setManualContent('');
    } catch (error) {
      alert('Error adding content: ' + (error instanceof Error ? error.message : 'Unknown error'));
    } finally {
      setIsLoading(false);
    }
  };

  if (!isAuthenticated) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-gray-50 to-gray-100 flex items-center justify-center p-4">
        <div className="bg-white rounded-2xl shadow-xl p-8 max-w-md w-full">
          <div className="text-center mb-6">
            <div className="bg-green-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
              <Globe className="w-8 h-8 text-green-600" />
            </div>
            <h2 className="text-2xl font-bold text-gray-800">Content Management</h2>
            <p className="text-gray-600 mt-2">Enter password to manage content</p>
          </div>
          <form onSubmit={handleLogin} className="space-y-4">
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Enter admin password"
              className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-green-500"
            />
            <button
              type="submit"
              className="w-full bg-gradient-to-r from-green-600 to-green-700 text-white py-3 rounded-lg font-semibold hover:shadow-lg transition-all duration-200"
            >
              Login
            </button>
          </form>
          <p className="text-xs text-gray-500 text-center mt-4">
            Demo password: admin123
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-gray-100 p-6">
      <div className="max-w-6xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-800 mb-2">Content Ingestion</h1>
          <p className="text-gray-600">Add website content for AI training</p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
          <div className="bg-white rounded-xl shadow-lg p-6">
            <div className="flex items-center gap-3 mb-6">
              <div className="bg-blue-100 p-2 rounded-lg">
                <Globe className="w-6 h-6 text-blue-600" />
              </div>
              <div>
                <h2 className="text-xl font-bold text-gray-800">Crawl Sitemap</h2>
                <p className="text-sm text-gray-600">Import content from sitemap.xml</p>
              </div>
            </div>

            <form onSubmit={handleSitemapCrawl} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Sitemap URL
                </label>
                <input
                  type="url"
                  value={sitemapUrl}
                  onChange={(e) => setSitemapUrl(e.target.value)}
                  placeholder="https://example.com/sitemap.xml"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                  required
                />
              </div>

              <button
                type="submit"
                disabled={isLoading}
                className="w-full bg-gradient-to-r from-blue-600 to-blue-700 text-white py-3 rounded-lg font-semibold hover:shadow-lg disabled:opacity-50 disabled:cursor-not-allowed transition-all duration-200 flex items-center justify-center gap-2"
              >
                {isLoading ? (
                  <>
                    <Loader className="w-5 h-5 animate-spin" />
                    Crawling...
                  </>
                ) : (
                  'Start Crawling'
                )}
              </button>
            </form>

            {results.length > 0 && (
              <div className="mt-6 space-y-2 max-h-96 overflow-y-auto">
                <h3 className="font-semibold text-gray-800 mb-3">Crawl Results</h3>
                {results.map((result, index) => (
                  <div
                    key={index}
                    className={`p-3 rounded-lg border ${
                      result.status === 'success'
                        ? 'bg-green-50 border-green-200'
                        : 'bg-red-50 border-red-200'
                    }`}
                  >
                    <div className="flex items-center gap-2 mb-1">
                      {result.status === 'success' ? (
                        <CheckCircle className="w-4 h-4 text-green-600" />
                      ) : (
                        <AlertCircle className="w-4 h-4 text-red-600" />
                      )}
                      <span className="text-sm font-medium text-gray-800">
                        {result.title || result.url}
                      </span>
                    </div>
                    <p className="text-xs text-gray-600 truncate">{result.url}</p>
                  </div>
                ))}
              </div>
            )}
          </div>

          <div className="bg-white rounded-xl shadow-lg p-6">
            <div className="flex items-center gap-3 mb-6">
              <div className="bg-green-100 p-2 rounded-lg">
                <Upload className="w-6 h-6 text-green-600" />
              </div>
              <div>
                <h2 className="text-xl font-bold text-gray-800">Manual Entry</h2>
                <p className="text-sm text-gray-600">Add content manually</p>
              </div>
            </div>

            <form onSubmit={handleManualAdd} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Page URL
                </label>
                <input
                  type="url"
                  value={manualUrl}
                  onChange={(e) => setManualUrl(e.target.value)}
                  placeholder="https://example.com/page"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-green-500"
                  required
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Page Title
                </label>
                <input
                  type="text"
                  value={manualTitle}
                  onChange={(e) => setManualTitle(e.target.value)}
                  placeholder="About Us"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-green-500"
                  required
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Content
                </label>
                <textarea
                  value={manualContent}
                  onChange={(e) => setManualContent(e.target.value)}
                  placeholder="Enter the page content, FAQs, or policy information..."
                  rows={8}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-green-500 resize-none"
                  required
                />
              </div>

              <button
                type="submit"
                disabled={isLoading}
                className="w-full bg-gradient-to-r from-green-600 to-green-700 text-white py-3 rounded-lg font-semibold hover:shadow-lg disabled:opacity-50 disabled:cursor-not-allowed transition-all duration-200"
              >
                Add Content
              </button>
            </form>
          </div>
        </div>

        <div className="bg-blue-50 border border-blue-200 rounded-xl p-6">
          <h3 className="font-semibold text-blue-900 mb-2">Tips for Better Results</h3>
          <ul className="space-y-2 text-sm text-blue-800">
            <li>• Include all important pages: FAQs, policies, product descriptions</li>
            <li>• Keep content focused and relevant to customer questions</li>
            <li>• Update content regularly to maintain accuracy</li>
            <li>• Use clear, simple language that customers can understand</li>
            <li>• The AI will only answer based on the content you provide</li>
          </ul>
        </div>
      </div>
    </div>
  );
}
