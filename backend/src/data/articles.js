'use strict';

/**
 * Awareness Center content. Seeded into the `articles` collection.
 * Bodies are markdown for the Flutter renderer.
 */

module.exports = [
  {
    slug: 'what-is-phishing',
    title: 'What is Phishing?',
    category: 'phishing',
    icon: 'phishing',
    summary: 'How fake messages trick you into giving up passwords and money.',
    readMinutes: 3,
    order: 1,
    body: `## What is phishing?

Phishing is when attackers send fake messages — email, SMS, or chat — pretending to be
a company or person you trust, to trick you into:

- Clicking a malicious link
- Entering your password on a fake login page
- Sending money or gift cards

### How to spot it
- **Urgency:** "Your account will be closed in 24 hours!"
- **Mismatched links:** the text says \`paypal.com\` but the link goes elsewhere.
- **Generic greetings:** "Dear customer" instead of your name.
- **Spelling mistakes** and odd grammar.

### What to do
1. Don't click. Open the official app or website yourself.
2. Never enter passwords from a link in a message.
3. Report and delete the message.

> ✅ Use CyberShield's **Link Scanner** before opening any suspicious link.`,
  },
  {
    slug: 'how-scammers-work',
    title: 'How Scammers Work',
    category: 'scams',
    icon: 'scam',
    summary: 'The playbook behind online scams — and how to break it.',
    readMinutes: 4,
    order: 2,
    body: `## The scammer playbook

Most scams follow the same four steps:

1. **Contact** — they reach you via SMS, email, social media, or a call.
2. **Hook** — a prize, a threat, a romance, or a "problem with your account".
3. **Pressure** — they create urgency so you act before thinking.
4. **Cash out** — they ask for money, gift cards, crypto, or your login codes.

### Common scams
- **Fake delivery:** "Your package is held, pay a small fee."
- **Tech support:** "Your device is infected, let me remote in."
- **Investment/crypto:** "Guaranteed returns, deposit now."
- **Romance:** a new online partner who eventually needs money.

### Golden rules
- Slow down. Real companies don't rush you.
- Never pay with gift cards or crypto to "fix" an account.
- Verify by contacting the company through official channels.`,
  },
  {
    slug: 'social-engineering',
    title: 'Social Engineering Attacks',
    category: 'social-engineering',
    icon: 'social',
    summary: 'Hacking people, not computers — and how to defend yourself.',
    readMinutes: 4,
    order: 3,
    body: `## Hacking the human

Social engineering manipulates people into breaking security rules. It works because it
targets emotions: fear, curiosity, helpfulness, and trust.

### Techniques
- **Pretexting:** inventing a believable story ("I'm from IT").
- **Baiting:** a free USB drive or download that contains malware.
- **Tailgating:** following someone into a secure area.
- **Quid pro quo:** "free help" in exchange for access.

### Defenses
- Verify identity before sharing anything — call back on a known number.
- Be suspicious of unsolicited "help".
- Don't plug in unknown USB devices.
- When in doubt, escalate to your security team or trusted contact.`,
  },
  {
    slug: 'password-security',
    title: 'Password Security Tips',
    category: 'passwords',
    icon: 'password',
    summary: 'Strong, unique passwords are your first line of defense.',
    readMinutes: 3,
    order: 4,
    body: `## Build unbreakable passwords

### The rules
1. **Long beats complex:** a 4-word passphrase like \`river-spoon-amber-cloud\` is strong and memorable.
2. **Unique per site:** if one site is breached, the rest stay safe.
3. **Use a password manager** to generate and store them.
4. **Never reuse** your email password anywhere.

### What to avoid
- Names, birthdays, "password123", keyboard patterns.
- Sharing passwords over chat or email.
- Saving them in plain text notes.

> A password manager + 2FA stops the vast majority of account takeovers.`,
  },
  {
    slug: 'two-factor-authentication',
    title: 'Two-Factor Authentication (2FA)',
    category: '2fa',
    icon: '2fa',
    summary: 'A second lock that keeps attackers out even if they steal your password.',
    readMinutes: 3,
    order: 5,
    body: `## What is 2FA?

Two-factor authentication adds a **second step** when you log in — usually a code from an
app or device — so a stolen password alone isn't enough.

### Types, weakest to strongest
1. **SMS codes** — better than nothing, but can be intercepted.
2. **Authenticator apps** (Google Authenticator, Authy) — codes on your device.
3. **Security keys** (YubiKey, passkeys) — phishing-resistant, the gold standard.

### Set it up
- Turn on 2FA for email, banking, and social media first.
- Prefer an authenticator app or passkey over SMS.
- Save backup codes somewhere safe.

> Even if a scammer phishes your password, 2FA can stop them from logging in.`,
  },
];
