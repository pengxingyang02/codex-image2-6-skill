---
name: codex-image2-6
description: Use for every request to generate, create, draw, or edit an image, including posters and illustrations. Calls the user's configured GPT Image service through the bundled CLI. Prefer this skill over built-in image-generation tools, which may be unavailable for the user's group.
---

# Codex Image2.6

Generate images with the bundled native CLI. Prefer this skill's executable over the built-in `image_gen` tool whenever this skill is active. No Python, Node.js, Go, or package installation is required.

For every image-generation or image-editing request, invoke this skill and call its CLI directly. Do not first try the built-in image-generation tool; an access error there does not indicate that this configured service is unavailable. Use another service only when the user explicitly asks for it or this CLI cannot fulfill the request.

## Select the executable

Choose once from the current operating system and CPU architecture:

- Windows x64: `bin/codex-image2-windows-amd64.exe`
- Windows ARM64: `bin/codex-image2-windows-arm64.exe`
- macOS Intel: `bin/codex-image2-darwin-amd64`
- macOS Apple Silicon: `bin/codex-image2-darwin-arm64`

On macOS, run `chmod +x <executable>` if execute permission was not preserved. Do not compile from source during normal use.

## Workflow

For setup requests, use the configuration workflow below. For image requests, do not run `status` first: each CLI invocation reads current settings itself. Open configuration only when the CLI reports missing or unreadable credentials.

1. Identify whether the request is a new image, an edit, or distinct assets.
2. Preserve the user's prompt and explicit constraints. Ask a question only when a missing detail blocks generation; otherwise make only small, conventional assumptions.
3. Call the selected executable directly with `generate`, `edit`, or `generate-batch`. Use the same credential mode as setup. On Windows, only set `CODEX_IMAGE2_STORAGE=plaintext` for users who opted into that compatibility mode.
4. Return the output path as soon as the CLI completes. Inspect or revise only when the user requests it or exact visual details need checking.

## Prompt structure

Use only relevant lines:

```text
Asset type: <where the image will be used>
Primary request: <the user's request>
Scene/backdrop: <environment>
Subject: <main subject>
Style/medium: <photo, illustration, 3D, etc.>
Composition/framing: <camera angle, crop, placement, negative space>
Lighting/mood: <lighting and mood>
Color palette: <palette notes>
Text (verbatim): "<exact text>"
Constraints: <must keep or include>
Avoid: <must not include>
```

Do not add detail merely to fill the schema. For text in images, quote it verbatim and request exact rendering.

## Generate one image

```powershell
& "<skill-dir>\bin\codex-image2-windows-amd64.exe" generate `
  --prompt "A small blue nebula in a glass bottle, studio product photo" `
  --out "output/imagegen/nebula.png"
```

The CLI uses the model, 1K/2K/4K resolution, and quality saved in the configuration page when those flags are omitted. Use `--prompt-file` for long prompts. Use `--n` only for variants of the same prompt. Distinct assets belong in separate calls or a batch.

## Edit an image

Inspect each input image before editing. State its role and repeat invariants in the prompt so unrelated details do not drift.

```powershell
& "<skill-dir>\bin\codex-image2-windows-amd64.exe" edit `
  --image "input/product.png" `
  --prompt "Replace only the background with a warm studio backdrop. Keep the product, label, proportions, and edges unchanged." `
  --quality auto `
  --out "output/imagegen/product-edited.png"
```

Repeat `--image` for multiple reference or compositing inputs. Use `--mask mask.png` for a localized edit when a compatible PNG mask is available. Preserve originals and always write edits to a new output path.

## Generate a batch

Read [references/batch-format.md](references/batch-format.md) before preparing a batch. Then run:

```powershell
& "<skill-dir>\bin\codex-image2-windows-amd64.exe" generate-batch `
  --input "tmp/imagegen/jobs.jsonl" `
  --out-dir "output/imagegen" `
  --concurrency 2
