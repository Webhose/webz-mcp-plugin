# Webz.io plugin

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

All tools are read-only. More: [mcp.webz.io](https://mcp.webz.io).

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

## Privacy and support

[Privacy policy](https://webz.io/privacy/) · [Terms of service](https://webz.io/tos/) · support@webz.io
