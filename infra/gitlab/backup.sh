#!/bin/bash
# Back up the GitLab of compose.yaml into BACKUP_DIR (another disk or the NAS):
#   infra/gitlab/backup.sh BACKUP_DIR
# Nightly, root's crontab:  0 4 * * *  /opt/DIT-X/infra/gitlab/backup.sh /mnt/nas/gitlab
#
# Two parts, both needed for a restore: the data (repos, database, CI, uploads) and
# /etc/gitlab (gitlab-secrets.json decrypts CI variables and 2FA). The registry is left out:
# CI builds the images again.
set -euo pipefail
dest="${1:?usage: backup.sh BACKUP_DIR}"
cd "$(dirname "$0")"
# shellcheck disable=SC1091
. ./.env
[[ -d "$dest" ]] || { echo "no directory $dest (NAS not mounted?)" >&2; exit 1; }
umask 077

docker compose exec -T gitlab gitlab-backup create SKIP=registry CRON=1
newest="$(find "$GITLAB_HOME/data/backups" -name '*_gitlab_backup.tar' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)"
[[ -n "$newest" ]] || { echo "GitLab wrote no backup" >&2; exit 1; }
name="$(basename "$newest" _gitlab_backup.tar)"
# .part first: a half-copied file must not look like a backup
cp "$newest" "$dest/$name.tar.part"
mv "$dest/$name.tar.part" "$dest/$name.tar"
tar -C "$GITLAB_HOME" --exclude=config/ssl/trusted-certs -czf "$dest/$name-config.tar.gz" config
find "$dest" -maxdepth 1 -type f \( -name '*_*.tar' -o -name '*-config.tar.gz' \) -mtime +30 -delete
echo "backup: $dest/$name.tar + $name-config.tar.gz"
