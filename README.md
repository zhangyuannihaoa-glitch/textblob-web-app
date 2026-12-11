# TextBlob 全功能演示 · 网页端

把上一节课命令行里的 TextBlob 变成浏览器里能点开的网页。12 类功能全部展示在同一页。

## 目录结构

```
textblob-web-app/
├── app.py            # 主程序（Streamlit 网页 + 12 类功能）
├── requirements.txt  # 依赖清单
├── Dockerfile        # 打包用（需先装 Docker Desktop）
├── .dockerignore
├── .gitignore        # 排除密钥与语料库
├── nltk_data/        # 语料库副本（约 71 MB）——本地自备，不入仓库
├── docker.env        # 容器用的百度密钥（勿外传、勿提交）
├── 启动网页.bat      # 双击启动（本地 venv 方式，推荐日常使用）
├── 启动网页-Docker.bat  # 双击启动（Docker 容器方式，演示/交作业用）
├── .streamlit/
│   └── secrets.toml  # 百度翻译密钥（勿外传、勿提交）
└── README.md
```

**仓库里没有 `nltk_data/`、`docker.env`、`.streamlit/secrets.toml`。** 前两个体积大或无必要，第三个是密钥，都已写进 `.gitignore`。克隆下来是干净的代码，语料和密钥要自己补，步骤见下一节。

## 克隆后首次运行

仓库只含代码，语料和密钥需要自己准备。三步：

1. **装依赖**

```powershell
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
```

2. **配百度翻译密钥**

在项目根目录建 `.streamlit\secrets.toml`：

```toml
BAIDU_APPID = "你的APPID"
BAIDU_SECRET = "你的密钥"
```

不配也能启动，只是第 ⑧ 项翻译功能不可用，侧边栏会显示「未配置」。

3. **准备语料库**

```powershell
.venv\Scripts\python -m textblob.download_corpora
```

正常网络下这条命令会下到 `%APPDATA%\nltk_data`。如果卡住或报错，是 `raw.githubusercontent.com` 被污染所致（详见下文「语料库说明」），需要走镜像或手动放置。

**Docker 方式额外要求**：`Dockerfile` 会把项目下的 `nltk_data/` 拷进镜像，所以构建前必须先把语料复制到项目目录：

```powershell
robocopy "$env:APPDATA\nltk_data" ".\nltk_data" /E
```

否则镜像能构建成功，但运行时所有依赖语料的功能都会报 `Resource 'brown' not found`。

## 运行环境

Python 解释器与依赖都在这个虚拟环境里，**不要用系统的 `python`（那是 3.15.2，跑不了本项目）**：

```
D:\pythonproject\TextBlob-dev\TextBlob-dev\.venv
```

- Python 3.13.17
- textblob 0.20.1（editable，指向本地 src）
- streamlit 1.67.0
- NLTK 语料库：`C:\Users\34833\AppData\Roaming\nltk_data`

## 启动方式

**最省事：双击桌面快捷方式。**

桌面上已建好三个快捷方式（2026-11-16 建，可直接用）：

| 快捷方式 | 用途 | 端口 |
|---|---|---|
| `TextBlob 网页（Docker）` | 走容器，最稳，和交作业的镜像完全一致 | 8501 |
| `TextBlob 网页（本地）` | 走本地虚拟环境，改代码后即时生效 | 8501，被占用则自动顺延 8502/8503… |
| `TextBlob 网页.url` | 直接打开网页；**前提是服务已经在跑** | 8501 |

两个启动器都会自动打开浏览器。Docker 那个会先检查引擎，没启动就自己拉起 Docker Desktop 并等到就绪（最多 90 秒）。

**注意：两个启动器不要同时开。** 容器默认占 8501，此时再开本地版它会自动落到 8502（已实测两个能同时跑，浏览器分别开 localhost:8501 / 8502）。想彻底避免混乱：用哪个就只开哪个。

**方式三：终端命令**

```powershell
cd D:\pythonproject\textblob-web-app
D:\pythonproject\TextBlob-dev\TextBlob-dev\.venv\Scripts\python.exe -m streamlit run app.py
```

浏览器访问 <http://localhost:8501>。关闭运行窗口即停止服务。

换端口：追加 `--server.port 8502`。

## 百度翻译配置

密钥已写入 `.streamlit/secrets.toml`，启动后侧边栏显示「已配置 ✓」。

也可改用两种临时方式：侧边栏直接填写（仅本次会话有效），或设置环境变量 `BAIDU_APPID` / `BAIDU_SECRET`。

