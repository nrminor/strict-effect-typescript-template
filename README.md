# Strict Effect TypeScript Template

An Effect 4 TypeScript starter with strict linting, offline tests, and configured Traits review for coding agents and pull requests.

## Start a project

On GitHub, choose **Use this template**. In the new repository, update the package name and repository URL in `package.json`. Keep `"private": true` unless you intend to publish a package to npm. If you use local model credentials, replace the project name in `.env.schema`, `tools/traits/.env.schema`, and the Keychain tasks in `mise.toml` so the new project uses its own accounts.

With [mise](https://mise.jdx.dev/) installed, run:

```sh
mise bootstrap --only repos,tools,task
mise run check
```

Bootstrap installs pinned tools and dependencies and checks out read-only Effect and Effect Traits references. The offline check runs Oxlint, Effect and TypeScript diagnostics, Vitest, Knip, formatting checks, ShellCheck, and the build without model credentials. Use `mise run fmt` to format project files and Bash tasks. `src/program.ts` and its tests show a small Effect program with schema validation.

## Traits review

`mise run check` (also `check:offline`) never calls a model. `mise run review:traits` sends whole selected TypeScript files from source, tests and `tools/traits/` to the configured provider (Cloudflare Clef by default) and can incur charges.

Preview selected files and assessment counts without credentials using `mise run review:traits -- --dry-run`. For local review with Clef on macOS, store the decision credentials once in a trusted checkout:

```sh
mise run review:credentials:account
mise run review:credentials:token
```

Run `mise run traits:proxy` in that checkout (the default jj workspace if using jj), approve access, and leave it running. In each consuming checkout, including the first, replace `SESSION_ID` with the printed ID:

```sh
mise set --file mise.local.toml TRAITS_PROXY_SESSION=SESSION_ID
mise run review:traits
```

For MCP with generation, also store the reference OpenAI key with `mise run traits:credentials:key`. Start `mise run traits:proxy:full` instead of `traits:proxy` and set its session ID. Use `mise run traits:connect` to connect OpenCode, or `mise run --raw --quiet traits:mcp` for another MCP client. Stop the proxy with Ctrl-C. Missing or stopped sessions fail rather than starting a new one. Update the untracked `mise.local.toml` and reconnect MCP after a restart.

The review-only proxy permits authorization-header substitution only on the configured account’s Clef POST. The full proxy also permits OpenAI’s Responses POST; both clients can use both billable routes in that session. Only attach trusted checkouts; a session ID does not isolate processes running as the same user.

### Change providers

`traits.ts` configures two independent Effect layers. Replace `layerDecisionModel` to change evaluation (Clef by default), or `layerLanguageModel` to change generation (OpenAI by default). A chat client alone does not implement the structured decision interface. The adapter must return class probabilities, not just a label; see the injected test provider in `test/traits-review.test.ts`. Keep both layers in the Traits configuration; only the decision layer runs in review.

For a new decision provider, update `tools/traits/.env.schema` and the adjacent `ci/.env.schema`, the Keychain tasks in `mise.toml` and the review step's credential names in `.github/workflows/traits-review.yml`. Restrict substitution to the exact provider route and authorization header. Generation uses only the root `.env.schema` and local Keychain task, never CI.

### Pull requests

Require **check**, not **traits-review**. Verification needs no model credentials. A live review can send whole changed files to the provider. Both preview and review reject plans over 50 files, 512 KiB of source or 2,000 trait assessments before inference. Split oversized changes rather than treating partial coverage as success.

1. To opt in with Clef, set Actions variables `TRAITS_REVIEW_ENABLED=true` and `CLOUDFLARE_ACCOUNT_ID`, plus a dedicated `CLOUDFLARE_API_TOKEN` Actions secret. Templates do not copy these settings. Without opt-in the job skips; missing credentials after opt-in are an error.
2. From **Actions → Traits review → Run workflow**, select `main` and enter an open PR number targeting `main`. Check the source before authorizing a fork review. The workflow prepares the reviewer and rules from the trusted base, reads pinned Git blobs without executing PR code and runs `mise run review:traits:ci` with a fresh proxy.
3. For automatic review, first [check the Actions event policy](https://gh.io/securely-using-pull_request_target) (public repositories block this trigger by default), then uncomment `pull_request_target` and its filters in the workflow. Keep the trusted checkout and same-repository guard. Draft and fork PRs remain manual; newer automatic runs cancel superseded ones.

The PR head receives a `traits-review` status. Exit 0 means no findings or no eligible files. Exit 1 means violations or inconclusive assessments: inspect the cited lines against the rule. Exit 2 or a setup failure means review was incomplete; fix the error and rerun. Findings are advisory, not proof of a defect.

## License

Template code and original documentation are [MIT-licensed](LICENSE). See [Third-party notices](THIRD_PARTY_NOTICES.md) for the vendored traits and lint material; this repository does not relicense files without an upstream license.
