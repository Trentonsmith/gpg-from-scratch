# 🔨 Quest 1: Forge your key

> *The Guild's smithy is hot. Every member forges exactly one master key, and nobody, not even the Guildmaster, ever holds it but you.*

**You'll learn:** what a key pair is, why there are really two (or more) keys inside, what a fingerprint is, and how to pick a passphrase and an expiry date.

## 1.1 Look before you forge

```bash
source .env                # $STUDENT and $STUDENT_EMAIL, from make setup
gpg --version              # 2.2 or newer
gpg --list-secret-keys     # probably empty. That's about to change
```

## 1.2 Forge it

```bash
gpg --full-generate-key
```

Answer the prompts like this:

| Prompt | Answer | Why |
|---|---|---|
| *Please select what kind of key you want* | **ECC (sign and encrypt)**, the default on GnuPG 2.3+. On 2.2 pick `(9) ECC and ECC` | Modern elliptic-curve crypto: small, fast keys. (RSA 4096 is fine too, just bulkier) |
| *Please select which elliptic curve* | **Curve 25519** (the default) | Widely supported, hard to get wrong |
| *Key is valid for?* | **`2y`** | An expiry is a dead-man's switch: if you lose the key, it stops being trusted on its own. You can extend it any time before it lapses |
| *Real name* | your name (or your guild name) | |
| *Email address* | **exactly** the `STUDENT_EMAIL` from your `.env` | the checks look your key up by email |
| *Comment* | leave blank | comments mostly cause confusion |

Then you'll be asked for a **passphrase**. This is what protects your private key if someone copies the file off your laptop.

> 🔐 **Passphrase tips.** Long beats clever. Four or five random words (`correct horse battery staple` style) is great. Store it in your password manager. There is no "forgot my passphrase" button, by design.

GnuPG may ask you to wiggle the mouse "to generate entropy". Wiggle away.

## 1.3 Inspect your creation

```bash
gpg --list-secret-keys --keyid-format=long $STUDENT_EMAIL
```

You'll see something like:

```
sec   ed25519/E063B97B022E18C5 2026-12-16 [SC] [expires: 2028-12-15]
      76B4BF0A53933FF35FDA9575E063B97B022E18C5
uid                 [ultimate] Alice <alice@example.com>
ssb   cv25519/DD62B702338E86BD 2026-12-16 [E] [expires: 2028-12-15]
```

| Line | Meaning |
|---|---|
| `sec ... [SC]` | your **primary key**: it **S**igns and **C**ertifies (vouches for other keys and for your own subkeys) |
| the long hex line | your **fingerprint**: 40 hex characters that uniquely identify this key. This is your key's real name |
| `uid` | the name and email *attached* to the key. Anyone can type any name; that's why fingerprints matter |
| `ssb ... [E]` | an **encryption subkey**. People encrypt to this one. It's a separate key, so it can be rotated without changing your identity |
| `[ultimate]` | you trust this key completely, because it's yours |

Get your fingerprint in a readable form (you'll read it aloud in Quest 3):

```bash
gpg --fingerprint $STUDENT_EMAIL
make whoami
```

## 1.4 Where did it go?

```bash
ls ~/.gnupg
ls ~/.gnupg/private-keys-v1.d      # your private keys, encrypted with your passphrase
ls ~/.gnupg/openpgp-revocs.d       # 👀 GnuPG already made you an emergency revocation certificate (Quest 2)
```

Your key lives in `~/.gnupg`, **not** in this repo. Good: git can never accidentally publish it.

## 🏁 Check

```bash
make verify-forge
```

🏅 **Keysmith**, plus your first 🔮 **rune fragment**. Write it down!

<details><summary>🤔 Think about it</summary>

* Why does the key have *two* parts (`sec` and `ssb`) instead of one?
* If someone steals your laptop, what stands between them and your private key?
* What happens on the expiry date if you do nothing? What if you run `gpg --quick-set-expire <fingerprint> 2y` the week before?
</details>

➡️ [Quest 2: Insure it](2-insure.md)
