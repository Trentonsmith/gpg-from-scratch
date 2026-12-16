# 📨 Quest 4: Secret courier

> *Every courier gets the same briefing: a message nobody else can read, sealed so the recipient knows it's really from you, and handed over in the open. Let anyone intercept it. It won't help them.*

**You'll learn:** encrypting to someone's public key, signing with your private key, doing both at once, and decrypting + verifying what you receive. Messages *and* files.

## 4.1 Write a secret

```bash
source .env
cat > out/to-partner.txt <<'EOF'
The eagle lands at midnight. Bring snacks.
(Make up your own secret: a riddle, a meme, a recommendation.)
EOF
```

## 4.2 Encrypt and sign it

```bash
gpg --sign --encrypt --armor \
    --recipient <partner-email> \
    --recipient $STUDENT_EMAIL \
    --output out/to-partner.asc out/to-partner.txt
```

| Flag | Meaning |
|---|---|
| `--sign` | sign with **your private key**, so they can prove it came from you (asks your passphrase) |
| `--encrypt` + `--recipient <partner>` | lock it with **their public key**, so only their private key can open it |
| `--recipient $STUDENT_EMAIL` | *also* lock it to yourself, or you couldn't read your own sent message! |
| `--armor` | ASCII text instead of binary, so it's safe to paste in chat or email |

(Short version: `gpg -sea -r <partner-email> -r $STUDENT_EMAIL out/to-partner.txt`)

No warnings? Good. That means you verified your partner's key in Quest 3. (If you see *"There is no assurance this key belongs to the named user"*, go back and do the fingerprint ceremony.)

```bash
cat out/to-partner.asc        # gibberish. Exactly right
gpg --list-packets out/to-partner.asc    # 👀 what can an eavesdropper learn WITHOUT decrypting?
```

Two things to notice:

* `pubkey enc packet: version 3, algo 8`: **algo 8 is Kyber**. Each recipient's copy of the message key is wrapped with **post-quantum** ML-KEM + X25519. Someone recording this today can't decrypt it with a future quantum computer.
* The recipients' key IDs are visible. Encryption hides the *content*, not necessarily *who it's for*.

## 4.3 Hand it over in the open

Send `out/to-partner.asc` over the **least** private channel you have: the class channel, a public gist, the [S3 Dead Drop](7-deaddrop.md). That's the point: it doesn't matter who sees it.

## 4.4 Open what you received

Save your partner's message as, say, `out/from-partner.asc`:

```bash
gpg --decrypt out/from-partner.asc
```

Look at the bottom of the output:

```
gpg: Good signature from "Bob <bob@example.com>" [full]
```

✅ `encrypted with ky768_cv25519 key` = post-quantum encryption. ✅ *Good signature* = untampered and signed by that key. ✅ `[full]` = it's a key you verified. You now know **who** sent it, and that nobody changed a byte on the way.

(The signature itself is classic Ed25519. GnuPG has no post-quantum signatures yet. See [POST-QUANTUM.md](../docs/POST-QUANTUM.md) for why that's less urgent.)

## 4.5 Now a file

Pick any file (a photo, a PDF), encrypt it for your partner, and leave out `--armor` (binary is smaller):

```bash
gpg --sign --encrypt -r <partner-email> -r $STUDENT_EMAIL --output out/photo.jpg.gpg ~/Pictures/some-photo.jpg
```

They open it with:

```bash
gpg --output photo.jpg --decrypt out/photo.jpg.gpg
```

> 💡 Bonus: `gpg --symmetric file` encrypts with a **passphrase** instead of a key. Handy for yourself, but then you have to share the passphrase somehow, which is the exact problem public keys solve.

## 4.6 The field kit, and the post-quantum gap 🧰

Not everyone you want to hear from has GnuPG installed. The Guild's field kit is a **single web page** that encrypts in the browser: [`web/encrypt.html`](../web/encrypt.html).

```bash
make field-kit        # opens web/encrypt.html in your browser (or just double-click the file)
```

**Try it with your Guild key first.** Paste `out/<you>.pub.asc`. The page **refuses** it. Its encryption library (OpenPGP.js) doesn't support Kyber yet, so it can't see your post-quantum subkey. This is what a crypto migration really looks like: some tools are ready, some aren't, and you have to check.

**Now see it work with a classic practice key.** Make a throwaway, classic-only key in a drill keyring (like the Quest 2 fire drill), so your real key stays post-quantum:

```bash
export FIELD=$(mktemp -d)
gpg --homedir $FIELD --quick-generate-key "$STUDENT field kit <$STUDENT_EMAIL>" default default 1d
gpg --homedir $FIELD --armor --export $STUDENT_EMAIL > out/$STUDENT.classic.pub.asc
```

1. Your partner opens the page and loads `out/<you>.classic.pub.asc`.
2. The page shows that key's fingerprint. They check it against `gpg --homedir $FIELD --fingerprint` on your screen. **Same habit, different tool.**
3. They type a message, click **Encrypt**, then **Open in my email app** (or Gmail / Outlook), or **Copy** and paste it anywhere.
4. You save it as `out/from-browser.asc` and run `gpg --homedir $FIELD --decrypt out/from-browser.asc`.
5. Clean up: `gpgconf --homedir $FIELD --kill gpg-agent && rm -r $FIELD`

Look at the gpg output: `encrypted with cv25519` (classic, **not** post-quantum) and **no signature line**. The page can only encrypt, so you can read the message but can't prove who sent it. That's why it doesn't count for the badge below.

> 💡 The page has no network access at all (open your browser's dev tools and look at its Content-Security-Policy). It's one file you can email, put on a USB stick, or host anywhere. See [`web/README.md`](../web/README.md).

## 🏁 Check

Point the check at the encrypted message your partner sent you:

```bash
make verify-courier FILE=out/from-partner.asc
```

🏅 **Secret Courier**, plus 🔮 rune fragment 4.

<details><summary>🤔 Think about it</summary>

* Try `gpg --decrypt` on a message meant for someone *else* in class. What happens, and why?
* What if your partner had used `--encrypt` without `--sign`? What would you know, and what wouldn't you?
* Why encrypt to yourself too? What would happen if you didn't, and lost the plaintext?
* The browser page is convenient but classic-only. When is "classic but easy" good enough, and when isn't it?
* Under the hood, GnuPG encrypts your file with a random one-time key (fast symmetric crypto), then encrypts *that* key to each recipient. Why is that smarter than public-key encrypting the whole file? ([CONCEPTS](../docs/CONCEPTS.md))
</details>

➡️ [Quest 5: The notary](5-notary.md)
