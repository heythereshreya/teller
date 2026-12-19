# Teller

Teller is a macOS menu bar app for adults with ADHD. It notices when you've
drifted away from what you meant to do, and helps you get back with a short
spoken check-in through your earbuds.

- [Product spec](https://claude.ai/artifact/RZLmKPi6dnk8QCNsgMdjCA)
- [Build plan](https://claude.ai/artifact/VHBqWayGv2V9g7ibBmnVtq)

## Requirements

- A Mac with Apple silicon (M1 or later) on macOS 26 or newer
- Xcode, selected with `sudo xcode-select -s /Applications/Xcode.app`
- A signing certificate, so macOS keeps Teller's permissions across rebuilds.
  Run `scripts/make-signing-cert.sh` once to make a local one (no Apple ID
  needed). An Apple Development certificate is used instead if you have one.

## Run it

```sh
scripts/run.sh
```

This downloads XcodeGen the first time, builds Teller and opens it. Look for
the ear icon in the menu bar.

## Check it

```sh
scripts/check.sh
```

Runs the same checks as CI: formatting, the TellerCore tests and an app build.

## How the code is laid out

| Folder | What's in it |
| --- | --- |
| `App/` | The Mac app: menu bar UI and every call into macOS |
| `TellerCore/` | Teller's decision logic, in plain Swift with no UI, tested with `swift test` |
| `scripts/` | Build, run and check scripts |
| `project.yml` | The Xcode project, described for XcodeGen. `Teller.xcodeproj` is generated from it and not committed |

## Ground rules

- Every change goes through a pull request with a plain-English summary.
- Rules that decide what Teller does live in `TellerCore` and have tests.
- Swift 6 language mode, warnings are errors, no force-unwraps.
