# The Hub's sign-in helper

The Hub is plain pages on GitHub Pages. To let a person sign in with GitHub and then join, propose, vote and comment on the Hub itself, one step needs a secret that a public page cannot keep: swapping GitHub's one-time sign-in code for a token. This helper does that step and nothing else. Why it is built this way: [decision record 11](../decisions/0011-acting-on-the-hub.md).

- `worker.js`: the helper, for Cloudflare Workers. About 130 lines, no packages.
- `wrangler.toml`: its settings. The client secret is never written here.
- `test.mjs`: its tests. `node hub-helper/test.mjs` runs them, with no account and no network.

What it does, and does not do:

- It sends a person to GitHub to sign in, takes GitHub's answer, and sends the token back to the Hub page they came from, in the part of the address after `#`, which browsers never send to a server.
- It sends a token only to pages of the Hub (`HUB_RETURNS`), and only for a sign-in started in the same browser.
- It stores nothing and keeps no logs of its own. Everything a person does after signing in goes from their browser to GitHub directly.

## Switching it on

The creative director does this once. It takes about fifteen minutes. Steps 1, 4 and 6 need the director's own accounts, and the secret in step 5 is typed by the director, not by an agent.

### 1. A Cloudflare account

Sign up at <https://dash.cloudflare.com/sign-up>. The free plan is enough. Open **Workers & Pages** once, so that the account gets its `workers.dev` address.

### 2. Put the helper up

In a terminal, in the project folder:

```bash
cd hub-helper
npx wrangler login
npx wrangler deploy
```

The last command prints the helper's address, for example `https://project-moses-hub.<your-name>.workers.dev`. Keep it for the next steps.

### 3. Create the GitHub App

Open <https://github.com/settings/apps/new> and fill in:

| Field | Value |
|---|---|
| GitHub App name | `Project Moses Hub` (if the name is taken, add a word) |
| Homepage URL | `https://kutiman.github.io/project-moses/` |
| Callback URL | the helper's address from step 2, followed by `/callback` |
| Expire user authorization tokens | Leave it ticked |
| Request user authorization (OAuth) during installation | Leave it empty |
| Webhook, Active | Untick it |
| Repository permissions, Issues | **Read and write** |
| Every other permission | No access (Metadata, read-only, is added by GitHub) |
| Where can this GitHub App be installed? | Any account |

Press **Create GitHub App**. On the page that opens, copy the **Client ID**, then press **Generate a new client secret** and keep the secret for step 5. It is shown once.

"Any account" lets people outside the project sign in with the app. It does not let the app touch their repositories: it can act only where it is installed, and only for the person who is signed in.

### 4. Install the app on the project

On the app's page, choose **Install App**, then your account, then **Only select repositories**, and pick `project-moses`. This is what limits the app to this one project.

### 5. Give the helper the app's ID and secret

Put the Client ID into `wrangler.toml` as `GITHUB_CLIENT_ID`. Then, in the `hub-helper` folder:

```bash
npx wrangler secret put GITHUB_CLIENT_SECRET
```

Paste the secret when it asks. Then put the helper up again:

```bash
npx wrangler deploy
```

### 6. Tell the Hub where the helper is

Set `signin_helper` in `site-src/content/project.json` to the helper's address from step 2, with no `/callback`. When that change reaches the main branch, the Hub shows a **Sign in** button on every page.

## Trying it without the real helper

Build the Hub against any helper with `HUB_HELPER=<address> python3 site-src/build.py`. Without `HUB_HELPER` and without `signin_helper`, the Hub is built exactly as before: no script, and every action is a link to GitHub.

## Turning it off

Empty `signin_helper` in `site-src/content/project.json`. The Hub goes back to links to GitHub. Anyone can withdraw the app's access to their own account at <https://github.com/settings/apps/authorizations>.
