# ⚛️ Post-quantum OpenPGP: what this lab uses, and why

Every key in this lab is a **post-quantum (PQC) encryption key**. Here's what that means, what's protected and what isn't yet, and where to read more.

## The threat: "harvest now, decrypt later"

Today's public-key crypto (RSA, and elliptic curves such as X25519/Ed25519) would be broken by a large enough quantum computer running Shor's algorithm. That computer doesn't exist yet. But an attacker can **record encrypted messages today** and decrypt them years later, once it does. Anything that must stay secret for 10+ years is already at risk.

That's why governments are setting deadlines. NIST's transition plan deprecates quantum-vulnerable public-key algorithms after 2030 and disallows them after 2035 ([NIST IR 8547](https://nvlpubs.nist.gov/nistpubs/ir/2026/NIST.IR.8547.pdf)).

## What GnuPG supports today (December 2026)

| | Post-quantum in GnuPG? | Details |
|---|---|---|
| **Encryption** | ✅ **Yes, since GnuPG 2.5** | *Kyber*, standardized by NIST as **ML-KEM** ([FIPS 203](https://csrc.nist.gov/pubs/fips/203/final)), combined with a classic curve. This lab uses `ky768_cv25519` = **ML-KEM-768 + X25519** |
| **Signatures** | ❌ **Not yet** | GnuPG has no post-quantum signature algorithm (ML-DSA / Dilithium, FIPS 204). Your primary key stays **Ed25519** |
| **Passphrase (symmetric) encryption** | ✅ already fine | AES-256 is considered quantum-safe. The best known quantum attack (Grover) roughly halves its strength, which leaves about 128 bits. The rune-mode scroll in Quest 6 is protected this way |

The timeline:

* **GnuPG 2.5.0** (July 2024) added *experimental* composite Kyber+ECC keys, while FIPS 203 was still a draft ([announcement](https://lists.gnupg.org/pipermail/gnupg-announce/2024q3/000484.html)).
* **GnuPG 2.5.19** (April 2026) shipped Kyber (ML-KEM, FIPS 203) as a supported PQC encryption algorithm ([announcement](https://lists.gnupg.org/pipermail/gnupg-announce/2026q2/000504.html)).
* **GnuPG 2.5.24** (2026) added `--allow-9980` for the IETF format, and confirmed that **2.4 has reached end-of-life**. GnuPG still recommends its own ("LibrePGP") Kyber format for PQC ([announcement](https://lists.gnupg.org/pipermail/gnupg-announce/2026q3/000516.html)).

### Why "hybrid"?

`ky768_cv25519` runs **both** ML-KEM-768 and X25519, and an attacker has to break **both** to read your message. If ML-KEM turns out to have a flaw (it's new), X25519 still protects you against today's attackers. If a quantum computer arrives, ML-KEM still protects you.

### Why are signatures still classic, and is that OK?

Signatures are less urgent than encryption. A recorded *encrypted* message can be decrypted later, but forging a *signature* later doesn't help much: by then everyone should have moved to new keys. You can add a PQC signing key once GnuPG supports one, without throwing your identity away. (The IETF standard already defines ML-DSA signatures. GnuPG just hasn't implemented them yet.)

## Two PQC formats (yes, really)

OpenPGP has two competing standards right now:

| | **LibrePGP** (GnuPG's default) | **RFC 9980** (IETF) |
|---|---|---|
| Kyber key in GnuPG | `ky768_cv25519`, `ky1024_cv448`, `ky768_bp256`, … | `mlk768` (needs `gpg --allow-9980`) |
| Key format | v4 primary + **v5** Kyber subkey (64-hex-character subkey fingerprint) | v4/v6 keys |
| PQC signatures | not yet | ML-DSA+Ed25519, SLH-DSA (v6 keys only) |
| Implemented by (examples) | GnuPG 2.5+, Gpg4win 5 | rPGP; GnuPG only with `--allow-9980` |

Keys from one camp generally **can't** be used by the other. This lab follows GnuPG's recommendation and uses LibrePGP Kyber.

## What this means in practice (the honest list)

* **Everyone needs GnuPG 2.5+.** GnuPG 2.4 imports your key but says `Unusable public key` when asked to encrypt to it.
* **Linux distros still ship 2.4.** Ubuntu (24.04 LTS up to the current development release) still packages GnuPG 2.4, as do many other distros, so `make prereqs` builds 2.5 from source on Linux/WSL ([`scripts/build-gnupg.sh`](../scripts/build-gnupg.sh)). Homebrew (macOS, and Linux) ships 2.5 ([formula](https://formulae.brew.sh/formula/gnupg)). Gpg4win 5.x on Windows bundles 2.5.
* **The browser field kit is classic only.** [OpenPGP.js](https://github.com/openpgpjs/openpgpjs) 6.3.3 (the latest release) doesn't support Kyber, so it skips your PQC subkey and refuses your key. Quest 4.6 turns that into a lesson.
* **Other tools may not understand your Kyber subkey yet.** Keyservers, GitHub's GPG key upload, Thunderbird and hardware tokens (YubiKey) may reject it or ignore it. Your Ed25519 primary key and signatures still work everywhere.
* **Mixing recipients:** if you encrypt to a PQC key *and* a classic key in one message, the classic recipient's copy is only as strong as classic crypto. The weakest recipient sets the bar.

## How you made your key (Quest 1)

```bash
gpg --quick-generate-key "Your Name <you@example.com>" ed25519 cert,sign 2y   # identity + signing (classic)
gpg --quick-add-key <FINGERPRINT> ky768_cv25519 encr 2y                        # post-quantum encryption subkey
```

GnuPG also has a shortcut, `gpg --quick-generate-key "Name <email>" pqc default 2y`, which makes a Brainpool P-384 primary key with a `ky768_bp384` subkey. That's equally post-quantum for encryption. We use Ed25519 + X25519 because it's faster and more widely supported for the signing half.

## Read more

* RFC 9980, *Post-Quantum Cryptography in OpenPGP* (IETF, June 2026): <https://www.rfc-editor.org/info/rfc9980/>
* LibrePGP specification (GnuPG's format, including Kyber): <https://www.ietf.org/archive/id/draft-koch-librepgp-06.txt>, discussion: [Specification for Kyber in GnuPG](https://lists.gnupg.org/pipermail/gnupg-devel/2024-May/035537.html)
* NIST FIPS 203, ML-KEM: <https://csrc.nist.gov/pubs/fips/203/final>
* NIST IR 8547, *Transition to Post-Quantum Cryptography Standards*: <https://nvlpubs.nist.gov/nistpubs/ir/2026/NIST.IR.8547.pdf>
* GnuPG release announcements: [2.5.0](https://lists.gnupg.org/pipermail/gnupg-announce/2024q3/000484.html) · [2.5.19](https://lists.gnupg.org/pipermail/gnupg-announce/2026q2/000504.html) · [2.5.24](https://lists.gnupg.org/pipermail/gnupg-announce/2026q3/000516.html)
* GnuPG manual, `--quick-generate-key` and `--allow-9980`: <https://gnupg.org/documentation/manuals/gnupg/>
* A friendly comparison of PQC support across OpenPGP tools (GpgFrontend docs): <https://gpgfrontend.bktus.com/guides/post-quantum/>
* ML-KEM background: <https://en.wikipedia.org/wiki/ML-KEM>
