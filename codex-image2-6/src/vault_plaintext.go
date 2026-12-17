package main

import (
	"errors"
	"os"
	"runtime"
)

// plaintextVault is opt-in only. It exists for restricted Codex processes that
// cannot access the Windows user's DPAPI context. The config file permissions
// still limit normal access, but the API key is recoverable from disk.
type plaintextVault struct{}

func (plaintextVault) Seal(key string) (storedSecret, error) {
	return storedSecret{Kind: "plaintext", Data: key}, nil
}

func (plaintextVault) Open(secret storedSecret) (string, error) {
	if secret.Kind != "plaintext" {
		return "", errors.New("当前配置使用 Windows 加密存储；请在明文模式下重新保存密钥")
	}
	return secret.Data, nil
}

func (plaintextVault) Delete(storedSecret) {}

func selectCredentialVault() (keyVault, error) {
	if runtime.GOOS == "windows" && os.Getenv("CODEX_IMAGE2_STORAGE") == "plaintext" {
		return plaintextVault{}, nil
	}
	return platformVault{}, nil
}
