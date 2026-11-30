# Publishing to the official MCP Registry

Publishes the hosted Webz.io MCP servers to
[registry.modelcontextprotocol.io](https://registry.modelcontextprotocol.io)
under the `io.webz` namespace.

Why it matters: the official registry is the upstream source for MCP
aggregators and client directories (PulseMCP, Glama, and others ingest it), so
one publish propagates everywhere.

## Servers

Every server is reached through the gateway, `https://mcp.webz.io/<path>/mcp`.
Each has its own folder, `<name after io.webz/>/server.json`.

| Registry name | MCP URL |
|---------------|---------|
| `io.webz/webz` | `https://mcp.webz.io/mcp` |
| `io.webz/breaches` | `https://mcp.webz.io/breaches/mcp` |
| `io.webz/cookies` | `https://mcp.webz.io/cookies/mcp` |
| `io.webz/nhi` | `https://mcp.webz.io/nhi/mcp` |
| `io.webz/dark-web-answers` | `https://mcp.webz.io/dark-web-answers/mcp` |
| `io.webz/news-search` | `https://mcp.webz.io/news-search/mcp` |
| `io.webz/news` | `https://mcp.webz.io/news/mcp` |
| `io.webz/blogs` | `https://mcp.webz.io/blogs/mcp` |
| `io.webz/forums` | `https://mcp.webz.io/forums/mcp` |
| `io.webz/seg-news` | `https://mcp.webz.io/news-segmentation/mcp` |
| `io.webz/seg-blogs` | `https://mcp.webz.io/blogs-segmentation/mcp` |
| `io.webz/seg-forums` | `https://mcp.webz.io/forums-segmentation/mcp` |
| `io.webz/news-answers` | `https://mcp.webz.io/news-answers/mcp` |

A registry name cannot be renamed, so the three `seg-*` names stay although
their gateway paths are `*-segmentation`. The registry caps `description` at
100 characters.

## What is in this folder

| File | Purpose | Commit? |
|------|---------|---------|
| `*/server.json` | Registry metadata, one file per server | Yes |
| `key.pem` | Ed25519 private key that proves ownership of `webz.io` | **No** (gitignored) |
| `mcp-registry-auth.txt` | Public-key proof record derived from `key.pem` | Yes |

## One-time setup: domain verification

The `io.webz/*` names require proving control of `webz.io`.
Two options; DNS is standard.

### Option A: DNS TXT record (recommended)

Ask whoever manages DNS for `webz.io` to add this TXT record **on the apex**
(`webz.io`, not a subdomain or selector — SPF-style placement):

```
webz.io. IN TXT "v=MCPv1; k=ed25519; p=<public key from mcp-registry-auth.txt>"
```

The exact value is the contents of `mcp-registry-auth.txt`. The record must
stay in place for future publishes (version bumps), so treat it as permanent.

### Option B: well-known file

Serve the contents of `mcp-registry-auth.txt` at
`https://webz.io/.well-known/mcp-registry-auth` (content type `text/plain`).

> The current keypair was generated on 2026-11-02 with OpenSSL 3.0 (Ed25519),
> replacing the 2026-09-16 key, which was lost. Keep a copy of `key.pem` in the
> team secrets store. If it is lost or leaked, regenerate with
> `openssl genpkey -algorithm Ed25519 -out key.pem`, refresh
> `mcp-registry-auth.txt` with
> `printf 'v=MCPv1; k=ed25519; p=%s' "$(openssl pkey -in key.pem -pubout -outform DER | tail -c 32 | base64)" > mcp-registry-auth.txt`,
> and replace (not add) the TXT record.

## Publish

From this directory, with `key.pem` in it, once the TXT record has propagated
(`dig +short TXT webz.io` should show the `v=MCPv1` record that matches
`mcp-registry-auth.txt`):

```bash
# 1. Login (proves domain ownership by signing with key.pem)
PRIVATE_KEY="$(openssl pkey -in key.pem -noout -text | grep -A3 'priv:' | tail -n +2 | tr -d ' :\n')"
mcp-publisher login dns --domain webz.io --private-key "${PRIVATE_KEY}"

# 2. Publish the servers whose server.json changed
for dir in news-search news blogs forums seg-news seg-blogs seg-forums news-answers; do
  (cd "$dir" && mcp-publisher publish)
done

# 3. Verify
curl -s "https://registry.modelcontextprotocol.io/v0/servers?search=io.webz"
```

If using Option B, replace step 1 with
`mcp-publisher login http --domain webz.io --private-key "${PRIVATE_KEY}"`.

## Updating a listing

A published version cannot be changed. Bump `version` in that server's
`server.json` and run `mcp-publisher publish` from its directory again (login
is cached, but re-login with the same key works any time). Validate first with
`mcp-publisher validate`.

## Notes

- GitHub auth is not an option for the org namespace: it requires the
  **Owner** role in the `Webhose` GitHub org, and it would also force the
  unbranded name `io.github.<user>/...`. Domain auth additionally satisfies
  the registry rule that a remote URL's host must fall under the verified
  domain (`*.webz.io` ⊂ `webz.io`).
- Install `mcp-publisher` from the
  [registry releases page](https://github.com/modelcontextprotocol/registry/releases).
