// The Hub's sign-in helper.
//
// The Hub is plain pages on GitHub Pages, which cannot keep a secret. Signing in
// with GitHub needs one step that does: swapping the one-time code GitHub gives
// for a token, using the app's client secret. This helper does that step and
// nothing else. It stores nothing, keeps no logs of its own and never sees what
// a person does on the Hub afterwards: the browser talks to GitHub directly.
//
//   GET /login?return=<a Hub page>&nonce=<random>   sends the person to GitHub
//   GET /callback?code=...&state=...                 GitHub sends them back here;
//                                                    the token goes back to the Hub
//                                                    page in the address's #fragment,
//                                                    which browsers never send to a server
//   GET /                                            says what this is
//
// Settings (wrangler.toml and `wrangler secret put`):
//   GITHUB_CLIENT_ID       the GitHub App's client ID
//   GITHUB_CLIENT_SECRET   the GitHub App's client secret (a secret)
//   HUB_RETURNS            where a token may be sent: addresses, separated by
//                          commas, that a return page must start with

const COOKIE = "hub_signin";

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (url.pathname === "/login") return login(url, env);
      if (url.pathname === "/callback") return await callback(request, url, env);
      if (url.pathname === "/") {
        return text("The sign-in helper of the Project Moses Hub. It swaps GitHub's sign-in code for a token and stores nothing.\n");
      }
      return text("Not here.\n", 404);
    } catch (e) {
      return text("The sign-in failed: " + (e && e.message ? e.message : "unknown error") + "\n", 500);
    }
  },
};

function allowedReturn(ret, env) {
  if (!ret) return false;
  let u;
  try { u = new URL(ret); } catch { return false; }
  if (u.username || u.password) return false;
  const prefixes = String(env.HUB_RETURNS || "").split(",").map((s) => s.trim()).filter(Boolean);
  // Compare against the address without its #fragment, which is ours to set.
  const bare = u.origin + u.pathname + u.search;
  return prefixes.some((p) => bare.startsWith(p));
}

function login(url, env) {
  const ret = url.searchParams.get("return") || "";
  const nonce = url.searchParams.get("nonce") || "";
  if (!allowedReturn(ret, env)) return text("That page is not part of the Hub.\n", 400);
  if (!/^[A-Za-z0-9_-]{16,128}$/.test(nonce)) return text("The sign-in was started without its check.\n", 400);
  const state = randomId();
  const authorize = new URL("https://github.com/login/oauth/authorize");
  authorize.searchParams.set("client_id", env.GITHUB_CLIENT_ID);
  authorize.searchParams.set("redirect_uri", url.origin + "/callback");
  authorize.searchParams.set("state", state);
  // The cookie ties GitHub's answer to this browser. It lives ten minutes.
  const value = btoa(JSON.stringify({ state, ret, nonce }));
  return new Response(null, {
    status: 302,
    headers: {
      Location: authorize.toString(),
      "Set-Cookie": `${COOKIE}=${value}; Path=/callback; Max-Age=600; HttpOnly; Secure; SameSite=Lax`,
      "Cache-Control": "no-store",
    },
  });
}

async function callback(request, url, env) {
  const saved = readCookie(request.headers.get("Cookie") || "", COOKIE);
  let s;
  try { s = JSON.parse(atob(saved || "")); } catch { s = null; }
  if (!s || !s.state || s.state !== url.searchParams.get("state") || !allowedReturn(s.ret, env)) {
    return text("This sign-in could not be matched to one started from the Hub. Go back to the Hub and sign in again.\n", 400);
  }
  const back = new URL(s.ret);
  const clear = `${COOKIE}=; Path=/callback; Max-Age=0; HttpOnly; Secure; SameSite=Lax`;
  const code = url.searchParams.get("code");
  if (!code) {
    // The person said no on GitHub, or GitHub refused.
    back.hash = "hub-signin=refused";
    return redirect(back, clear);
  }
  const r = await fetch("https://github.com/login/oauth/access_token", {
    method: "POST",
    headers: { Accept: "application/json", "Content-Type": "application/json", "User-Agent": "project-moses-hub-helper" },
    body: JSON.stringify({
      client_id: env.GITHUB_CLIENT_ID,
      client_secret: env.GITHUB_CLIENT_SECRET,
      code,
      redirect_uri: url.origin + "/callback",
    }),
  });
  const t = await r.json().catch(() => ({}));
  if (!r.ok || !t.access_token) {
    back.hash = "hub-signin=failed";
    return redirect(back, clear);
  }
  // The token goes back in the #fragment. The Hub page checks the nonce it made,
  // keeps the token in the browser, and clears the address.
  const f = new URLSearchParams({ "hub-token": t.access_token, "hub-nonce": s.nonce });
  if (t.expires_in) f.set("hub-expires", String(t.expires_in));
  back.hash = f.toString();
  return redirect(back, clear);
}

function redirect(to, cookie) {
  return new Response(null, {
    status: 302,
    headers: { Location: to.toString(), "Set-Cookie": cookie, "Cache-Control": "no-store", "Referrer-Policy": "no-referrer" },
  });
}

function text(body, status = 200) {
  return new Response(body, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}

function readCookie(header, name) {
  for (const part of header.split(";")) {
    const [k, ...v] = part.trim().split("=");
    if (k === name) return v.join("=");
  }
  return null;
}

function randomId() {
  const b = new Uint8Array(24);
  crypto.getRandomValues(b);
  return btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
