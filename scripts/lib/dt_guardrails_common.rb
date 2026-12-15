# frozen_string_literal: true

require "yaml"
require "open3"

# Rutas y patrones compartidos entre dt-guardrails.rb y dt-doctor.rb
module DtGuardrailsCommon
  SECRET_PATTERNS = [
    /sk-[a-zA-Z0-9_-]{20,}/,
    /(?:api[_-]?key|client[_-]?secret|password|auth[_-]?token)\s*[:=]\s*['"][^'"]{12,}['"]/i,
    /-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----/,
    /"private_key"\s*:\s*"-----BEGIN/,
    /AKIA[0-9A-Z]{16}/,
    /gh[pousr]_[A-Za-z0-9]{36}/,
    /github_pat_[A-Za-z0-9_]{22,}/,
    /(?:sk|rk)_live_[A-Za-z0-9]{16,}/,
    /xox[baprs]-[A-Za-z0-9-]{10,}/
  ].freeze

  H4_SKIP_PATH_FRAGMENTS = [
    ".example",
    "scan-repo",
    "scripts/test-dt-guardrails.sh",
    "tools/security/"
  ].freeze

  QUALITY_GLOBS = [
    ".eslintrc*", "eslint.config.*", "tsconfig*.json", ".prettierrc*", "prettier.config.*",
    "ruff.toml", ".ruff.toml", "pyproject.toml", "jest.config.*", "vitest.config.*",
    "biome.json", ".rubocop.yml", "firestore.rules"
  ].freeze

  LOCAL_ONLY = [
    ".env",
    "vitals/ops/session.yaml",
    "vitals/ops/canonical-checkout.yaml",
    "vitals/ops/verification-last.yaml",
    "vitals/ops/perfil-operador.yaml",
    "vitals/charter/proyecto.local.md"
  ].freeze

  LOCAL_GLOBS = [
    ".env.*",
    "*.credentials",
    "vitals/ops/*.local.yaml",
    "vitals/work/inbox/*/private",
    "vitals/work/inbox/*/private/**"
  ].freeze

  def self.root_dir
    ENV["DT_ROOT"] || File.expand_path("../..", __dir__)
  end

  def self.official_checkout?
    File.exist?(File.join(root_dir, "vitals/ops/canonical-checkout.yaml"))
  end

  def self.quality_config?(path)
    base = File.basename(path.to_s)
    QUALITY_GLOBS.any? { |g| File.fnmatch?(g, base, File::FNM_DOTMATCH | File::FNM_EXTGLOB) }
  end

  def self.env_file_allowed?(rel)
    return true if rel == ".env.example"
    return true if rel.match?(%r{\A\.env\.[^/]+\.example\z}o)

    false
  end

  def self.local_only_match?(rel)
    return false if env_file_allowed?(rel)
    return true if LOCAL_ONLY.include?(rel)
    return true if rel == ".env" || rel.start_with?(".env.")

    LOCAL_GLOBS.any? { |g| File.fnmatch?(g, rel, File::FNM_DOTMATCH | File::FNM_EXTGLOB) }
  end

  def self.publish_private_paths
    path = File.join(root_dir, "vitals/config/canonical-publish.yaml")
    return [], [] unless File.exist?(path)

    raw = YAML.safe_load(File.read(path)) || {}
    exact = (raw["private_exact"] || []).map { |p| p.sub(%r{\A/}, "") }
    prefixes = (raw["private_prefixes"] || []).map { |p| p.sub(%r{\A/}, "") }
    allow = (raw["private_allow"] || []).map { |p| p.sub(%r{\A/}, "") }
    [exact, prefixes, allow]
  end

  def self.staged_path_blocked?(rel)
    return true if local_only_match?(rel)

    return false unless official_checkout?

    exact, prefixes, allow = publish_private_paths
    return false if allow.include?(rel)

    return true if exact.include?(rel)

    prefixes.any? { |p| rel == p || rel.start_with?(p) }
  end

  def self.h4_scan_skip?(rel)
    H4_SKIP_PATH_FRAGMENTS.any? { |frag| rel.include?(frag) }
  end

  def self.pre_commit_has_dt?(root = root_dir)
    raw, st = Open3.capture2("git", "-C", root, "rev-parse", "--git-path", "hooks/pre-commit")
    return false unless st.success?

    path = raw.strip
    path = File.expand_path(path, root) unless path.start_with?("/")
    File.file?(path) && File.read(path).include?("dt-guardrails")
  rescue StandardError
    false
  end
end