申请地址：fanyi-api.baidu.com → 注册登录 → 开通「通用文本翻译」→ 创建应用 → 取 APP ID 与密钥。

常见错误码：`52003` APP ID 未授权、`54001` 签名错误（密钥填错）、`54003` 频率受限、`54004` 额度耗尽。

## 功能清单与实测状态

| # | 功能 | 状态 |
|---|------|------|
| ① | 情感分析 sentiment | 正常 |
| ② | 分词 words / sentences | 正常 |
| ③ | 词性标注 tags | 正常 |
| ④ | 名词短语 noun_phrases | 正常 |
| ⑤ | 词频统计 word_counts | 正常 |
| ⑥ | n-grams | 正常 |
| ⑦ | 拼写纠正 correct() | 正常 |
| ⑧ | 翻译（百度 API） | 正常，已实测 |
| ⑨ | 单复数 / 词形还原 | 正常 |
| ⑩ | WordNet 释义 / 同义词集 | 正常 |
| ⑪ | 句法解析 parse() | 正常 |
| ⑫ | 朴素贝叶斯分类 | 正常 |

## 重要：TextBlob 0.20 的 API 变化

`TextBlob.translate()` 和 `TextBlob.detect_language()` **在本版本已被移除**（原实现依赖 Google 接口）。
照抄旧教程会直接报 `AttributeError`。本项目 ⑧ 已改为百度翻译。

## 语料库说明（重要）

`python -m textblob.download_corpora` **在本机会失败**，与代理无关：

- `raw.githubusercontent.com` 被解析为 `0.0.0.0`（DNS 污染）
- NLTK 3.10 的 pathsec 校验拿不到可信地址，直接拒绝连接
- 设置 `NLTK_ALLOW_PROXIED_URLOPEN=1` 无效（它只管代理，管不了域名解析）

语料已通过镜像手动安装到 `%APPDATA%\nltk_data`。判断是否可用：

```powershell
D:\pythonproject\TextBlob-dev\TextBlob-dev\.venv\Scripts\python.exe -c "import nltk; nltk.data.find('corpora/brown'); print('OK')"
```

注意：`download_corpora` 最后打印的 `Finished.` **不代表成功**，它只代表循环跑完了。

## Docker 打包（可选）

### 前置条件（Windows 11 家庭版，2026-11-16 实测）

| 检查项 | 实测结果 |
|---|---|
| Docker Desktop | **4.99.0 (245822)**，client/server 均 **29.9.3**，per-user 安装，引擎 Running |
| WSL | **3.0.5.0**，内核 6.18.58.1-1，默认版本 2 |
| 虚拟化 | 已开启（HypervisorPresent = True） |
| Windows | 11 家庭版 10.0.26200，无 Hyper-V，只能走 WSL2 后端 |
| C 盘剩余 | 100 GB+，够用 |
| 管理员权限 | 启用功能、装 MSI、装 Docker 都需要 |

### 第一步：装 WSL（走官方 MSI，不要用 wsl --install）

**实测结论：`wsl --install --no-distribution` 在本机不可用。**

三次尝试，两次都断在 **59.9%**（报「与服务器的连接被重置」），点位完全一致，属稳定切断而非网络抖动。原因是它把「启用系统功能」和「下载 350 MB 本体」捆在一条命令里，下载一断整体失败。

拆成三步即可一次成功：

**① 启用两个可选功能**（管理员 PowerShell，纯本地，不联网）

```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

```powershell
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

两条都必须显示「操作成功完成」。若卡住不动，追加 `/LimitAccess` 强制只用本地组件库。

**② 重启电脑**（改的是内核组件，必须重启生效）

**③ 装 WSL 本体**

Store 通道（`winget install --id 9P9TQF7MRM4R --source msstore`）在本机报 **0x80073d21**，且与是否管理员**无关** —— 非提权会话同样报错，属于 AppX 部署链路问题。改用官方 MSI：

- 下载页：<https://github.com/microsoft/WSL/releases>（取 `wsl.<版本>.x64.msi`，约 350 MB）
- GitHub 直连本机只有 0.08 MB/s；用镜像 `https://gh-proxy.com/<原始GitHub链接>` 实测可达 **9 MB/s**
- 安装：`msiexec /i wsl.3.0.5.0.x64.msi`，或直接双击（UAC 点是）
- 验签：`Get-AuthenticodeSignature` 应为 `Valid`，签发者 Microsoft Corporation

**④ 验证**

```powershell
wsl --version
wsl --set-default-version 2
```

