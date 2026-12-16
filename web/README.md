# 🧰 The field kit: encrypt in the browser

[`encrypt.html`](encrypt.html) is a **single, self-contained HTML file** that encrypts a message to any OpenPGP public key, right in the browser, and then helps you email the result.

> ⚠️ **Classic encryption only.** OpenPGP.js 6.3.3 (the latest release, used here) doesn't support post-quantum Kyber / ML-KEM keys. It skips a `ky768_cv25519` subkey, so the page refuses keys whose only encryption subkey is post-quantum (like the ones students make in this lab), and explains why. Use it with classic keys, or with transition keys that also have a classic subkey (like the Guildmaster's). See [`docs/POST-QUANTUM.md`](../docs/POST-QUANTUM.md).

1. Paste (or load) someone's **public key**. The page shows its fingerprint so you can check it with them.
2. Type your message.
3. **Encrypt**, then **Copy**, or click a link that opens a pre-filled email (your mail app via `mailto:`, Gmail, or Outlook).

## Hosting: there is none

* **Just open it.** Double-click `web/encrypt.html` (works from `file://`, no server, no internet).
* **Share it.** Email or Slack the file itself, put it on a USB stick, or turn on GitHub Pages for this repo and link to `/web/encrypt.html`.
* Any static host works (S3, Netlify, an intranet share): it's one file with no external requests.

The page has a strict Content-Security-Policy (`default-src 'none'`), so it **cannot make any network request**. Your message and key never leave the tab. The only way anything goes out is when *you* click an email link.

## A page with a key baked in

For "write to me securely" pages (e.g. the instructor's inbox), bake a public key in. Visitors can't change the key:

```bash
web/build.sh --key out/alice.pub.asc --out out/write-to-alice.html --title "Write to Alice"
```

`cd admin && make seal` builds `scroll/write-to-the-guildmaster.html` this way, and `make read FILE=...` decrypts replies.

## Rebuilding

`encrypt.html` is generated from [`src/encrypt.template.html`](src/encrypt.template.html) plus [OpenPGP.js](https://openpgpjs.org/) (LGPL-3.0, vendored in [`vendor/`](vendor/) with its license):

```bash
web/build.sh                              # rebuild after editing the template
OPENPGP_VERSION=6.4.0 web/build.sh        # upgrade the library (needs npm once to download it)
```

## Where this came from (and what changed)

This replaces the browser encryption in the old *meerkat* anonymous-tip page. Reviewing that code turned up problems serious enough to rewrite rather than extract:

| meerkat (2016) | This page |
|---|---|
| Hand-rolled 2005 OpenPGP code (haneWIN `PGencode.js`/`rsa.js`/`aes-enc.js`) | [OpenPGP.js](https://github.com/openpgpjs/openpgpjs) 6.x, actively maintained and audited |
| Session key from `Math.random()` plus mouse timing: **predictable** | Browser's cryptographic RNG (`crypto.getRandomValues`, via OpenPGP.js) |
| Symmetrically Encrypted Data packet (tag 9) with **no integrity check (MDC)**. Modern GnuPG refuses to decrypt it | Integrity-protected encryption (SEIPD), decrypts cleanly with GnuPG 2.2+ |
| RSA / ElGamal keys only. **Can't encrypt to the Ed25519/Curve25519 keys GnuPG makes by default** | RSA and ECC (Curve25519, NIST, Brainpool) keys. Not post-quantum Kyber yet (an OpenPGP.js limitation) |
| Fixed company key and server POST to an internal URL | Any key you paste (or one you bake in). No server: you send the email yourself |
| jQuery, jQuery UI and other scripts loaded from CDNs | One file, no external scripts, CSP blocks all network access |
| No fingerprint shown | Shows fingerprint, user IDs, algorithm, expiry; refuses private keys, expired/revoked keys and keys with no encryption subkey |

## What it doesn't do (good discussion points)

* **It doesn't sign.** The recipient can read the message but can't prove who sent it. (Signing would need your *private* key in the browser.)
* **The subject line isn't encrypted**, and neither are the To/From addresses.
* **You're trusting whoever served you the page.** A tampered copy could leak your message. That's why opening a copy you got from a source you trust (or this repo) beats loading it from a random website.
