# 🤝 Quest 3: The handshake

> *In the Guild, trust is never assumed. It's checked, character by character, face to face. Find a partner. You're about to vouch for each other.*

**You'll learn:** how to share your public key, how to import someone else's, and the single most important habit in OpenPGP: **verifying the fingerprint through a second channel** before you trust a key.

## 3.1 Export your public key

```bash
source .env
gpg --armor --export $STUDENT_EMAIL > out/$STUDENT.pub.asc
cat out/$STUDENT.pub.asc
```

`-----BEGIN PGP PUBLIC KEY BLOCK-----`. That's the shareable half. Post it, email it, print it on a T-shirt: it's *meant* to be public.

> 🚨 If that file says `PRIVATE KEY BLOCK`, you used `--export-secret-keys`. Delete it and try again. (`make verify-handshake` checks for this.)

## 3.2 Swap keys with your partner

Send your `out/<name>.pub.asc` to your partner any way you like: Slack/Teams DM, email, AirDrop, a USB stick, or the [S3 Dead Drop](7-deaddrop.md) if your class has one. Save theirs in `out/` too.

Peek inside **before** importing (it's a good habit with any file from the internet):

```bash
gpg --show-keys out/<partner>.pub.asc
gpg --import out/<partner>.pub.asc
gpg --list-keys
```

## 3.3 The fingerprint ceremony 🎤

Here's the problem: **you have no idea who made that key.** Anyone could have generated a key with your partner's name and email and slipped it into that DM. Encrypting to it would send your secrets to the attacker.

So you check the fingerprint **through a different channel** than the one the key came over: in person, on a video call, or over the phone.

1. Your partner runs `make whoami` and **reads their fingerprint out loud**.
2. You run `gpg --fingerprint <partner-email>` and follow along, group by group.
3. Swap roles.

```
76B4 BF0A 5393 3FF3 5FDA  9575 E063 B97B 022E 18C5
```

Every character must match. (In real life many people compare just the last 16 characters. Today, do the whole thing.)

## 3.4 Vouch for their key (local signature)

Once the fingerprints match, record that fact by **signing their key**:

```bash
gpg --lsign-key <partner-email>
```

GnuPG shows the fingerprint one more time and asks `Really sign? (y/N)`. Answer `y` and enter your passphrase.

`lsign` = *local* signature: it tells **your** GnuPG "I checked this one", but it won't be exported if you share their key. (`--sign-key`, without the `l`, makes a public certification other people can see. That's how the "web of trust" works. See [CONCEPTS](../docs/CONCEPTS.md).)

```bash
gpg --list-keys <partner-email>        # [unknown] became [  full  ]
```

## 🏁 Check

```bash
make verify-handshake
```

🏅 **Trusted Hands**, plus 🔮 rune fragment 3.

<details><summary>🤔 Think about it</summary>

* Your partner's key arrived over Slack. Why is reading the fingerprint *over Slack* not good enough?
* If a key server or a shared bucket hands you a key with your boss's name on it, what do you actually know?
* What's the difference between *trusting a key* (validity) and *trusting a person to vouch for others* (ownertrust)? Try `gpg --edit-key <partner-email>` then `trust` (and then `quit` without changing anything).
</details>

➡️ [Quest 4: Secret courier](4-courier.md)
