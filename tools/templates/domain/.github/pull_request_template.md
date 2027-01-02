<!-- Title: Conventional Commits, e.g. "feat(__DOMAIN__): short summary". It becomes the squash commit. -->

## What / Why

<!-- What changes, and the problem it solves. Link the issue: Closes #123 -->

## How it was tested

- [ ] `ditx test -d __DOMAIN__` (unit tests) passes
- [ ] `ditx test --integration` passes (all domains + contract check)
- [ ] Ran on the sim robot: `ditx deploy -d __DOMAIN__ -r sim`
- [ ] Ran on a real robot: `ditx deploy -d __DOMAIN__ -r <robot>`, overlay id: `...`

<!-- Paste the relevant output, plots or log excerpts (path under /home/share/eurobot/logs/...). -->

## Interfaces changed?

- [ ] No
- [ ] Yes, inside this repo only (a topic / parameter no other domain uses)
- [ ] Yes, across domains: the change is in DIT-X's `contract.yaml` / base first (link the
      DIT-X PR, merge it before this one); owners of affected domains are tagged below

## Risk / rollback

<!-- What could break on the robot? Rollback is `ditx rollback -d __DOMAIN__ -r <robot>`; anything else needed? -->

## Checklist

- [ ] `ditx lint -d __DOMAIN__` is clean
- [ ] CHANGELOG.md updated under **Unreleased** (if user-visible)
- [ ] Docs / README updated (if behaviour or usage changed)
- [ ] I can explain every line of this diff, including AI-generated parts
