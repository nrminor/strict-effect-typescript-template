# Strict Effect TypeScript Template

An Effect 4 TypeScript starter with strict linting, offline tests, and configured Traits review for coding agents and pull requests.

## Start a project

On GitHub, choose **Use this template**. In the new repository, update the package name and repository URL in `package.json`. Keep `"private": true` unless you intend to publish a package to npm. If you use local model credentials, replace the project name in `.env.schema`, `tools/traits/.env.schema`, and the Keychain tasks in `mise.toml` so the new project uses its own accounts.

With [mise](https://mise.jdx.dev/) installed, run:

```sh
mise bootstrap --only repos,tools,task
mise run check:offline
```

Bootstrap installs pinned tools and dependencies and checks out read-only Effect and Effect Traits references. The offline check runs Oxlint, Effect and TypeScript diagnostics, Vitest, Knip, formatting checks, ShellCheck, and the build without model credentials. Use `mise run fmt` to format project files and Bash tasks. `src/program.ts` and its tests show a small Effect program with schema validation.

## Traits review

`mise run check` runs offline verification first, then `mise run review:traits` sends selected changed source, tests, and `tools/traits/` TypeScript to Cloudflare Clef. Use `mise run check:offline` instead if you do not want to send code or incur model charges.

Local review and Traits MCP share a single explicit Varlock proxy session. On macOS, set up the project’s Keychain entries once in a trusted checkout:

```sh
mise run review:credentials:account
mise run review:credentials:token
mise run traits:credentials:key
```

Run `mise run traits:proxy` in that checkout (the default jj workspace if using jj), approve access, and leave it running. In each consuming checkout, including the first, replace `SESSION_ID` with the printed ID:

```sh
mise set --file mise.local.toml TRAITS_PROXY_SESSION=SESSION_ID
mise run review:traits
```

Use `mise run traits:connect` to connect OpenCode, or `mise run --raw --quiet traits:mcp` for another MCP client. Stop the proxy with Ctrl-C. Missing or stopped sessions fail rather than starting a new one. Update the untracked `mise.local.toml` and reconnect MCP after a restart.

The proxy permits authorization-header substitution only on the configured account’s Clef POST and OpenAI’s Responses POST. Both clients can use both billable routes. Only attach trusted checkouts; a session ID does not isolate processes running as the same user.

GitHub CI runs the offline checks without credentials. The separate **Traits review** workflow uses trusted base code to review pinned PR source. To enable model review in a generated repository, set the Actions variable `CLOUDFLARE_ACCOUNT_ID` and Actions secret `CLOUDFLARE_API_TOKEN`. These settings are not copied when using a template. Until they are configured, disable the Traits review workflow in GitHub Actions or expect its credential check to fail; offline CI still runs.

The Traits review gate requires zero unresolved findings. Fix violations and investigate inconclusive results. A maintainer may resolve a specific false positive in the PR review by recording the source revision, file and location, trait, evidence, and explicit approval. General approval of this policy does not resolve any finding. Changes relevant to the finding or trait invalidate that resolution and require review again.

The CLI and `traits-review` status still fail when any finding is reported, even if a maintainer resolves it; approval does not make the check green. If branch protection requires that status, a maintainer with an authorized GitHub bypass must use it for that PR after confirming every finding is resolved and the other required checks pass. If no bypass is available, the PR remains blocked. Operational errors are not findings and must be fixed and the review rerun; they cannot be resolved as false positives.

## License

Template code and original documentation are [MIT-licensed](LICENSE). See [Third-party notices](THIRD_PARTY_NOTICES.md) for the vendored traits and lint material; this repository does not relicense files without an upstream license.
