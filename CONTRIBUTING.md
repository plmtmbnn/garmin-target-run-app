# Commit messages

Use [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

```text
<type>[optional scope][optional !]: <description>

[optional body]

[optional footers]
```

Use `feat` for new features and `fix` for bug fixes. Other useful types include
`docs`, `test`, `refactor`, `perf`, `build`, `ci`, and `chore`; custom types are
allowed. Prefer lowercase types and short descriptions. Scopes are optional;
examples for this project are `gps`, `ui`, `laps`, and `recording`.

```text
fix(gps): prevent starting before a valid fix
feat(ui): add a separate lap screen
test(recording): cover failed save retries
```

Mark breaking changes with `!` immediately before the colon, or a footer such
as `BREAKING CHANGE: describe the incompatible change`. `BREAKING-CHANGE:` is
also valid. Separate the body and footers from preceding sections with a blank
line. Split unrelated changes into separate commits where practical.

## Local setup

Run from the repository root after cloning:

```text
git config --local core.hooksPath .githooks
git config --local commit.template .gitmessage
```

The commit-msg hook validates the required header structure, including optional
scope and breaking-change marker. It accepts custom types and any letter case.
It does not infer whether a change is a feature, fix, or breaking change, or
validate free-form bodies and footers; review those against the specification.
Git hooks can be bypassed with `--no-verify`; this is local validation, not CI.
Git for Windows supplies the shell and grep used by the hook.
