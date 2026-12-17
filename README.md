# Webz.io plugin

[![M8ven Score](https://m8ven.ai/badge/mcp/webhose-webz-mcp-plugin-w26g79?v=7576d71261039c8d40d47b9d84ef8443)](https://m8ven.ai/mcp/webhose-webz-mcp-plugin-w26g79?s=readme)

Connects ChatGPT, Codex, Cursor and other MCP clients to Webz.io through one MCP server, `https://mcp.webz.io/mcp`:

- **Dark Web**: check whether accounts, session cookies and API keys or tokens of a domain your Webz.io account is
  authorized to monitor appear in data breaches or infostealer logs; look up known breaches by name; get direct answers
  to threat intelligence questions, with citations from dark web content.
- **Open Web**: search Webz.io's news, blog and forum archives with filters for site, language, country and date; count
  coverage by site, author, person or company; get written answers from the news.

## Setup

1. Install the plugin, or add `https://mcp.webz.io/mcp` as a custom MCP server (OAuth):
   - Grok Build: `grok plugin marketplace add Webhose/webz-mcp-plugin`, then `grok plugin install webz-io --trust` (or one product, for example `webz-io-news`). `grok plugin install Webhose/webz-mcp-plugin --trust` installs only `webz-io`.
   - Gemini CLI: `gemini extensions install https://github.com/Webhose/webz-mcp-plugin`
   - Kiro: **Powers → Add Custom Power → Import power from GitHub** with this repository's URL
   - Claude Code: `claude plugin install webz-io --marketplace Webhose/webz-mcp-plugin`
2. Sign in with your Webz.io API token when asked. No token? Get one at [webz.io](https://webz.io).

Breach searches cover the last 365 days, only for domains your account is authorized for.

Tools are read-only except `get_domain_exposure`, which can add a domain to the account's indexed / verified
domains and start its report on first check. More: [mcp.webz.io](https://mcp.webz.io).

## One plugin per product

`plugins/` holds one plugin for each Webz.io product server. `.cursor-plugin/marketplace.json` and
`.grok-plugin/marketplace.json` both list them next to `webz-io`: Breaches, Cookies, NHI, Dark Web Answers, News,
Blogs, Forums, News Segmentation, Blogs Segmentation, Forums Segmentation, News Answers and News Search. Each connects
only its product's server, so the agent sees only its tools, and carries that product's skill when there is one.

## Agent skills

The plugin includes skills for the Open Web tools. A skill tells the agent when to call a tool, how to fill its
arguments and how to cite the results. Cursor and Claude Code load them with the plugin.

`skills/` and `plugins/*/skills/` are copies of the [Webhose/skills](https://github.com/Webhose/skills) release named in `SKILLS_VERSION`. To
change a skill, change it in that repository. `scripts/sync-skills.sh vX.Y.Z` pins a new release here.

## Registry and Glama listings

Every server is published to the official MCP Registry as `io.webz/<name>`. The records and the publish steps are in
[`mcp-registry/`](mcp-registry/PUBLISHING.md).

[Glama](https://glama.ai) imports those records, one connector per server, and follows each record's URL:

| Glama listing | Endpoint |
| --- | --- |
| [Webz.io](https://glama.ai/mcp/connectors/io.webz/webz) | `https://mcp.webz.io/mcp` |
| [Breaches](https://glama.ai/mcp/connectors/io.webz/breaches) | `https://mcp.webz.io/breaches/mcp` |
| [Cookies](https://glama.ai/mcp/connectors/io.webz/cookies) | `https://mcp.webz.io/cookies/mcp` |
| [NHI](https://glama.ai/mcp/connectors/io.webz/nhi) | `https://mcp.webz.io/nhi/mcp` |
| [Dark Web Answers](https://glama.ai/mcp/connectors/io.webz/dark-web-answers) | `https://mcp.webz.io/dark-web-answers/mcp` |
| [News Search](https://glama.ai/mcp/connectors/io.webz/news-search) | `https://mcp.webz.io/news-search/mcp` |
| [News](https://glama.ai/mcp/connectors/io.webz/news) | `https://mcp.webz.io/news/mcp` |
| [Blogs](https://glama.ai/mcp/connectors/io.webz/blogs) | `https://mcp.webz.io/blogs/mcp` |
| [Forums](https://glama.ai/mcp/connectors/io.webz/forums) | `https://mcp.webz.io/forums/mcp` |
| [News segmentation](https://glama.ai/mcp/connectors/io.webz/seg-news) | `https://mcp.webz.io/news-segmentation/mcp` |
| [Blogs segmentation](https://glama.ai/mcp/connectors/io.webz/seg-blogs) | `https://mcp.webz.io/blogs-segmentation/mcp` |
| [Forums segmentation](https://glama.ai/mcp/connectors/io.webz/seg-forums) | `https://mcp.webz.io/forums-segmentation/mcp` |
| [News Answers](https://glama.ai/mcp/connectors/io.webz/news-answers) | `https://mcp.webz.io/news-answers/mcp` |

Maintaining a listing, in its Admin tab on Glama:

- **Ownership**: Glama reads `<endpoint>/.well-known/glama.json`. `mcp.webz.io` serves it for every endpoint, so
  **Check endpoint file** is enough. A changed endpoint needs the check again.
- **Health**: the endpoints require sign-in, so each listing needs a Webz.io API token under **Test profile**. Without
  it the listing shows Unhealthy and lists no tools.
- **Publisher**: operator Webz.io, `https://webz.io/`, first-party, the privacy policy below, and the product's page
  on [docs.webz.io](https://docs.webz.io/docs/webz/mcp) as documentation. Glama cleared these fields when the
  endpoints moved to `mcp.webz.io`.

A new server appears on Glama after its registry record is published; it then needs the three steps above.

## Privacy and support

[Privacy policy](https://webz.io/privacy/) · [Terms of service](https://webz.io/tos/) · support@webz.io
