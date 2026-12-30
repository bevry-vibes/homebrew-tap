# bevry-vibes Homebrew tap

[Homebrew](https://brew.sh/) formulae for [bevry-vibes](https://github.com/bevry-vibes) tools on macOS (Apple silicon) and Linux (x86_64 and arm64).

## Install

Homebrew requires non-official taps to be trusted before it loads their formulae. Trusting the tap covers every formula in it now and later. Trust entries live in `${XDG_CONFIG_HOME}/homebrew/trust.json` when `XDG_CONFIG_HOME` is set, otherwise `~/.homebrew/trust.json`.

```sh
brew trust bevry-vibes/tap
brew install bevry-vibes/tap/agent-detect
brew install bevry-vibes/tap/ai-export
```

On Apple silicon macOS, `ai-export` also depends on the upstream [`desertant`](https://github.com/Desert-Ant-Labs/homebrew-tap) formula; tap and trust its tap before installing:

```sh
brew tap desert-ant-labs/tap
brew trust desert-ant-labs/tap
```

`agent-detect` installs `sqlite` as a dependency. `ai-export` installs `sqlite`, `gitleaks`, and `bevry-vibes/tap/agent-detect` everywhere; on Apple silicon macOS it also installs `desert-ant-labs/tap/desertant`. This tap does not duplicate the upstream formula.

On Linux, `ai-export` does not declare `desertant` as a Homebrew dependency: the upstream `desert-ant-labs/tap/desertant` formula has a top-level `depends_on macos: :sonoma` stanza, which Homebrew 7 rejects on Linux (`desertant: This formula requires macOS.`). Until upstream scopes that requirement inside `on_macos` ([Desert-Ant-Labs/desert-ant-cli#52](https://github.com/Desert-Ant-Labs/desert-ant-cli/issues/52)), install the [Desert Ant CLI](https://github.com/Desert-Ant-Labs/desert-ant-cli) for companion redaction and titles with its Linux installer:

```sh
curl -fsSL https://desertant.com/install.sh | sh
```

Both formulae install a small `bin/` wrapper that prepends Homebrew's `sqlite` `opt_bin` to `PATH` (because `sqlite` is keg-only on macOS) and then executes the real binary in `libexec/`. User `AGENT_DETECT`, `GITLEAKS`, and `DESERTANT` overrides still work.

Installing only a fully qualified formula trusts that formula, not its dependencies. Trust both taps first as above, or trust the dependency formulae individually with `brew trust --formula <user>/<tap>/<name>`. `brew install` does not tap a dependency's third-party tap on its own, so `ai-export` needs `brew tap desert-ant-labs/tap` before install. In an interactive terminal, installing a fully qualified formula also prompts before trusting it.

## Platforms and limits

- **macOS:** Apple silicon (arm64), macOS 15 Sequoia or newer. Intel macOS is not supported by this tap; use the raw `*-macos-x86_64` binary from each project's GitHub Releases instead.
- **Linux:** [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) in its [Tier 1 configuration](https://docs.brew.sh/Support-Tiers): Ubuntu within support (24.04 or newer, glibc 2.39+) on x86_64 or arm64. Desert Ant is not a Homebrew dependency on Linux yet (see above); its installer needs glibc 2.35, `libcurl`, and `libstdc++`. The raw static binaries remain the fallback for older or musl systems.
- **Desert Ant models:** desertant downloads its model weights on first use. Run `desertant doctor` to check readiness and `da init` to pick a model.
- **sqlite is keg-only on macOS:** `sqlite3` resolves inside the wrappers even though a bare `sqlite3` command may resolve to the system binary.

## Formulae

| formula | source | description |
| --- | --- | --- |
| `agent-detect` | [bevry-vibes/agent-detect](https://github.com/bevry-vibes/agent-detect) | Infer the current agent's harness, provider, and model |
| `ai-export` | [bevry-vibes/ai-export](https://github.com/bevry-vibes/ai-export) | Export AI harness chats to Markdown and JSON files on disk |

## Updates

The `Update` workflow checks both projects for new releases daily (06:17 UTC) and can also be run manually with `workflow_dispatch` right after a release. It reads each release's `checksums.txt` and updates the `version` and all three platform hashes in one commit when they change.
