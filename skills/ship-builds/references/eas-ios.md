# EAS iOS builds

Used when `ios.builder` is `eas`, or when the request asks for an EAS or cloud iOS build. EAS
builds, signs and submits the IPA to App Store Connect. `asc` still sets the notes, invites the
groups and submits the build for beta review. The steps below replace parts of SKILL.md.

## What to skip

- Step 2.3 (iOS prebuild): EAS prebuilds in the cloud. `ios.prebuildEnv` does not apply. Put
  identity variables in the build profile's `env` in `eas.json`.
- Step 4 (bump), `check-signing.sh` and `build-ios.sh`: EAS sets the build number when the profile
  has `autoIncrement` and `eas.json` has `"appVersionSource": "remote"`, and it signs with the
  credentials stored on EAS. Without remote versioning, stop and ask the user. Bumping
  `ios.buildNumber` in the app config is a commit.

## Queue the build (SKILL.md step 5)

EAS uploads the working tree, so the tree must hold what ships. Uncommitted work ships too, but
falls outside the next diff base.

```bash
SKIP_ENV_VALIDATION=1 npx eas-cli build -p ios --profile <ios.easProfile> \
  --non-interactive --no-wait --auto-submit --json > <scratch>/eas-ios.json 2> <scratch>/eas-ios.err
jq -r '.[0] | [.id, .appBuildVersion, .gitCommitHash, .app.ownerAccount.name] | @tsv' <scratch>/eas-ios.json
```

- `--auto-submit` uses the `eas.json` submit profile named after the build profile. Its
  `ios.ascAppId` must equal `ios.appId`. Check this before queueing.
- The owner printed must be the Expo account the config names (`android.eas.owner` when both
  platforms ship from one project). The stored credentials belong to the Apple team that owns
  `ios.bundleId`, so `ios.account` is that team.
- The submission URL is on the last lines of `eas-ios.err`. Keep it with the build id.

Then wait in the background. EAS builds in the cloud, so a local session restart cannot lose the
build. Rerun the wait script with the same id to pick it up again:

```bash
scripts/wait-eas-ios.sh <easBuildId> <appId> > <scratch>/eas-ios.out   # prints "<N> <commit> <runtime>"
```

Draft the notes (step 6) while it runs. Use `<base>..<commit>` with the commit EAS printed.

**Done when** wait-eas-ios.sh exits 0 and prints N, the commit and the runtime.

## Notes, groups and tag (SKILL.md step 7)

The build is already in App Store Connect, so `upload-ios.sh` uploads nothing. It finds build N,
sets the notes and waits for processing. Pass the scheme as `-` because it is unused here:

```bash
BUILD_ID=$(scripts/upload-ios.sh <appId> <version> - <N> <scratch>/notes.txt <locale>)
scripts/invite-groups.sh <appId> "$BUILD_ID" <groupIds...>
asc builds groups list --build-id "$BUILD_ID" --output table
git rev-parse -q --verify "refs/tags/<tagPrefix><N>" >/dev/null || git tag <tagPrefix><N> <commit>
```

The runtime an OTA must target is the third field from wait-eas-ios.sh. You can also get it from
`scripts/ota-runtime.sh eas <easBuildId>`. There is no `.xcarchive` to read.

**Done when** groups list shows every configured group, invite-groups printed a beta review state
when a group is external, and the tag exists.

## Report

Add to the SKILL.md report for an EAS iOS build:

- The runtime wait-eas-ios printed, in place of the ota-runtime value
- The EAS build id and the submission URL
