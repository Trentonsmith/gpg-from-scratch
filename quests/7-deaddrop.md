# 🪣 Quest 7 (optional): The S3 Dead Drop

> *Spies don't hand over secrets in person. They leave them in a hollow tree that anyone could look inside. The trick is that nobody else can read what they find.*

**You'll learn:** that with OpenPGP you can safely store and share secrets on storage you **don't** trust, like a cloud bucket the whole class can read. You'll also learn what encryption *doesn't* hide.

> Only if your instructor set this up. You'll get a small file with AWS keys and the bucket name. **Those keys ARE secret.**

## 7.1 Setup

```bash
make prereqs WITH_AWS=1                    # installs the AWS CLI
cat ~/Downloads/<name>.env >> .env         # the lines your instructor sent you, then delete the download
source .env
aws s3 ls s3://$DEADDROP_BUCKET/           # you can see the bucket
```

What your keys can do: **read everything** in the bucket, upload *your* public key to `keys/<you>.pub.asc`, and leave files under `drop/`. That's it. And they stop working after class.

## 7.2 A shared key directory

```bash
make drop-key             # uploads out/<you>.pub.asc to keys/
make drop-keys            # downloads everyone's public keys to out/s3-keys/
ls out/s3-keys/
```

Convenient! But ask yourself: **who put each file there?** (Hint: your keys can only write *your own* `keys/<name>.pub.asc`… but in the real world a key directory rarely has that guarantee.) Same rule as always: import, then check the fingerprint **with that person** before you `lsign`.

## 7.3 Leave a drop for someone new

Pick a classmate who **isn't** your Quest 3 partner. Import their key from `out/s3-keys/`, do the fingerprint ceremony with them, `lsign` it, then:

```bash
echo "Dead drop test from $STUDENT. The owl flies at noon." > out/drop.txt
gpg --sign --encrypt --armor -r <their-email> -r $STUDENT_EMAIL --output out/drop.asc out/drop.txt
make drop-send FILE=out/drop.asc TO=<their guild name>
```

Try `make drop-send FILE=out/drop.txt TO=...` (the **plain** file). The helper refuses: the whole class can read the bucket.

## 7.4 Check your inbox

```bash
make drop-inbox
gpg --decrypt out/inbox/<file>
make verify-courier FILE=out/inbox/<file>    # works here too
```

## 7.5 Snoop (it's allowed!)

Everyone can read everything, so go ahead:

```bash
aws s3 ls s3://$DEADDROP_BUCKET/drop/ --recursive
aws s3 cp s3://$DEADDROP_BUCKET/drop/<someone-else>/<file> /tmp/snoop.asc
gpg --decrypt /tmp/snoop.asc          # gpg: decryption failed: No secret key
gpg --list-packets /tmp/snoop.asc     # ...but you CAN see the recipients' key IDs
```

What did you learn **without** decrypting anything? Who sent to whom (from the folder and file names), when, how big, and which keys can open it. That's **metadata**, and encryption doesn't hide it. Real-world systems hide it with extra layers (or `gpg --throw-keyids`, look it up!).

<details><summary>🤔 Think about it</summary>

* Your instructor (the bucket owner) can read every file too. Does that matter?
* S3 also encrypts everything "at rest". How is that different from what you just did? Who holds the keys in each case?
* When would you choose OpenPGP files on shared storage over a "secure" sharing app?
</details>

➡️ [Side quests](side-quests.md)