正常输出：`WSL 版本: 3.0.5.0`、`内核版本: 6.18.58.1-1`。`wsl -l -v` 显示「没有已安装的发行版」是正常的 —— Docker 会自建 `docker-desktop` 发行版，不需要手动装 Ubuntu。

### 第二步：装 Docker Desktop

从 <https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe> 下载（约 600 MB，本机实测 460 KB/s）。
注意 URL 里的 `%20` 必须保留，空格不编码的地址会失败。

Intel/AMD 机器选 **AMD64 (x64)**，不要选 ARM。

**③ 装好后启动**：接受协议，登录界面点「Skip」跳过。等左下角显示 **Engine running**。

**④ 验证**：

```powershell
docker --version
docker run --rm hello-world
```

### 国内网络：先配镜像加速器

拉取 `python:3.11-slim` 需要访问 Docker Hub，国内经常超时或直接失败。

Docker Desktop → **Settings → Docker Engine**，在原 JSON 里追加 `registry-mirrors`：

```json
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.1ms.run",
    "https://docker.xuanyuan.me"
  ]
}
```

保存后点 **Apply & Restart**（Docker 会重启引擎，约 30 秒）。

上述三个地址在 2026-11-16 实测可用：访问其 `/v2/` 返回 401，这是 registry 正常的鉴权挑战，说明服务在线。同批探测中 `dockerproxy.com` 已失效（超时），`docker.1panel.live` 返回 200 也可用。

想更稳可以用阿里云的专属地址（登录「容器镜像服务 → 镜像加速器」页面可复制，免费），格式形如 `https://xxxxx.mirror.aliyuncs.com`。

注意 `registry-mirrors` 只对**拉取公共镜像**生效，不影响 docker build 里 `pip install` 的源（那个由 Dockerfile 里的 `-i` 参数控制）。

### 构建与运行

```powershell
cd D:\pythonproject\textblob-web-app

docker build -t textblob-web .

docker run -d --name textblob-web -p 8501:8501 `
  -e BAIDU_APPID=你的APPID `
  -e BAIDU_SECRET=你的密钥 `
  textblob-web
```

然后访问 <http://localhost:8501>（浏览器里旧页面按 Ctrl+F5 刷新）。

本机实测：构建 **1.5 分钟**、镜像 **975 MB**、启动后健康检查 `200 ok`。停/起/看日志：

```powershell
docker stop textblob-web      # 停止
docker start textblob-web     # 再次启动（不用重新 build）
docker logs --tail 50 textblob-web
docker rm -f textblob-web     # 删掉容器
```

三点说明：

- **语料库直接打进镜像，不用 `-v` 挂载**。Dockerfile 里把项目下的 `nltk_data/` COPY 进 `/root/nltk_data` 并 `chmod -R go-w`。这样一条 `docker run` 就能用，换台机器也一样。**注意 `nltk_data/` 不在仓库里**，构建前要按「克隆后首次运行」第 3 步先复制到项目目录。
- **Dockerfile 里刻意没有** `RUN python -m textblob.download_corpora`：构建时访问不了被污染的 `raw.githubusercontent.com`，必然失败。
- **密钥用 `-e` 传入，不写进镜像**。`.dockerignore` 已排除 `.streamlit/`，避免密钥被烤进镜像层。

### 为什么不挂载语料目录（实测踩坑记录）

第一版用 `-v C:\Users\34833\AppData\Roaming\nltk_data:/root/nltk_data` 挂载，容器起来了、网页也是 200，但**所有需要语料的功能全挂**，报错是：

```
Resource 'brown' not found ... Refused, writable by other accounts
(a file planted or rewritten there would be loaded as trusted data)
```

原因是 **NLTK 3.10 起会拒绝读取「他人可写」的语料目录**，而 Windows 目录挂载进容器的权限固定显示为 `0777`（drvfs 特性，`chmod` 改不动），于是被安全校验直接判定不可信。这不是路径配错，换成哪个 Windows 目录都一样。

结论：**Windows 主机目录挂载给 NLTK 用这条路不可行**，语料必须走「打进镜像」，或挂 Docker 命名卷（volume）再 `docker cp` 进去。

### 验证容器内功能是否真的可用

```powershell
# 1. 语料是否都在（六项应全部输出 OK）
docker exec -w /app textblob-web python -c "import nltk; [print(p, 'OK' if nltk.data.find(p) else 'FAIL') for p in ['corpora/brown','corpora/wordnet','corpora/conll2000','corpora/movie_reviews','tokenizers/punkt_tab','taggers/averaged_perceptron_tagger_eng']]"

