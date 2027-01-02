# 12 新增 domain

**目標**：新增 domain `arm`（機械手臂），完成從建立 repo 到通過整合測試的完整流程。

**時間**：約 30 分鐘

## 背景

一個 domain 對應一個 Git repo，也對應機器人上的一個容器。若要讓 DIT-X 識別新的 domain，需要修改下列位置：

| 位置 | 用途 |
|---|---|
| 新的 domain repo `Eurobot-Arm` | 原始碼；ROS 套件（package）放在 `src/` 下 |
| `ditx.repos` | 指定 `ditx sync` 要從哪裡複製（clone） |
| `<domain>_bringup` 套件 | **慣例**：容器啟動時執行 `ros2 launch arm_bringup bringup.launch.py` |
| `base/eurobot_common/contract.yaml` 的 `domains:` | 登錄 domain 名稱，啟動交握才會接受它 |
| `main_bringup/config/default.yaml` 的 `required_domains` | 決定 main 是否等待它就緒後才開始 |
| `docker/docker-bake.hcl` 的 `DOMAINS` | 讓 `ditx image` 與 CI 建置它的 runtime image |
| `docker/compose.yaml` | 機器人上的容器（參照 `vision` 區段撰寫） |
| `config/robots.ini` 的 `profiles` | 指定哪些機器人執行它 |

!!! note "請先討論"
    新增 domain 會修改 shell repo 與 `base/`，影響整個團隊。請先建立 issue，與 leads 討論職責劃分：這項功能是否適合放進現有的 domain？

## 前置條件

- 已完成 [11 修改共用介面](11-interfaces.md)
- 能在 `DIT-ROBOTICS` 組織下建立 repo（沒有權限時，請組織 admin 代為建立並邀請你）

## 步驟

### 1. 建立 repo

```bash
gh repo create DIT-ROBOTICS/Eurobot-Arm --private --clone
cd Eurobot-Arm
git switch -c develop
```

用 DIT-X 的 domain 樣板產生整個 repo 的內容（CI、PR 範本、README、CHANGELOG、`arm_bringup`）。第二個參數是第一個 node 的名稱，第三個是輸出位置：

```bash
<工作區>/tools/templates/domain/new.sh arm gripper .
```

將 `CODEOWNERS` 改成小組負責人的 GitHub 帳號後，提交並推送 `develop` 分支。

### 2. 加入 `ditx.repos`

```yaml
  domains/arm:
    type: git
    url: https://github.com/DIT-ROBOTICS/Eurobot-Arm.git
    version: develop
```

```bash
ditx sync
```

![sync-arm](../../assets/term/sync-arm.svg)

### 3. 建立第一個套件與 bringup

```bash
ditx new arm arm_gripper --lang python
```

![new-arm](../../assets/term/new-arm.svg)

`arm_bringup` 已經由樣板產生，會啟動 `arm_gripper` 的 `gripper_node`。若 repo 不是用樣板建立的，在工作區根目錄執行下列指令補上缺少的檔案（已存在的檔案不會被覆蓋）：

```bash
tools/templates/domain/new.sh arm gripper
```

### 4. 建置、測試與 lint

```bash
ditx build -d arm
ditx test -d arm
ditx lint -d arm
```

![build-arm](../../assets/term/build-arm.svg)

![test-arm](../../assets/term/test-arm.svg)

![lint-arm](../../assets/term/lint-arm.svg)

若 lint 提示 import 排序或格式，執行 `ditx lint --fix -d arm` 即可自動修正。

### 5. 登錄至啟動交握

在 `main_bringup/config/default.yaml` 中將 `arm` 加入 `required_domains`，然後執行整合測試：

```bash
ditx test --integration
```

![test-integration-arm-fail](../../assets/term/test-integration-arm-fail.svg)

錯誤訊息會指出缺少的設定。在 `base/eurobot_common/contract.yaml` 中加入：

```yaml
domains: [main, navigation, localization, vision, sima, arm]

systems:
  robot: [main, navigation, localization, vision, arm]
  sima: [sima]
```

`systems` 決定哪些 domain 在同一個 ROS graph 裡一起執行。機械手臂裝在大機器人上，所以加入 `robot`；若是另一台獨立的機器人（自己的電腦與 `ROS_DOMAIN_ID`，例如 SIMA），則自成一個 system，也不需要加入 `required_domains`。原因見 [ADR 0002](../../adr/0002-systems.md)。

由於修改了 `base/`，請依照 [11](11-interfaces.md) 的流程操作：

```bash
ditx build --base && ditx build
ditx test --integration
```

![test-integration-arm](../../assets/term/test-integration-arm.svg)

### 6. image 與機器人

1. `docker/docker-bake.hcl`：在 `DOMAINS` 加入 `arm`。
2. `docker/compose.yaml`：複製 `vision:` 區段並改為 `arm`（`profiles: [arm]`、`EUROBOT_CONTAINER: arm`，image `eurobot-arm`）。
3. 在工作區根目錄執行 `ditx shell`，再執行 `tools/manifests.py "$DIT_ROOT" arm`，產生 `docker/manifests/arm/package.xml`（只有相依套件的名稱）。公開的 dev image 靠它安裝 `arm` 需要的套件，因為 DIT-X 的 CI 讀不到 private repo。之後 `arm` 新增相依套件時也要重跑。
4. 執行 `ditx image`，建置出 `eurobot-arm:local`。
5. `config/robots.ini`：在需要執行機械手臂的機器人的 `profiles` 加入 `arm`。

以上都屬於 shell repo 的修改，請與 `contract.yaml` 的變更合併為一個 PR 送出（`feat(base)!: add the arm domain`）。

`arm` 的 image 由 `Eurobot-Arm` 自己的 CI 發佈。第一次發佈後，請 admin 到該 package 的 **Package settings → Manage Actions access**，把其他 domain repo 加為 **Read**；也在其他 domain 的 package 把 `Eurobot-Arm` 加為 **Read**，整合測試才拉得到彼此的 image。

## 摘要

- 一個 domain 由 repo、`ditx.repos` 中的一筆項目，以及 `<domain>_bringup` 組成。
- 讓系統接受新 domain：設定 `contract.yaml` 的 `domains` 與 main 的 `required_domains`。
- 讓新 domain 在機器人上執行：設定 bake 的 `DOMAINS`、`compose.yaml` 與 `robots.ini` 的 `profiles`。

## 下一步

[13 撰寫 plugin](13-plugins.md)