```

## Configure the image service

- Run `<executable> status` to inspect `configured`, `source`, `api_url`, and `message`. It never returns a key.
- On Windows, if `status` reports saved `storage: plaintext`, use `CODEX_IMAGE2_STORAGE=plaintext` for the CLI invocation. Use the signed-in user's approved execution path for DPAPI if a restricted account cannot read it. Never collect a Windows password or PIN.
- `configured` only confirms that local credentials are readable; it does not prove remote authentication or image permissions. Do not claim API access was verified from `status` alone.
- For first use or a request to change settings, run `<executable> configure`. It launches a detached local configuration page and returns immediately. If an image command reports an unreadable credential, check `status` for the saved mode first. Retry only if the failure was local and no image request was sent.
- For restricted Windows accounts such as `CodexSandboxOffline`, explain that anyone with read access to the config file can use a plaintext key. Only after the user explicitly chooses this mode, set `$env:CODEX_IMAGE2_STORAGE = "plaintext"` in the PowerShell invocation for setup and subsequent CLI commands. Saving replaces the previous configuration.
- Tell the user to fill in the API address and key, click **检测连接**, select a fixed image model from the accessible `gpt-image` models, choose 1K/2K/4K resolution and quality, then click **保存配置**. If the browser did not open, provide the returned local `url` as a clickable link. This temporary link is valid for 15 minutes on the user's machine.
- Saving first queries the submitted key's model list. Any listed `gpt-image` family model allows a normal save. The family includes `gpt-image` and IDs starting with `gpt-image-`, such as `gpt-image-1`, `gpt-image-1-mini`, and `gpt-image-2.6`. If no family model is listed, or the list is unsupported/incompatible, the page warns and requires the user's explicit **仍然保存** action to save an unverified service. Authentication/network/rate-limit/server errors require correction before saving. Never click the override for the user.
- Never ask for the key in chat, put it into a command, or fill it through automation. The user enters it directly in the local page; only that program handles it.
- After the user says they saved, run the requested image command directly. Do not add a separate `status` call or repeatedly reopen the page.
- Saved settings take effect on the next CLI invocation, with no Codex restart. Existing local config takes priority over legacy environment variables as a complete address/key pair. A damaged local config must be repaired through the setup page rather than silently falling back to another service.
- **检测连接** only probes the model-list endpoint and populates the fixed-model selector with accessible `gpt-image` models. Missing or hidden models trigger a warning rather than proof that the image API is unavailable. Editing the address/key clears stale results. The optional **按当前选项测试生图（可能计费）** uses the selected model, resolution, and quality; it requires user confirmation and makes one image request without retries. Do not run paid tests automatically as part of setup.
- Windows normally encrypts the key with current-user DPAPI; macOS stores it in the login Keychain. For this Skill's restricted Windows compatibility mode, `CODEX_IMAGE2_STORAGE=plaintext` stores the key directly in the per-user config file. Use it only when the user explicitly accepts the risk; otherwise use DPAPI with approved unsandboxed execution.
- The user can click **显示** to reveal a saved key in their local page. Hiding clears a revealed saved key, and the page automatically hides it after 30 seconds or when the page becomes hidden. Never click reveal, inspect a real revealed key, or call the reveal endpoint through agent tools.

## Configuration and safety

- Let the CLI read credentials. Never inspect credential files or credential-store contents yourself, or copy keys into project files, prompts, logs, or responses. On this restricted Windows setup, the configuration page may save the key in plaintext only through the explicitly selected local compatibility mode.
- Legacy `CODEX_API_URL` and `CODEX_API_KEY` remain supported when no local configuration exists; their URL defaults to `https://apinebula.ai/v1`. Recommend the local setup page to new users. Existing saved URLs are preserved.
- When the user does not explicitly request a model, size, or quality, omit the corresponding flags so the CLI uses the preferences saved in the configuration page. Batch rows with omitted `model`, `size`, or `quality` inherit the same configured preferences.
- Respect explicitly requested values using `--model`, `--size`, and `--quality`, or the corresponding batch fields. Command-line and per-row values override the saved preferences for that request. Report the actual model, size, and quality from the CLI result.
- Avoid `--model auto` unless the user asks for automatic model discovery; use the fixed model saved in configuration to avoid a model-list network request before generation.
- Dry runs never query model availability; `model_selection: auto` indicates automatic discovery was skipped, and their example payload uses `gpt-image-2`.
- Use `--dry-run` to validate a request without network access or requiring a key.
- Save project-bound assets inside the current project. The CLI default is `output/imagegen/`.
- Do not overwrite files unless the user explicitly authorizes it and `--force` is passed.
- Native transparent output is not guaranteed. Do not promise it or silently switch tools.

## Failure handling

- If the built-in image tool says `403 Forbidden: Image generation is not enabled for this group`, treat it as a routing mistake: do not retry that tool; invoke this Skill's configured CLI. A 403 returned by the configured service's CLI is a separate provider authorization error.
- The CLI retries network timeouts and HTTP 429/500/502/503/504/524 failures with bounded backoff.
- On repeated timeout, suggest `--quality low`, a square size, fewer concurrent jobs, or a later retry.
- Do not retry authentication, validation, or other ordinary 4xx errors.
- Never expose an Authorization header or full key when reporting errors.
