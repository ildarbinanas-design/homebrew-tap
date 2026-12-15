class EnvVault < Formula
  desc "Secure environment variable vault for running commands with profiles"
  homepage "https://github.com/ildarbinanas-design/env-vault"
  version "0.5.0"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v0.5.0/env-vault-darwin-arm64.tar.gz"
      sha256 "ba16bc4812baac0cb97f5087501a5314968c636003e61344ad1fa82cac8d19ea"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v0.5.0/env-vault-darwin-amd64.tar.gz"
      sha256 "dc17ec3eae1ecffe9bbe28882e0cf5bc22789e1722ac92cc19249091d1e5e805"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v0.5.0/env-vault-linux-arm64.tar.gz"
      sha256 "9eccafbd632284314a5849e550835cfa971167897cae629b9ca54be34c81ddd1"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v0.5.0/env-vault-linux-amd64.tar.gz"
      sha256 "082878f1822aa516a016b251d14a41161725edbe3796e3ed9a4130d9c31d88b1"
    end
  end

  def install
    bin.install "env-vault"
    doc.install %w[README.md LICENSE THIRD_PARTY_NOTICES.md]
    generate_completions_from_executable(bin/"env-vault", "completion")
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/env-vault --version")

    # Profile mappings are metadata; this never opens a secret store.
    config = testpath/"config.yaml"
    system bin/"env-vault", "--config", config, "profile", "create", "brew-test"
    system bin/"env-vault", "--config", config, "profile", "add", "brew-test", "brew-token:BREW_TEST_TOKEN"
    show = "#{bin}/env-vault --config #{config} --json profile show brew-test"
    data = JSON.parse(shell_output(show)).fetch("data")
    assert_equal "brew-test", data.fetch("profile")
    assert_equal ["BREW_TEST_TOKEN"], data.fetch("secrets").map { |mapping| mapping.fetch("env") }
    system bin/"env-vault", "--config", config, "profile", "remove", "brew-test", "BREW_TEST_TOKEN"
    assert_empty JSON.parse(shell_output(show)).fetch("data").fetch("secrets")
  end
end
