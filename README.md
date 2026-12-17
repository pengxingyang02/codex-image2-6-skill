# Codex Image2.6

一个可配置的 Codex 图片生成 Skill。它通过 OpenAI 兼容接口生成或编辑图片，并允许在本地配置页中检测可访问模型、固定图片模型、选择 1K/2K/4K 分辨率和生成质量。

本项目 Fork 自 [`fengfengzhidao/codex-image2-skill`](https://github.com/fengfengzhidao/codex-image2-skill)，保留原项目历史与 MIT 许可证。当前 Fork 在原项目基础上增加了模型检测与固定选择、分辨率和质量偏好，以及相应的配置页和命令行支持。

## 主要功能

- 文生图、图片编辑和 JSONL 批量生成
- 检测当前 API Key 可访问的 `gpt-image` 系列模型
- 在配置页中固定使用指定图片模型
- 保存 1K、2K 或 4K 分辨率偏好
- 保存自动、低、中或高质量偏好
- 命令行参数可按单次任务覆盖已保存偏好
- Windows 默认使用当前用户 DPAPI，也支持显式选择明文兼容模式
- macOS 使用登录钥匙串保存密钥
- 内置 Windows x64/ARM64 与 macOS Intel/Apple Silicon 可执行文件
- API Key 不写入 Skill、项目文件或程序日志

默认图片模型为 `gpt-image-2.6-sunburst`，默认分辨率为 `2048x2048`（2K），默认质量为 `auto`。检测连接后，可以在配置页中改为服务实际提供的其他 `gpt-image` 模型和质量设置。

## 安装

可以直接让 Codex 安装此仓库：

```text
请帮我安装这个 Skill 到全局：
https://github.com/pengxingyang02/codex-image2-6-skill
```

也可以手动安装。

Windows PowerShell：

```powershell
git clone https://github.com/pengxingyang02/codex-image2-6-skill.git
Copy-Item codex-image2-6-skill\codex-image2-6 "$HOME\.codex\skills\codex-image2-6" -Recurse
```

macOS：

```bash
git clone https://github.com/pengxingyang02/codex-image2-6-skill.git
cp -R codex-image2-6-skill/codex-image2-6 ~/.codex/skills/codex-image2-6
chmod +x ~/.codex/skills/codex-image2-6/bin/codex-image2-darwin-*
```

首次安装后，如果 Codex 尚未识别新 Skill，请重新打开 Codex。

## 配置图片服务

安装后对 Codex 说：

```text
使用 $codex-image2-6，帮我配置图片服务。
```

本地配置页会引导你完成以下操作：

1. 输入 OpenAI 兼容服务的 API 地址和 API Key。
2. 点击“检测连接”，读取当前密钥可访问的模型列表。
3. 从检测到的 `gpt-image` 模型中选择要固定使用的模型。
4. 选择 1K、2K 或 4K 分辨率和生成质量。
5. 点击“保存配置”。

密钥只应在本地配置页中输入，不要发送到 Codex 聊天。检测连接只查询模型列表；“按当前选项测试生图”会实际发起一次可能计费的图片请求，需要用户单独确认。

Windows 默认使用当前用户的 DPAPI 加密。遇到系统加密失败时，可在文件资源管理器中双击 `配置图片服务.cmd`。启动器不会索要 Windows 密码或 PIN。后续生图需要在能够解密该配置的同一账户下运行。

如果受限账户（例如 `CodexSandboxOffline`）无法使用 DPAPI，可以选择明文兼容模式。**保存后，任何能读取配置文件的程序都能直接使用密钥。** 两种模式共用 `%APPDATA%\codex-image2\config.json`。切换时需在页面中重新输入密钥并保存，原配置会被覆盖。建议使用可撤销、限额的专用密钥。

仅在接受上述风险后，在运行配置、状态检查和生图命令的 PowerShell 会话里设置以下变量。关闭窗口后该变量失效。如要恢复加密，打开新窗口并用默认模式重新保存。

```powershell
$env:CODEX_IMAGE2_STORAGE = "plaintext"
```

配置在保存后立即对下一次命令生效，不需要重启 Codex。配置页链接在 15 分钟后失效，也可以手动关闭本地服务。

## 生成和编辑图片

Skill 允许自动匹配生图请求。如果新会话选中了内置工具，可以在请求中明确写出 `$codex-image2-6`。普通生图直接调用已保存的固定模型，跳过单独的状态检查和模型列表请求。内置工具返回的 403 与自定义服务的权限相互独立。

生成图片：

```text
使用 $codex-image2-6 生成一张图片：
一只戴着宇航员头盔的橘猫站在月球表面，远处可以看到地球，电影感灯光。
```

编辑图片：

```text
使用 $codex-image2-6 修改这张图片：
只把背景替换成雪山，人物、服装、姿势和构图保持不变。
```

未显式指定模型、分辨率或质量时，CLI 使用配置页中保存的偏好。单次任务可以通过 `--model`、`--size` 和 `--quality` 覆盖这些设置。

## CLI 用法

仓库中的 Skill 文件夹名为 `codex-image2-6`，为兼容已有本地配置和脚本，可执行文件仍保留 `codex-image2-*` 名称。

| 系统 | 可执行文件 |
| --- | --- |
| Windows x64 | `codex-image2-6/bin/codex-image2-windows-amd64.exe` |
| Windows ARM64 | `codex-image2-6/bin/codex-image2-windows-arm64.exe` |
| macOS Intel | `codex-image2-6/bin/codex-image2-darwin-amd64` |
| macOS Apple Silicon | `codex-image2-6/bin/codex-image2-darwin-arm64` |

打开配置页或查看配置状态：

```powershell
& "codex-image2-6/bin/codex-image2-windows-amd64.exe" configure
& "codex-image2-6/bin/codex-image2-windows-amd64.exe" status
```

生成图片：

```powershell
& "codex-image2-6/bin/codex-image2-windows-amd64.exe" generate `
  --prompt "A tiny blue nebula inside a glass bottle" `
  --out "output/imagegen/nebula.png"
```

编辑图片：

```powershell
& "codex-image2-6/bin/codex-image2-windows-amd64.exe" edit `
  --image "input.png" `
  --prompt "Replace only the background with a warm studio backdrop" `
  --out "output/imagegen/edited.png"
```

完整的 Codex 工作流见 [`codex-image2-6/SKILL.md`](codex-image2-6/SKILL.md)，批量格式见 [`batch-format.md`](codex-image2-6/references/batch-format.md)。

## 配置兼容性

为了让升级后的 Skill 继续读取已保存配置，本 Fork 有意保留下列内部标识：

| 项目 | 保留值 |
| --- | --- |
| Windows 配置 | `%APPDATA%\codex-image2\config.json` |
| macOS 配置 | `~/Library/Application Support/codex-image2/config.json` |
| macOS 钥匙串服务名 | `codex-image2` |
| 可执行文件前缀 | `codex-image2-*` |

因此，从原版 Skill 升级时不需要重新迁移配置。旧版环境变量 `CODEX_API_URL` 和 `CODEX_API_KEY` 仍受支持，但新安装建议使用本地配置页。

## 从源码构建

项目使用 Go 1.22，源码只依赖标准库。普通使用不需要安装 Go。

```powershell
$env:CGO_ENABLED = "0"
$env:GOOS = "windows"
$env:GOARCH = "amd64"
go build -trimpath -ldflags "-s -w" -o codex-image2-6/bin/codex-image2-windows-amd64.exe ./codex-image2-6/src
go test ./codex-image2-6/src
go vet ./codex-image2-6/src
```

## 安全说明

- 不要将真实 API Key 提交到 GitHub、项目文件、提示词、截图或聊天消息。
- 本地配置页仅监听 `127.0.0.1` 随机端口，并使用临时访问凭据和来源校验。
- Windows 默认使用 DPAPI。明文兼容模式下请勿同步、分享或提交配置文件。macOS 使用登录钥匙串。
- 模型列表中出现某个模型，只表示服务商声明该密钥可访问；实际图片接口是否可用仍以生成请求为准。
- 测试生图可能产生费用，程序不会自动执行该操作。

## 上游与许可证

- 上游项目：[`fengfengzhidao/codex-image2-skill`](https://github.com/fengfengzhidao/codex-image2-skill)
- 当前 Fork：[`pengxingyang02/codex-image2-6-skill`](https://github.com/pengxingyang02/codex-image2-6-skill)
- 许可证：[MIT](LICENSE)
