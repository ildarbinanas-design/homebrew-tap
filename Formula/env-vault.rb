class EnvVault < Formula
  desc "Secure environment variable vault for running commands with profiles"
  homepage "https://github.com/ildarbinanas-design/env-vault"
  version "1.0.0"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.0/env-vault-darwin-arm64.tar.gz"
      sha256 "8c6c3a7947923001d773490c1122dd68d9b1fcc3d297d0a906a99ebea813fa8a"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.0/env-vault-darwin-amd64.tar.gz"
      sha256 "4ae4ad3677e4f06e934c1284f5728880c9b3a95f23e77a45fcea498bbf0d47dc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.0/env-vault-linux-arm64.tar.gz"
      sha256 "57459b0b84801f25d3690d8d8158ec1cf817993e551cabc3462d52cdf6535a83"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.0/env-vault-linux-amd64.tar.gz"
      sha256 "ac163f1fd8dc9ffa5dc1634ba2e7dd002beded87d1539903247349385fa85d1b"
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
