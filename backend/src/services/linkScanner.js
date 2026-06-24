'use strict';

/**
 * LinkScanner — heuristic phishing/scam URL detection.
 *
 * Designed as a provider-based engine. The MVP ships a single HeuristicProvider.
 * Future providers (Google Safe Browsing, VirusTotal, AI classifier) implement
 * `scan(parsed) -> { signals: [{key,label,weight}] }` and are merged by the reducer.
 */

const SHORTENERS = [
  'bit.ly', 'tinyurl.com', 'goo.gl', 't.co', 'ow.ly', 'is.gd', 'buff.ly',
  'rebrand.ly', 'cutt.ly', 'shorturl.at', 'rb.gy', 'tiny.cc', 'bl.ink', 'lnkd.in',
];

const SUSPICIOUS_TLDS = [
  'zip', 'mov', 'tk', 'ml', 'ga', 'cf', 'gq', 'xyz', 'top', 'work', 'click',
  'country', 'kim', 'science', 'party', 'gdn', 'review', 'stream', 'rest',
];

// Brands commonly impersonated in phishing.
const BRANDS = [
  'paypal', 'apple', 'icloud', 'microsoft', 'office365', 'outlook', 'google',
  'gmail', 'amazon', 'netflix', 'facebook', 'instagram', 'whatsapp', 'bank',
  'wellsfargo', 'chase', 'coinbase', 'binance', 'metamask', 'dhl', 'fedex',
  'usps', 'irs', 'steam',
];

// Words that signal credential-harvesting / urgency.
const CREDENTIAL_KEYWORDS = [
  'login', 'log-in', 'signin', 'sign-in', 'verify', 'verification', 'account',
  'update', 'secure', 'security', 'confirm', 'unlock', 'suspended', 'reactivate',
  'password', 'billing', 'invoice', 'wallet', 'recover', 'authenticate',
];

const IP_HOST = /^\d{1,3}(\.\d{1,3}){3}$/;

/**
 * Parse a raw URL into structured parts. Tolerant of missing scheme.
 */
function parseUrl(raw) {
  const trimmed = String(raw || '').trim();
  if (!trimmed) throw new Error('url is required');

  let withScheme = trimmed;
  if (!/^https?:\/\//i.test(withScheme)) {
    withScheme = 'http://' + withScheme;
  }

  let u;
  try {
    u = new URL(withScheme);
  } catch (e) {
    throw new Error('Invalid URL');
  }

  const host = u.hostname.toLowerCase();
  const labels = host.split('.');
  const tld = labels.length > 1 ? labels[labels.length - 1] : '';
  const subdomainDepth = Math.max(0, labels.length - 2);

  return {
    raw: trimmed,
    normalized: withScheme.toLowerCase(),
    href: u.href,
    protocol: u.protocol.replace(':', ''),
    host,
    tld,
    labels,
    subdomainDepth,
    path: u.pathname || '/',
    query: u.search || '',
    hasUserInfo: Boolean(u.username || u.password),
    full: (host + u.pathname + u.search).toLowerCase(),
  };
}

/**
 * The heuristic provider. Returns a list of weighted signals.
 */
function heuristicProvider(p) {
  const signals = [];
  const add = (key, label, weight) => signals.push({ key, label, weight });

  // 1. IP-address host
  if (IP_HOST.test(p.host)) {
    add('ip_host', 'Uses a raw IP address instead of a domain name', 30);
  }

  // 2. Punycode / homoglyph host
  if (p.host.includes('xn--')) {
    add('punycode', 'Domain uses punycode, often used to imitate real brands', 30);
  }

  // 3. Userinfo / "@" trick (http://safe.com@evil.com)
  if (p.hasUserInfo || p.raw.includes('@')) {
    add('userinfo', 'URL embeds credentials with "@" — a common redirect trick', 30);
  }

  // 4. Brand impersonation: brand appears but not as the registrable domain.
  const registrable = p.labels.length >= 2
    ? p.labels.slice(-2).join('.')
    : p.host;
  for (const brand of BRANDS) {
    if (p.host.includes(brand) && !registrable.startsWith(brand + '.')) {
      add('brand_impersonation',
        `Brand name "${brand}" used on an unrelated domain`, 35);
      break;
    }
  }

  // 5. Credential / urgency keywords
  const foundKeywords = CREDENTIAL_KEYWORDS.filter((k) => p.full.includes(k));
  if (foundKeywords.length) {
    const dedup = [...new Set(foundKeywords)].slice(0, 5);
    add('credential_keywords',
      `Contains credential/urgency keywords: ${dedup.join(', ')}`,
      Math.min(25, 8 + dedup.length * 5));
  }

  // 6. URL shortener
  if (SHORTENERS.includes(p.host)) {
    add('shortener', 'Shortened link hides the real destination', 18);
  }

  // 7. Excessive subdomains
  if (p.subdomainDepth >= 3) {
    add('many_subdomains',
      `Unusually deep subdomains (${p.subdomainDepth}) can disguise the real site`, 15);
  }

  // 8. Suspicious TLD
  if (SUSPICIOUS_TLDS.includes(p.tld)) {
    add('suspicious_tld', `Suspicious top-level domain (.${p.tld})`, 18);
  }

  // 9. No HTTPS
  if (p.protocol !== 'https') {
    add('no_https', 'Connection is not secure (HTTP)', 10);
  }

  // 10. Hyphen-heavy / long host (typo-squatting indicator)
  const hyphens = (p.host.match(/-/g) || []).length;
  if (hyphens >= 3 || p.host.length > 40) {
    add('odd_host', 'Domain name looks unusual (very long or many hyphens)', 12);
  }

  // 11. Obfuscated/long query or encoded path
  if (p.query.length > 80 || /%[0-9a-f]{2}.*%[0-9a-f]{2}/i.test(p.path + p.query)) {
    add('obfuscated', 'Long or encoded parameters can hide malicious intent', 8);
  }

  return signals;
}

const providers = [heuristicProvider];

/**
 * Reduce signals from all providers into a final score + verdict.
 */
function score(signals) {
  const total = signals.reduce((sum, s) => sum + s.weight, 0);
  return Math.max(0, Math.min(100, total));
}

function verdictFor(value) {
  if (value >= 60) return 'dangerous';
  if (value >= 25) return 'warning';
  return 'safe';
}

const EXPLANATIONS = {
  dangerous: 'This website may be attempting to steal your login credentials. Avoid entering any personal information.',
  warning: 'This link shows some suspicious characteristics. Proceed with caution and verify the source.',
  safe: 'No obvious threats were detected in this link. Always stay alert when sharing personal data.',
};

const TITLES = { dangerous: 'Dangerous link', warning: 'Use caution', safe: 'Looks safe' };

/**
 * Public entrypoint: scan a raw URL string.
 */
function scanUrl(rawUrl) {
  const parsed = parseUrl(rawUrl);

  const signals = providers.flatMap((provider) => provider(parsed));
  const value = score(signals);
  const verdict = verdictFor(value);

  return {
    url: parsed.raw,
    normalizedUrl: parsed.normalized,
    domain: parsed.host,
    verdict,
    score: value,
    title: TITLES[verdict],
    explanation: EXPLANATIONS[verdict],
    reasons: signals.map((s) => s.label),
    signals,
  };
}

module.exports = { scanUrl, parseUrl, verdictFor, _providers: providers };
