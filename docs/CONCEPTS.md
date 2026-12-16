# Concepts: OpenPGP in ten minutes

## PGP, OpenPGP, GnuPG, gpg?

* **PGP** ("Pretty Good Privacy") was the original 1991 program by Phil Zimmermann, now a commercial product.
* **OpenPGP** is the open standard it became (RFC 4880, updated by RFC 9580 in 2024).
* **GnuPG** (GNU Privacy Guard) is the free, open-source implementation of OpenPGP. Its command is `gpg`. This lab needs version 2.5+ (post-quantum).

People say "PGP key", "GPG key" and "OpenPGP key" interchangeably.

## Two keys, two jobs

| | Public key 🔓 | Private (secret) key 🔐 |
|---|---|---|
| Who has it | everyone | only you |
| Used to **encrypt** | others encrypt *to you* with it | you decrypt with it |
| Used to **sign** | others verify your signatures with it | you sign with it |

> **Encrypt with *their* public key. Sign with *your* private key.**

Encryption gives **confidentiality** (only the recipient can read it). Signing gives **integrity** (not modified) and **authenticity** (it was made by that key). They're independent: you can sign without encrypting (Quest 5), encrypt without signing (don't), or both (Quest 4).

## What's inside "your key"

A key is really a bundle:

```
pub  ed25519  [SC]   primary key: your identity. Signs, and Certifies (signs keys)
uid  Alice <alice@example.com>   a name/email, bound to the primary key by a self-signature
sub  ky768_cv25519 [E]  encryption subkey: what people actually encrypt to (post-quantum Kyber + X25519)
```

Subkeys can be added, expired and revoked without changing your identity. Professionals keep the primary key offline and only subkeys on their laptop (side quests).

## Fingerprints

The **fingerprint** is a hash of the primary public key: 40 hex characters (v4 keys). It's the only thing that really identifies a key. The **key ID** is the last 16 (long) or 8 (short) characters of it. Short IDs are trivially forged; don't rely on them.

The **name and email on a key are just text** the key's creator typed. Anyone can make a key claiming to be anyone (Quest 6). So:

> **Verify the fingerprint over a second channel** (in person, a call, a business card, a slide) before trusting a key that arrived over the first channel (email, chat, a repo, a bucket).

## Validity and trust

GnuPG tracks two different things about other people's keys:

* **Validity**: *"Is this key really Bob's?"* Shown as `[unknown]`, `[marginal]`, `[full]`, `[ultimate]`. A key becomes `[full]` when you (or people you trust) have signed it.
* **Ownertrust**: *"Do I trust Bob to verify other people's keys carefully?"* Set with `gpg --edit-key bob` → `trust`. Used by the **web of trust**: if you fully trust Bob, keys Bob has signed become valid for you too.

`--lsign-key` makes a *local* signature (affects only you). `--sign-key` makes an exportable one others can see when you share Bob's key back. In class we use `lsign` so nobody accidentally publishes signatures over practice keys.

## Hybrid encryption (why it's fast)

Public-key crypto is slow and only works on small data. So `gpg --encrypt`:

1. generates a random **session key**,
2. encrypts your file with it using fast symmetric crypto (AES),
3. encrypts the session key to each recipient's public key (one small packet per `--recipient`).

That's why adding yourself as a recipient costs almost nothing, and why `gpg --list-packets` shows one `pubkey enc packet` per recipient.

## Revocation and expiry

* **Expiry** is a safety net: if you lose the key, it eventually stops being used. You can extend it any time before (or even after) it expires, as long as you still have the private key.
* **Revocation** is the emergency brake: a signed "this key is dead" statement. Make it in advance (Quest 2) because you can't make one without the private key or passphrase.

## What OpenPGP does NOT hide

* **Metadata**: who the recipients are (key IDs), file sizes, timestamps, and for email the subject line and addresses.
* **Anything after it's decrypted**: once your partner opens it, it's plaintext on their machine.
* **A compromised endpoint**: malware on your laptop can read what you type, including your passphrase.

## Post-quantum

Quantum computers would break RSA and elliptic-curve crypto, and encrypted messages recorded today could be decrypted then ("harvest now, decrypt later"). GnuPG 2.5 adds **Kyber / ML-KEM** encryption subkeys, combined with a classic curve (`ky768_cv25519`). This lab uses them for all encryption. Signatures are still classic (Ed25519). Full story and references: [POST-QUANTUM.md](POST-QUANTUM.md).

## Armor

`--armor` (`-a`) wraps binary OpenPGP data in base64 text with `-----BEGIN PGP ...-----` lines, so it survives email and chat. `.asc` = armored, `.gpg`/`.pgp`/`.sig` = usually binary.
