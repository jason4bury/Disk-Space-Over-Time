# Changelog

All notable changes to Disk Space Over Time are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), with versions in the form
v<major>.<minor> (two-digit minor) to match the Git tags and Docker image tags.

## [Unreleased]

## [1.05] - 2026-12-26

### Fixed
- The slim scrollbars are now easy to see in the light look (they were very faint). The dark look is
  unchanged.

## [1.04] - 2026-12-26

### Changed
- Slim scrollbars, in the app's own colours, in both the light and dark looks, to match the other
  Home web apps.

## [1.03] - 2026-12-26

### Fixed
- A drive folder or network share that has stopped answering can no longer hold up a reading or
  the page. Each drive now gets 15 seconds; if it hasn't answered by then it is left out of that
  reading, the page says "<drive> didn't answer in 15 seconds, so it was skipped this time", and the
  app's log gets one line about it. It is tried again at the next try, as a sleeping NAS is.
- The folder list in Settings checks all the folders at once, so one that doesn't answer holds the
  list up for 15 seconds at most.

## [1.02] - 2026-12-26

### Changed
- Runs on Node.js 24 (the current long-term version) instead of Node.js 22.
- The app no longer runs as root inside its container. It starts as the ordinary user `node`
  (uid 1000) and first makes its data folder belong to that user, so readings, drives and the SSH
  key saved by an older version carry on working. Drives are still only read.
- New optional `PUID` and `PGID` settings run it as a different user, such as your NAS user. If
  the user can't write to the data folder, the app runs as root as before and its log says why.

## [1.01] - 2026-12-26

### Changed
- Time limits on look-ups: a NAS or computer that doesn't answer over SSH within 15 seconds now
  says so in plain words ("didn't answer within 15 seconds. Check that it's on..."), and the page
  stops waiting for the app after 30 seconds instead of waiting for ever.

## [1.00] - 2026-11-24

### Added
- First release: reads the size and free space of each drive once a day (at `RECORD_TIME`,
  default 03:00, and the first time it runs) and keeps every reading (`KEEP_DAYS` to trim).
- A card per drive with its free space, a bar for how full it is, the change over the last 30
  days, and when it will be full at the rate of the last `TREND_DAYS` (default 90) days.
- A chart of the space used over time with the drive's size as a dashed line and the trend
  carried on to the right, Month / 3 months / Year / All, a hover (and arrow-key) reading for any
  day, and a Readings table under each chart.
- Low on space (under `LOW_PERCENT`, default 10%) and Filling up (full within `SOON_DAYS`, default
  90) marks, with totals across all drives.
- You pick the drives to check in Settings: drives on a NAS or another computer over SSH, and
  any drives of this machine mounted read-only under `/drives` (none are needed for a NAS alone).
  Settings makes an SSH key in the app (or takes yours) and shows the `authorized_keys` line,
  which limits the key to running `df`. The key is stored encrypted.
- A drive that can't be read (a sleeping NAS) is tried again every 30 minutes that day and nothing
  is recorded for it meanwhile. Record now reads every drive at once.
- Download CSV of every reading (Excel-safe drive names).
- Sign-in with one username and password and a lockout after 10 wrong passwords in 15 minutes.
- Light and dark looks, Help, About and `GET /healthz`.
