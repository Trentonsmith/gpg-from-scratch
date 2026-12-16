# 🗺️ Side quests

For members who want to keep their key and actually use it. No badges, just bragging rights.

## ✅ Signed Git commits (the green "Verified" badge)

```bash
gpg --list-secret-keys --keyid-format=long $STUDENT_EMAIL      # copy the fingerprint
git config --global user.signingkey <FINGERPRINT>
git config --global commit.gpgsign true
git config --global tag.gpgSign true
```

Your commits are signed with your **Ed25519** primary key (classic. GnuPG has no post-quantum signatures yet).

Then upload your **public** key (`gpg --armor --export $STUDENT_EMAIL`) to GitHub: **Settings → SSH and GPG keys → New GPG key**. Your key's email must match a verified email on your GitHub account. If GitHub rejects the key because of the post-quantum subkey (newer v5 key format), upload just the primary key: `gpg --armor --export '<FINGERPRINT>!'` (the `!` exports only that exact key). Make a commit, push, and look for **Verified** next to it. `git log --show-signature` shows it locally.

## 🔎 Verify a real software download

This is how you know a download wasn't swapped by a compromised mirror. GnuPG signs its own releases:

1. Download a release and its `.sig` from <https://gnupg.org/download/>.
2. Get the signing keys from <https://gnupg.org/signature_key.html> and compare the fingerprints listed there with what `gpg --show-keys` says.
3. `gpg --verify gnupg-*.tar.bz2.sig gnupg-*.tar.bz2`

Many projects do the same (Tails, Tor Browser, Debian, Bitcoin Core, Apache projects). Next time you see a `.asc` or `.sig` next to a download, you know what to do with it.

## 📇 Publish your key on keys.openpgp.org

```bash
gpg --keyserver hkps://keys.openpgp.org --send-keys <FINGERPRINT>
```

You'll get a verification email. Keyservers may not understand (and may drop) your post-quantum Kyber subkey. Check what others see with `gpg --keyserver hkps://keys.openpgp.org --recv-keys <FINGERPRINT>` in a throwaway `--homedir`. Once confirmed, people can find your key by email: `gpg --auto-key-locate keyserver --locate-keys you@example.com`. (Only publish a key you intend to keep! Practice keys should stay private.)

## ⏳ Extend your expiry

Put a calendar reminder a month before your key expires:

```bash
gpg --quick-set-expire <FINGERPRINT> 2y         # primary key
gpg --quick-set-expire <FINGERPRINT> 2y '*'     # all subkeys
```

Then re-export / re-publish your public key so others see the new date. Your fingerprint does **not** change.

## 🧾 Paper backup

`paperkey` (`brew install paperkey` / `apt install paperkey`) strips your secret key down to just the secret bits, small enough to print:

```bash
gpg --export-secret-keys <FINGERPRINT> | paperkey --output $VAULT/paperkey.txt
```

Print it, put it with your passport, delete the file.

## 🔑 Hardware keys (YubiKey, Nitrokey)

Check whether a token supports Kyber (post-quantum) subkeys before moving yours: many only support classic RSA/ECC, which would trade post-quantum encryption for hardware protection. For classic keys: move your subkeys onto a hardware token (`gpg --edit-key <FINGERPRINT>` → `keytocard`) and the private key physically can't be copied off your laptop. Pair this with an **offline primary key** (kept only in your vault) and you have the setup security professionals use. Read the [drduh YubiKey guide](https://github.com/drduh/YubiKey-Guide) when you're ready.

## ✉️ Encrypted email

Thunderbird has OpenPGP built in (**Account Settings → End-To-End Encryption**). Check whether your Thunderbird version understands GnuPG's Kyber subkeys before relying on it for post-quantum email. Otherwise use `gpg` + copy/paste, which you already know.

## ⚛️ Go bigger: ML-KEM-1024

For a stronger post-quantum margin, add a `ky1024_cv448` subkey (ML-KEM-1024 + X448): `gpg --quick-add-key <FINGERPRINT> ky1024_cv448 encr 2y`. gpg uses the newest encryption subkey. Re-export and re-share your public key afterwards. Read [POST-QUANTUM.md](../docs/POST-QUANTUM.md) for the IETF RFC 9980 alternative (`gpg --allow-9980`).

## 🔐 Passwords in OpenPGP

[`pass`](https://www.passwordstore.org) is a password manager that's just a folder of `gpg`-encrypted files in git. You already know how every piece of it works.
