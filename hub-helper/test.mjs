// Tests for the sign-in helper. Needs Node 20 or later and nothing else:
//   node hub-helper/test.mjs
// GitHub is never called: its token endpoint is replaced by a stand-in.
import assert from "node:assert/strict";
import worker from "./worker.js";

const env = { GITHUB_CLIENT_ID: "Iv1.test", GITHUB_CLIENT_SECRET: "s3cret", HUB_RETURNS: "https://kutiman.github.io/project-moses/" };
const H = "https://helper.example";
const HUB = "https://kutiman.github.io/project-moses/proposals/";
const NONCE = "abcdefghijklmnop1234";
let sent = null;
globalThis.fetch = async (url, init) => {
  sent = { url, body: JSON.parse(init.body) };
  if (sent.body.code === "bad") return new Response(JSON.stringify({ error: "bad_verification_code" }), { status: 200 });
  return new Response(JSON.stringify({ access_token: "ghu_token", expires_in: 28800 }), { status: 200 });
};
const get = (path, cookie) => worker.fetch(new Request(H + path, { headers: cookie ? { Cookie: cookie } : {} }), env);
const q = encodeURIComponent;

// Starting: a page of the Hub goes to GitHub with a state, and the state is kept in a cookie.
let r = await get(`/login?return=${q(HUB)}&nonce=${NONCE}`);
assert.equal(r.status, 302);
const to = new URL(r.headers.get("Location"));
assert.equal(to.origin + to.pathname, "https://github.com/login/oauth/authorize");
assert.equal(to.searchParams.get("client_id"), "Iv1.test");
assert.equal(to.searchParams.get("redirect_uri"), H + "/callback");
const state = to.searchParams.get("state");
const cookie = r.headers.get("Set-Cookie").split(";")[0];
assert.match(r.headers.get("Set-Cookie"), /HttpOnly; Secure; SameSite=Lax/);

// Refused: any page that is not the Hub, a look-alike address, or no nonce.
for (const bad of ["https://evil.example/", "https://kutiman.github.io/project-moses.evil/", "https://kutiman.github.io/other/", "https://user:pw@kutiman.github.io/project-moses/", "javascript:alert(1)"]) {
  assert.equal((await get(`/login?return=${q(bad)}&nonce=${NONCE}`)).status, 400, bad);
}
assert.equal((await get(`/login?return=${q(HUB)}`)).status, 400);

// Coming back: the code is swapped with the secret, and the token goes to the Hub page in the fragment.
r = await get(`/callback?code=good&state=${q(state)}`, cookie);
assert.equal(r.status, 302);
assert.equal(sent.body.client_secret, "s3cret");
const back = new URL(r.headers.get("Location"));
assert.equal(back.origin + back.pathname, HUB);
const f = new URLSearchParams(back.hash.slice(1));
assert.equal(f.get("hub-token"), "ghu_token");
assert.equal(f.get("hub-nonce"), NONCE);
assert.equal(f.get("hub-expires"), "28800");
assert.match(r.headers.get("Set-Cookie"), /Max-Age=0/);

// A state that does not match the cookie, or no cookie at all, is refused and GitHub is not asked.
sent = null;
assert.equal((await get(`/callback?code=good&state=other`, cookie)).status, 400);
assert.equal((await get(`/callback?code=good&state=${q(state)}`)).status, 400);
assert.equal(sent, null);

// The person said no on GitHub, or the code was bad: back to the Hub, with no token.
r = await get(`/callback?error=access_denied&state=${q(state)}`, cookie);
assert.equal(new URL(r.headers.get("Location")).hash, "#hub-signin=refused");
r = await get(`/callback?code=bad&state=${q(state)}`, cookie);
assert.equal(new URL(r.headers.get("Location")).hash, "#hub-signin=failed");

assert.equal((await get("/")).status, 200);
assert.equal((await get("/other")).status, 404);
console.log("hub-helper: all tests pass");
