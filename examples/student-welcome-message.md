# Example welcome message to send each student

Copy, fill in the `<...>` parts, and send it. If you're running the optional S3 Dead Drop, attach that student's
`admin/out/<name>.env` and send it **privately** (DM or email), never in a shared channel.

---

**Subject: The Cipher Guild wants you (GPG mentoring session, `<date>`)**

Hi `<name>`,

You've been recruited to the Cipher Guild. In our session on `<date>` you'll forge your own OpenPGP key, swap
encrypted and signed messages with a partner, and break the Guildmaster's sealed scroll, if you can spot the impostor.

**Before the session (10 minutes)**

1. Get the code: `git clone <repo-url>` (or download the ZIP from the repo page), then `cd gpg-from-scratch`.
2. Install GnuPG 2.5: `make prereqs` (Windows: set up WSL2 first; steps are in the README). We use post-quantum keys, which
   need GnuPG 2.5+. On Linux/WSL this builds it from source (~5 minutes), so please do it **before** the session.
3. Run `make setup`, then `make check`. You should see ✅.
4. Decide which email you want on your key. A real one if you'd like to keep using it (e.g. for signed Git commits),
   a throwaway like `you@example.com` if it's just practice.

Please **don't** generate your key in advance. We'll do it together.

`<If running Quest 7:>` **Your S3 Dead Drop keys (attached: `<name>.env`)**: these are secret. Don't forward them
or paste them in chat. You'll use them in Quest 7; they stop working at `<expiry>`.

**Bring:** a laptop, and a partner (or we'll pair you up).

Questions? `<your Slack channel / email>`

`<your name>`, Guildmaster