# 2. TextBlob 能否跑出结果
docker exec -w /app textblob-web python -c "from textblob import TextBlob; b=TextBlob('TextBlob is amazingly simple to use. What great fun!'); print(b.sentiment); print(b.noun_phrases)"

# 3. 整页 12 项功能能否渲染（AppTest，注意首次要放宽超时）
docker exec -w /app textblob-web python -c "from streamlit.testing.v1 import AppTest; at=AppTest.from_file('app.py', default_timeout=120); at.run(); print('异常', len(at.exception), '警告', len(at.warning), '分区', len(at.header))"
```

本机最终结果：六项语料全 OK；`Sentiment(polarity=0.3916..., subjectivity=0.4357...)`、名词短语 `['textblob', 'great fun']`；AppTest **异常 0 / 警告 0 / 分区 12**。

`AppTest` 用默认 3 秒超时会假报 `AppTest script run timed out` —— 容器内首次要训练名词短语提取器，慢是正常的，`default_timeout=120` 即可。

### 交付给别人

```powershell
docker save -o textblob-web.tar textblob-web
# 对方：
docker load -i textblob-web.tar
docker run -d --name textblob-web -p 8501:8501 -e BAIDU_APPID=xxx -e BAIDU_SECRET=xxx textblob-web
```

**本机已生成并验证过：`D:\pythonproject\textblob-web.tar`（212.5 MB），同目录还有 `textblob-web.tar 使用说明.txt`（可直接发给对方）。**
导出耗时 3.7 秒；再 `docker load` 回去 16.6 秒、输出 `Loaded image: textblob-web:latest`，镜像仍是 975 MB，说明 tar 完整可用。

对方只需装 Docker，不需要 Python、不需要语料、不需要改路径。975 MB 的镜像 `docker save` 出来只有 212 MB（层本身是压缩存放的），U 盘或网盘传都没问题。

### per-user 安装的两个坑（本次实际遇到并修复）

Docker Desktop 4.99 在这台机器上是 **per-user 安装**（日志 `Running per user installation`），和默认的管理员全局安装不同，踩了两个坑：

1. **引擎起不来，报 `failed to create virtual disk: The filename, directory name, or volume label syntax is incorrect.`**
   默认数据目录是 `C:\ProgramData\DockerDesktop\vm-data`（管理员安装才有权限），per-user 装不了。解决办法：在 `%APPDATA%\Docker\settings-store.json` 里加一行
   `"DataFolder": "C:\\Users\\<用户名>\\AppData\\Local\\Docker\\vm-data"`（改前先备份该文件），重启 Docker Desktop。

2. **数据盘残缺（vhdx 只有 96 MB），引擎仍然连不上**
   日志里 `wsl-bootstrap run --base-image ...docker-desktop.iso --data-disk <guid>` 显示数据盘没建全，`wsl\main\ext4.vhdx` 只有 96 MB。修复动作（容器里没有用户数据，可安全重来）：

   ```powershell
   # 关掉 Docker Desktop 后
   wsl --unregister docker-desktop
   Remove-Item "$env:LOCALAPPDATA\Docker\wsl" -Recurse -Force
   New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\Docker\wsl" | Out-Null
   # 再启动 Docker Desktop，它会自己重建发行版和数据盘
   ```

   本机照此操作后引擎一次恢复，`docker version` 显示服务端 29.9.3。

另外两点小噪音，不影响功能：

- `docker run` 报 `docker-credential-desktop executable file not found in %PATH%` → 老终端里 PATH 是安装前的快照，重开终端即可（用户 PATH 已含 `C:\Users\<用户名>\AppData\Local\Programs\DockerDesktop\resources\bin`）。
- 后端日志里 `netsh / powershell not found in %PATH%` → Docker 后端自己的 PATH 受限，只影响它探测端口保留区，不影响拉镜像和构建。

## 常见问题

**端口被占用** → 换 `--server.port 8502`。

**页面打不开** → 运行窗口不能关，关掉即停服。容器方式则 `docker ps` 看是否 Up。

**报 MissingCorpusError** → 语料目录被移动或删除，重新安装到 `%APPDATA%\nltk_data`；Docker 里则是构建时没把项目下的 `nltk_data/` 拷进去（该目录不在仓库中，需自备）。

**直接用 `python` 启动报错** → 用的是系统 3.15.2，必须用完整 venv 路径。

**docker 报 cannot connect to daemon** → Docker Desktop 没启动，等它显示 Engine running；拉不动镜像先查 `docker info` 里 `RegistryConfig.Mirrors` 是否为空。

