## Local 0.4.22-RC10 WA cycle-stack work (unpublished)

Reuse one apply-local traversal stack after each completed cycle check. UID/anchor matching, proposed-cycle and128level defenses, trigger ownership, geometry output, refresh ordering and rollback stay unchanged. Current2222own-aura replay keeps2156matches/66existinganchor skips/zerochanges while traversal tables fall2156to1. This is allocation evidence, not native FPS proof.

## Local 0.4.22-RC9 global capture optimization (unpublished)

Reuse an already-owned sanitized global projection during capture/effective normalization. Direct caller stamp still copies, with fresh defaults and independent output. No user aura/DBM/scheduling/schema change. Native speed and raid acceptance remain separate.

## Local 0.4.22-RC8 Ace apply optimization (unpublished)

Internal apply comparison no longer clones/default-expands a current.profile that it never reads. Namespaces/global remain fresh, full public capture and transaction rollback are unchanged, and replaced capture hooks still run. Native speed and raid acceptance remain pending.

## Local 0.4.22-RC7 capture work optimization (unpublished)

Already-owned Ace captures avoid a second deep copy, with the original sanitizing path for unusual metadata. Geometry selection and patching avoid helper calls for scalar/identical values. Profiles, defaults, isolated snapshots, protected WA positions and rollback stay supported. Native performance acceptance is pending.

<div align="center">

# Mortoize's Role UI Sync

[![CI](https://github.com/mortoize/RoleUISync-WOTLK/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mortoize/RoleUISync-WOTLK/actions/workflows/ci.yml) [![RC release](https://img.shields.io/github/v/release/mortoize/RoleUISync-WOTLK?include_prereleases&sort=semver&label=release&style=flat)](https://github.com/mortoize/RoleUISync-WOTLK/releases) [![Original WoW 3.3.5a](https://img.shields.io/badge/WoW-3.3.5a-d7b56d?style=flat)](#install-and-update) [![Ten languages](https://img.shields.io/badge/languages-10-76b8e7?style=flat)](#documentation-and-languages)

[![GitHub issues](https://img.shields.io/github/issues/mortoize/RoleUISync-WOTLK?style=flat)](https://github.com/mortoize/RoleUISync-WOTLK/issues) [![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-support-ffdd00?style=flat&logo=buymeacoffee&logoColor=000)](https://buymeacoffee.com/mortoize)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/branding/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/branding/logo-light.png">
  <img src="docs/branding/logo-light.png" alt="Mortoize&#x27;s Role UI Sync logo" width="720">
</picture>

**Keep role-specific UI templates, controlled profile transfers and recovery together.**

[Download RC](https://github.com/mortoize/RoleUISync-WOTLK/releases/download/v0.4.22-RC5/RoleUISync-WOTLK-0.4.22-RC5.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/mortoize/RoleUISync-WOTLK/issues) · [Support development](https://buymeacoffee.com/mortoize)

[Features](#features) · [Quick start](#quick-start) · [Install](#install-and-update) · [Languages](#documentation-and-languages) · [Help](#help-and-support)

</div>

## Features

- Save and restore role-specific UI templates.
- Keep a bounded history of earlier ETALON templates for recovery.
- Control which supported addon profiles participate in a transfer.
- Preserve character-local preferences and explicit recovery choices.
- Use the searchable, ten-language guide inside ElvUI when available.

## Quick start

1. Open `/ruis` and review the supported profile adapters.
2. Choose the role and template scope you want to manage.
3. Create an ETALON before applying a different template.

## Install and update

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**

<!-- installer-download:start -->
**Download the installable ZIP:** [RoleUISync-WOTLK-0.4.22-RC5.zip](https://github.com/mortoize/RoleUISync-WOTLK/releases/download/v0.4.22-RC5/RoleUISync-WOTLK-0.4.22-RC5.zip)

Current version: **0.4.22-RC5** — RC prerelease. [Release notes and SHA256 checksums](https://github.com/mortoize/RoleUISync-WOTLK/releases/tag/v0.4.22-RC5). Use this installer; GitHub's automatic **Source code (zip)** archive is the development checkout.
<!-- installer-download:end -->

Close WoW completely, extract every addon folder from the ZIP directly into `Interface/AddOns`, enable the addon and its dependencies, then restart the entire client. Keep your own WTF/SavedVariables when updating.

No separate mandatory addon dependency. ElvUI is optional for the integrated help reader.

<details>
<summary>Included addon folders</summary>

- `RoleUISync`

</details>

## Documentation and languages

[English](docs/enUS/README.md) · [Magyar](docs/huHU/README.md) · [Deutsch](docs/deDE/README.md) · [Français](docs/frFR/README.md) · [Español (España)](docs/esES/README.md) · [Español (Latinoamérica)](docs/esMX/README.md) · [Русский](docs/ruRU/README.md) · [한국어](docs/koKR/README.md) · [简体中文](docs/zhCN/README.md) · [繁體中文](docs/zhTW/README.md)

Read the [complete manual index](docs/README.md) for settings, examples and troubleshooting. Fresh installations follow the original client language; enGB uses enUS. A manual selection is saved. Hungarian keeps English WoW names and terminology. Additional language catalogs include machine translation; native-speaker review is welcome. CJK/Hangul content requires suitable in-game font coverage.

Open `/ec` → this addon → **Help** for the menu-based guide, language selector and search. Without ElvUI, the Markdown manual remains available; ElvUI is not required for the addon's main function.

## Integrations

Optional adapters cover ElvUI, WeakAuras and supported Mortoize addons. Availability depends on which addons are installed; a template does not make an unsupported profile portable.

## Help and support

[Report a reproducible issue](https://github.com/mortoize/RoleUISync-WOTLK/issues) with the addon version, steps and a focused Lua error. See [SUPPORT.md](SUPPORT.md) and [CONTRIBUTING.md](CONTRIBUTING.md) for reporting and translation contributions.

If the addons help you, [Buy Me a Coffee](https://buymeacoffee.com/mortoize) supports their development. Donations are optional.

<details>
<summary>For developers: source layout and validation</summary>

Runtime sources are in `Source/`; portable test/build helpers are in `Development/`. See [TESTING.md](TESTING.md), [CHANGELOG.md](CHANGELOG.md) and [the visual identity assets](docs/branding/README.md).

CI checks original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Its badge shows workflow status; native rendering, combat/taint and server/raid acceptance are separate checks.

</details>

## Credits and licenses

Original Mortoize code, publication tooling and new artwork use MIT. Inherited code, data, fonts, media and bundled libraries retain their own terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

### Local performance RC 0.4.22-RC6

This local candidate is not published to GitHub. Install every folder from the installer ZIP, including the optional `RoleUISync_Documentation` folder. Help content loads on first reading; chapter names remain available in the ElvUI tree. All ten languages and saved choices are preserved. Keep existing WTF/SavedVariables. A full client restart discovers the added data folders. Offline checks do not replace native client acceptance.
