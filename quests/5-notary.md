# 🖋️ Quest 5: The notary

> *Not everything is secret. The Guild's oath is posted on the great hall's door for all to read. But every member signs it, and anyone can check that nobody changed a word.*

**You'll learn:** signing without encrypting. This is the most common real-world use of OpenPGP: software releases, Linux packages, Git commits and security advisories are all *signed*, not encrypted.

## 5.1 Write your oath

```bash
source .env
cat > out/oath.txt <<EOF
I, $STUDENT, swear to guard my private key,
to check fingerprints before I trust,
and to never commit my vault to git.
EOF
```

## 5.2 Detached signature

The file stays exactly as it is; the signature goes in a separate file next to it. This is how software downloads are signed (`something.tar.gz` + `something.tar.gz.sig`).

```bash
gpg --detach-sign out/oath.txt          # creates out/oath.txt.sig
gpg --verify out/oath.txt.sig out/oath.txt
```

`Good signature from "<you>" [ultimate]` ✅

## 5.3 Try to cheat 😈

```bash
echo "P.S. I also promise to give Bob my lunch money." >> out/oath.txt
gpg --verify out/oath.txt.sig out/oath.txt
```

`BAD signature`. One added line, and the signature no longer matches. Change a single comma and the same thing happens. That's the whole point.

Put it back: delete the P.S. line (or rewrite the oath) and **re-sign**:

```bash
gpg --detach-sign --yes out/oath.txt
gpg --verify out/oath.txt.sig out/oath.txt
```

## 5.4 Clear-signed (human readable)

For a message you'll paste somewhere public, like a forum, an email or an issue:

```bash
gpg --clearsign --output out/announcement.asc - <<< "The Guild meets Thursday. Bring your fingerprint."
cat out/announcement.asc
```

Readable text with the signature wrapped around it. Send it to your partner and have them run `gpg --verify announcement.asc`.

## 5.5 Get your partner to notarize you

Send your partner `out/oath.txt` **and** `out/oath.txt.sig`. They run:

```bash
gpg --verify oath.txt.sig oath.txt
```

They see `Good signature ... [full]` because they verified your key in Quest 3. Anyone who *hasn't* sees the same "Good signature" with a ⚠️ warning that the key isn't certified. Remember that warning. It's important in Quest 6.

## 🏁 Check

```bash
make verify-notary
```

🏅 **Notary**, plus 🔮 rune fragment 5, the last one. You should now have all five.

<details><summary>🤔 Think about it</summary>

* A signature proves the file wasn't changed *since it was signed*. What does it **not** prove?
* GnuPG publishes signed releases. How would you check that the `gnupg` you downloaded is genuine? (Side quests.)
* Git can sign every commit with this key. Why might a company require that? (Side quests: get the green **Verified** badge on GitHub.)
</details>

➡️ [Quest 6: The Guildmaster's scroll](6-scroll.md)
