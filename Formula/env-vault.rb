class EnvVault < Formula
  desc "Secure environment variable vault for running commands with profiles"
  homepage "https://github.com/ildarbinanas-design/env-vault"
  version "1.0.1"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.1/env-vault-darwin-arm64.tar.gz"
      sha256 "61c29cab1030d9aedc0bf897ddcc9d21e356d8b1037957899f2600d02ce7070d"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.1/env-vault-darwin-amd64.tar.gz"
      sha256 "d656c06d2d527148bb43bf6a37498bf5b7e411ba74a16acbc9588106f5d344d1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.1/env-vault-linux-arm64.tar.gz"
      sha256 "a31a85602fd6b0b68772d25618d785c289170835c82e4e2cd3f97cb00f763194"
    end

    on_intel do
      url "https://github.com/ildarbinanas-design/env-vault/releases/download/v1.0.1/env-vault-linux-amd64.tar.gz"
      sha256 "3f63bbfe12b948c75f27834940c3c12006556c1b0555b5ace1fec45441d9f57c"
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
