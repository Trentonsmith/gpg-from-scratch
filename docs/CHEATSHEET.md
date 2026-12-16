# 🧾 GnuPG cheat sheet

`<id>` can be an email, a fingerprint, or a name fragment. Prefer fingerprints in scripts.

## Your keys
| Do | Command |
|---|---|
| Make a **post-quantum** key (the lab's standard) | `gpg --quick-generate-key "Name <me@x.com>" ed25519 cert,sign 2y` then `gpg --quick-add-key <fpr> ky768_cv25519 encr 2y` |
| PQC shortcut (Brainpool + Kyber) | `gpg --quick-generate-key "Name <me@x.com>" pqc default 2y` |
| Make a classic key | `gpg --quick-generate-key "Name <me@x.com>" default default 2y` |
| Is my gpg post-quantum capable? | `gpg --version` lists `Kyber` under *Pubkey* (GnuPG 2.5+) |
| List your secret keys | `gpg -K --keyid-format=long` |
| Show your fingerprint | `gpg --fingerprint me@x.com` |
| Add an email | `gpg --quick-add-uid <fpr> "Name <other@x.com>"` |
| Extend expiry | `gpg --quick-set-expire <fpr> 2y` and `gpg --quick-set-expire <fpr> 2y '*'` |
| Change passphrase | `gpg --change-passphrase <id>` |
| Revocation certificate | `gpg --output revoke.asc --generate-revocation <id>` |
| Back up secret key | `gpg --armor --export-secret-keys --output secret.asc <id>` |
| Restore | `gpg --import secret.asc` |

## Other people's keys
| Do | Command |
|---|---|
| Export your public key | `gpg --armor --export <id> > me.pub.asc` |
| Peek at a key file | `gpg --show-keys file.asc` |
| Import | `gpg --import file.asc` |
| List public keys | `gpg -k` |
| Verify + vouch (local) | `gpg --fingerprint <id>` **compare out loud**, then `gpg --lsign-key <id>` |
| Delete a key | `gpg --delete-keys <fpr>` |
| Fetch from keys.openpgp.org | `gpg --keyserver hkps://keys.openpgp.org --recv-keys <fpr>` |

## Encrypt / decrypt
| Do | Command |
|---|---|
| Encrypt + sign (text) | `gpg -sea -r them@x.com -r me@x.com file.txt` → `file.txt.asc` |
| Encrypt + sign (binary) | `gpg -se -r them@x.com -r me@x.com -o file.gpg file` |
| Encrypt with a passphrase | `gpg -c file` |
| Decrypt (+ verify) | `gpg -d file.asc` or `gpg -o out -d file.gpg` |
| What's inside (no decryption) | `gpg --list-packets file.asc` |

## Sign / verify
| Do | Command |
|---|---|
| Detached signature | `gpg --detach-sign file` → `file.sig` (add `-a` for `file.asc`) |
| Verify detached | `gpg --verify file.sig file` |
| Clear-signed text | `gpg --clearsign msg.txt` → `msg.txt.asc` |
| Verify clear-signed | `gpg --verify msg.txt.asc` |
| Sign Git commits | `git config --global user.signingkey <fpr>; git config --global commit.gpgsign true` |

## Reading the output
| You see | It means |
|---|---|
| `Good signature from "X" [full]` / `[ultimate]` | untampered, signed by a key you verified ✅ |
| `Good signature from "X" [unknown]` + `WARNING: not certified` | untampered, but **you don't know who X really is** ⚠️ |
| `BAD signature` | the file or signature was changed 🚨 |
| `No secret key` | not encrypted to any key you have |
| `encrypted with ky768_cv25519 key` | post-quantum (Kyber + X25519) encryption ⚛️ |
| `Unusable public key` | often: you're on GnuPG 2.4 and the key's encryption subkey is post-quantum |
| `There is no assurance this key belongs to the named user` | you're encrypting to an unverified key |

## The agent
| Do | Command |
|---|---|
| Passphrase prompts not appearing | `export GPG_TTY=$(tty)` |
| Forget cached passphrases / restart agent | `gpgconf --kill gpg-agent` |
| Use a throwaway keyring | `gpg --homedir $(mktemp -d) ...` or `GNUPGHOME=/tmp/x gpg ...` |
