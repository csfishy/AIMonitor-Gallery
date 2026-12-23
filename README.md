# AI Monitor · Companion Gallery

The official companion catalog for [AI Monitor](https://github.com/csfishy/AIMonitor) on Windows. AI Monitor includes Moku for Codex and Poka for Claude Code. Luna and the Christmas companions are optional downloads for either provider.

## Christmas companions · 3.1.0

Each companion has 38 actions, seven themed work animations and 18 sounds. Choose Codex or Claude Code in AI Monitor v0.9.2 or later.

| Preview | Download | At work |
|---|---|---|
<img src="companions/rudy/preview.png" width="90" alt="Rudy"> | [Rudy](https://github.com/csfishy/AIMonitor-Gallery/releases/download/rudy-v3.1.0/Rudy.aimon-pet) | Rudy the reindeer follows snowy tracks, checks his compass and marks the summit on his map. |
<img src="companions/robin/preview.png" width="90" alt="Robin"> | [Robin](https://github.com/csfishy/AIMonitor-Gallery/releases/download/robin-v3.1.0/Robin.aimon-pet) | Robin the songbird plays the xylophone, writes a tune with a quill and rings in Christmas with handbells. |
<img src="companions/snowy/preview.png" width="90" alt="Snowy"> | [Snowy](https://github.com/csfishy/AIMonitor-Gallery/releases/download/snowy-v3.1.0/Snowy.aimon-pet) | Snowy the polar bear kneads gingerbread dough and decorates star cookies with icing and honey. |
<img src="companions/belle/preview.png" width="90" alt="Belle"> | [Belle](https://github.com/csfishy/AIMonitor-Gallery/releases/download/belle-v3.1.0/Belle.aimon-pet) | Belle the little sheep knits scarves, stitches gold stars and ties ribbons around Christmas presents. |

Christmas artwork and sounds by csFishy · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Meet Luna

<img align="right" width="180" src="companions/luna/preview.png" alt="Luna winking on a crescent moon">

A little moon fox with seven ways to work, from writing in a spellbook to tending a moon garden. Luna has 38 actions and 22 original sounds.

**[Download Luna 1.0.0](https://github.com/csfishy/AIMonitor-Gallery/releases/download/luna-v1.0.0/Luna.aimon-pet)** · 19.1 MiB · [Preview with sound](https://github.com/csfishy/AIMonitor-Gallery/releases/download/luna-v1.0.0/Luna-preview.mp4) · [All actions](https://github.com/csfishy/AIMonitor-Gallery/releases/download/luna-v1.0.0/Luna-actions.png)

### Install in AI Monitor

In v0.6.0, open **Settings → Companions → Explore** and choose Luna. Download the pack, then select the provider you want her to accompany.

For manual installation in v0.5.0 or later, keep the downloaded `.aimon-pet` file intact. Open **Settings → Companions → Import pack**, choose the file and confirm. Select Luna and apply her to Codex or Claude. Dismiss any existing companion and start a new task.

<br clear="both">

## How the gallery works

- [catalog.json](catalog.json) lists the official companions, localized descriptions and supported providers. The app reads this file from the `main` branch.
- Built-in companions use the artwork and sound effects included in AI Monitor. Downloadable companions have a small preview in this repository and a versioned archive on [Releases](https://github.com/csfishy/AIMonitor-Gallery/releases).
- Gallery releases are independent of application updates. The catalog records the expected archive size, SHA-256 digest and minimum compatible app version.
- This first catalog is curated by the project maintainer. Please check the terms included with each pack before redistributing artwork or audio.

## Maintaining the catalog

1. Review the artwork, sounds and permission to share the pack. Validate the finished archive with `AIMonitor-win-x64.exe --validate-pack <file.aimon-pet>`.
2. Prepare a new release tag for each pack version. Use a stable pack ID and keep existing release files available for older clients.
3. Add a transparent PNG under `companions/<slug>/preview.png` (up to 512 × 512 pixels and 2 MiB). Update the [catalog](catalog.json) and increment `catalogVersion`. Copy the ID, version, author, provider support, action count and sound count from the verified pack. Record both file hashes in lowercase hexadecimal.
4. Run the checks below before publishing. Upload the approved archive to its release and verify the public asset URL before publishing the new catalog on `main`.

### Offline checks

Run in PowerShell 7.4 or later from this repository. The first command checks the [v1 schema](schemas/catalog-v1.schema.json), IDs, text limits and preview files. The second also checks each archive against its catalog entry using a directory of local release files.

```powershell
./tools/Test-Catalog.ps1
./tools/Test-Catalog.ps1 -PackDirectory ./packs
```

The client uses the [raw catalog](https://raw.githubusercontent.com/csfishy/AIMonitor-Gallery/main/catalog.json) and resolves each release asset as `https://github.com/csfishy/AIMonitor-Gallery/releases/download/<release>/<file>`. Only the preview and metadata belong in Git. Keep archives outside the repository or in the ignored `packs/` folder.
