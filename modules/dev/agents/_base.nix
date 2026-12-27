{
  context = "Respond in Japanese. Write code comments and commit messages in English.";

  sensitivePaths = [
    "/**/.env"
    "/**/.env.*"
    "/**/.npmrc"
    "/**/.netrc"
    "~/.ssh/*_rsa"
    "~/.ssh/*_dsa"
    "~/.ssh/*_ecdsa"
    "~/.ssh/*_ecdsa_sk"
    "~/.ssh/*_ed25519"
    "~/.ssh/*_ed25519_sk"
    "~/.gnupg/"
    "~/.aws/credentials"
    "~/.aws/sso/"
    "~/.aws/cli/cache/"
    "~/.aws/login/cache/"
    "~/.config/gcloud/application_default_credentials.json"
    "~/.config/gcloud/credentials.db"
    "~/.kube/config"
    "~/.docker/config.json"
    "~/.config/gh/hosts.yml"
    "~/.codex/auth.json"
    "~/.claude/.credentials.json"
    "~/.git-credentials"
    "~/.config/git/credentials"
    "~/.cargo/credentials.toml"
    "~/.pypirc"
  ];
}
