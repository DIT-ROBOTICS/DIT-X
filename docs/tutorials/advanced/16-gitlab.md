# 16. GitLab 替代方案

DIT-X 預設使用 GitHub。本章說明如何改用自架的 GitLab：平常不需要閱讀，只有在 GitHub 的方案無法使用，或團隊決定搬遷時才會用到。取捨與結論請見 [ADR 0003](../../adr/0003-git-hosting.md)。

!!! warning "先確認真的需要搬"
    CI 卡在缺少 `DIT_SYNC_TOKEN`，**不需要** GitHub Team 就能解決：免費方案的 private repo 不能使用 *organization* secret，但可以使用 *repository* secret。在 DIT-X 與每個 domain repo 各設定一次即可，見下方「[方案 A](#a-github-repository-secret)」。

!!! note "尚未在真正的 GitLab 上驗證"
    本章的檔案都在本機檢查過（compose 設定、搬遷腳本以本機 repo 實測），但 pipeline 還沒有在 GitLab 伺服器上執行過。第一次啟用時，請先用一個測試 group 走完整個流程。

## 方案 A：GitHub repository secret { #a-github-repository-secret }

1. 以團隊的機器帳號（不要用個人帳號）建立 **fine-grained personal access token**：Resource owner 選 `DIT-ROBOTICS`，Repository access 只選各 domain repo，Permissions 只開 **Contents: Read-only**，並設定到期日。
2. 在 DIT-X 與每個 domain repo 執行一次。指令會提示你貼上 token，token 不會留在 shell 的歷史紀錄中：

    ```bash
    gh secret set DIT_SYNC_TOKEN --repo DIT-ROBOTICS/DIT-X
    ```

3. 在 Actions 頁面重新執行失敗的 workflow。

private repo 的 Actions 額度有限，額度用完後工作會停止。self-hosted runner 不計入額度。

## 方案 B：自架 GitLab

### 1. 準備伺服器

| 項目 | 需求 |
|---|---|
| 記憶體 | 建議 16 GB；8 GB 可用 `compose.yaml` 中已開啟的小型設定 |
| 磁碟 | 至少 100 GB（image 會佔用大部分空間） |
| 網路 | 固定的 DNS 名稱，以及該名稱的 TLS 憑證 |
| 備份 | 另一顆磁碟或 NAS |

CI runner 會占滿 CPU 與記憶體，請放在**另一台**機器。

```bash
cd infra/gitlab && cp .env.example .env
```

編輯 `.env` 後啟動，第一次需要數分鐘：

```bash
docker compose up -d
```

第一次登入使用帳號 `root`，密碼位於 `$GITLAB_HOME/config/initial_root_password`，該檔案會在 24 小時後自動刪除。登入後請立即：

1. 修改 root 密碼並啟用 2FA。
2. **關閉自行註冊**：Admin → Settings → General → Sign-up restrictions。
3. 建立 private group `dit-robotics`，並加入成員。

### 2. 複製 repo

先預覽，不會推送任何內容：

```bash
infra/gitlab/migrate.sh https://gitlab.example.org/dit-robotics
```

確認清單無誤後再加上 `--apply`：

```bash
infra/gitlab/migrate.sh https://gitlab.example.org/dit-robotics --apply
```

此腳本只讀取 GitHub，不會強制推送，也不會刪除任何分支，因此可以重複執行。它只複製分支與 tag；若需要 PR 與 issue，請改用 GitLab 內建的 GitHub importer（New project → Import project）。

### 3. 專案設定

每個專案（DIT-X 與所有 domain repo）都要設定：

| 位置 | 設定 |
|---|---|
| Settings → Repository → Branch defaults | `develop` |
| Settings → Repository → Protected branches | `develop`、`main`：只能透過 MR 合併 |
| Settings → CI/CD → Job token permissions | 加入 group `dit-robotics`，否則其他專案的 CI 無法讀取此 repo |
| Settings → Merge requests | Squash commits: Require；勾選 Pipelines must succeed |

只有 DIT-X 需要：

| 位置 | 設定 |
|---|---|
| Settings → Packages and registries → Container registry | 設定 cleanup policy，保留 `develop`、`stable`、`v.*` |
| Deploy → Pages | 若要發佈本手冊，伺服器需先啟用 Pages |

### 4. 安裝 runner

在 runner 機器上安裝 Docker 與 [GitLab Runner](https://docs.gitlab.com/runner/install/)，並在 group 的 Build → Runners 建立 runner（tag 填 `ditx`），再依畫面指示註冊，executor 選 `shell`。接著將 runner 加入 `docker` 群組：

```bash
sudo usermod -aG docker gitlab-runner
```

在 `/etc/gitlab-runner/config.toml` 中確認 `concurrent = 1`。兩個整合測試同時在一台機器上執行時，會互相收到對方的 ROS topic。

!!! danger "runner 的權限等同 root"
    `docker` 群組可以取得整台機器的控制權，而任何能推送分支的人都能在 runner 上執行程式。請使用專用機器，上面不要放其他資料，也不要開放 fork 的 MR 使用此 runner。

### 5. 切換開發機與機器人

`ditx.repos` 不必修改。在每台電腦與機器人的 `.env` 設定：

```bash
DIT_GIT_BASE=https://gitlab.example.org/dit-robotics
REGISTRY=gitlab.example.org:5050/dit-robotics/dit-x
```

下載 image 前需先登入一次：

```bash
docker login gitlab.example.org:5050
```

已經 clone 的 repo 仍指向 GitHub，請在 DIT-X 與每個 `domains/<name>` 中修改：

```bash
git remote set-url origin https://gitlab.example.org/dit-robotics/DIT-X.git
```

### 6. 備份

```bash
infra/gitlab/backup.sh /mnt/nas/gitlab
```

請排入 root 的 crontab 每日執行，並且**實際還原一次**到另一台機器：沒有還原過的備份不能算是備份。還原步驟見 [GitLab 官方文件](https://docs.gitlab.com/administration/backup_restore/restore_gitlab/)。

## 兩邊並行

搬遷期間請只讓**一邊**接受推送，否則兩邊的歷史會分歧。建議順序：

1. GitHub 為主，定期執行 `migrate.sh --apply`，在 GitLab 上測試 CI。
2. 宣布切換日，當天將 GitHub 的 repo 設為 archived（可復原）。
3. GitLab 為主，並以 push mirroring 推回 GitHub 作為異地備份。

要退回 GitHub 時，移除 `.env` 中的兩行設定，並將 remote 改回即可。

## GitHub 與 GitLab 的對應

| GitHub | GitLab |
|---|---|
| `.github/workflows/ci.yml` | `.gitlab-ci.yml` |
| `.github/workflows/domain-ci.yml` | `.gitlab/ci/domain.yml` |
| `DIT_SYNC_TOKEN` | 不需要，使用 `CI_JOB_TOKEN` |
| GHCR | Container registry |
| `docs.yml` / `release.yml` | `pages` / `release` job |
| `ghcr-cleanup.yml` | registry cleanup policy |
| 「Robot stack」檢查 | 尚未移植 |
