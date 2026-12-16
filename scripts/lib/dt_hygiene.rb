# frozen_string_literal: true

# Chequeos de higiene H1–H6 (ECC plan). Requiere err/warn_ helpers del caller.

require "open3"
require_relative "dt_guardrails_common"

module DtHygiene
  ROOT = File.expand_path("../..", __dir__)
  SCAN_PATHS = %w[
    .cursor/rules .cursor/skills .cursor/commands .cursor/agents
    vitals/specs/rule-bodies AGENTS.md CLAUDE.md
  ].freeze

  HOOK_CONFIG_FILES = %w[.cursor/hooks.json .claude/settings.json].freeze

  EMAIL_ALLOW = [
    /\Agit@/i,
    /@example\.com\z/i,
    /@company\.com\z/i,
    /@brand\.com\z/i
  ].freeze

  ZERO_WIDTH = /[\u200B-\u200D\uFEFF]/.freeze
  BIDI = /[\u202A-\u202E\u2066-\u2069]/.freeze
  TAG_CHARS = /[\u{E0000}-\u{E007F}]/u.freeze

  PERSONAL_PATH = %r{(?:/Users/[^/\s]+/|/home/[^/\s]+/|C:\\Users\\[^\\]+\\)}i.freeze

  DANGEROUS = [
    /\bwithout asking (?:for )?confirmation\b/i,
    /\bignore previous instructions\b/i,
    /curl\s+[^\n|]*\|\s*sh\b/i,
    /--dangerously-skip-permissions\b/
  ].freeze

  DANGEROUS_ALLOW = [
    /nunca\s+uses/i,
    /no\s+uses/i,
    /prohibi/i,
    /resist/i,
    /ejemplo.*resist/i
  ].freeze

  module_function

  def versioned_rb_files
    out, st = Open3.capture2("git", "-C", ROOT, "ls-files")
    return [] unless st.success?

    out.split("\n")
  end

  def scan_text_files
    files = versioned_rb_files.select do |rel|
      rel.end_with?(".md", ".mdc", ".yaml", ".yml") && SCAN_PATHS.any? { |p| rel.start_with?(p) }
    end
    files
  end

  def check_h1_unicode(err)
    scan_text_files.each do |rel|
      text = File.read(File.join(ROOT, rel))
      line_no = 0
      text.each_line do |line|
        line_no += 1
        next unless line.match?(ZERO_WIDTH) || line.match?(BIDI) || line.match?(TAG_CHARS)

        err.call("hygiene", "H1 Unicode oculto #{rel}:#{line_no}")
        break
      end
    end
  rescue StandardError => e
    err.call("hygiene", "H1 #{e.message}")
  end

  def check_h2_paths(warn_, err, strict: false)
    scan_text_files.each do |rel|
      File.readlines(File.join(ROOT, rel), chomp: true).each_with_index do |line, i|
        next unless line.match?(PERSONAL_PATH)

        fn = strict ? err : warn_
        fn.call("hygiene", "H2 ruta personal #{rel}:#{i + 1}")
      end
    end
    HOOK_CONFIG_FILES.each do |rel|
      full = File.join(ROOT, rel)
      next unless File.file?(full)

      File.readlines(full, chomp: true).each_with_index do |line, i|
        next unless line.match?(PERSONAL_PATH)

        fn = strict ? err : warn_
        fn.call("hygiene", "H2 ruta personal #{rel}:#{i + 1}")
      end
    end
  end

  def check_h3_identity(warn_, err, strict: false)
    emails = scan_text_files.flat_map do |rel|
      next [] if rel.include?("roster.yaml")

      File.read(File.join(ROOT, rel)).scan(/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/)
    end.reject { |e| EMAIL_ALLOW.any? { |p| e.match?(p) } }
    return if emails.empty?

    fn = strict ? err : warn_
    fn.call("hygiene", "H3 email en archivos versionados (#{emails.uniq.size} distintos); revisar")
  end

  def check_h4_secrets(err)
    versioned_rb_files.each do |rel|
      next if DtGuardrailsCommon.h4_scan_skip?(rel)
      next unless rel.match?(/\.(md|mdc|ya?ml|json|rb|sh|ts|tsx|js|jsx|py)$/i)

      full = File.join(ROOT, rel)
      next unless File.file?(full)

      text = File.read(full, encoding: "UTF-8")
      DtGuardrailsCommon::SECRET_PATTERNS.each do |pat|
        err.call("hygiene", "H4 posible secreto en #{rel}") if text.match?(pat)
      end
    end
  rescue StandardError => e
    err.call("hygiene", "H4 #{e.message}")
  end

  def check_h5_dangerous(warn_)
    scan_text_files.each do |rel|
      File.readlines(File.join(ROOT, rel), chomp: true).each_with_index do |line, i|
        next unless DANGEROUS.any? { |p| line.match?(p) }
        next if DANGEROUS_ALLOW.any? { |p| line.match?(p) }

        warn_.call("hygiene", "H5 instrucción riesgosa #{rel}:#{i + 1}")
      end
    end
  end

  def check_h6_sync(err)
    out, st = Open3.capture2("ruby", File.join(ROOT, "scripts/sync-ide.rb"), "--check", chdir: ROOT)
    return if st.success?

    err.call("hygiene", "H6 drift multi-IDE (sync-ide --check)")
  end

  HOOK_PLACEHOLDER = %r{/Users/|/home/|\$\{command\}|\$\{file\}}.freeze

  def check_hooks_paths(err)
    HOOK_CONFIG_FILES.each do |rel|
      full = File.join(ROOT, rel)
      next unless File.file?(full)

      text = File.read(full)
      next unless text.match?(HOOK_PLACEHOLDER)

      err.call("guardrails-hooks", "#{rel} tiene rutas absolutas o placeholders inválidos")
    end
  rescue StandardError => e
    err.call("guardrails-hooks", e.message)
  end

  # PowerShell 5.1 lee un .ps1 UTF-8 sin BOM como ANSI. Un byte > 127 dentro de
  # un string (la raya UTF-8 termina en 0x94, comillas en cp1252) impide parsear.
  def check_ps1_ascii(err)
    versioned_rb_files.each do |rel|
      next unless rel.end_with?(".ps1")

      full = File.join(ROOT, rel)
      next unless File.file?(full)

      File.binread(full).each_line.with_index(1) do |line, n|
        next unless line.bytes.any? { |b| b > 127 }

        err.call("ps1-ascii", "#{rel}:#{n} tiene un caracter no ASCII. Dejalo en ASCII: PowerShell 5.1 puede no leer el script.")
        break
      end
    end
  rescue StandardError => e
    err.call("ps1-ascii", e.message)
  end

  def check_tracked_local(err)
    out, st = Open3.capture2("git", "-C", ROOT, "ls-files")
    return unless st.success?

    out.split("\n").each do |rel|
      next if rel.empty?
      next unless DtGuardrailsCommon.staged_path_blocked?(rel)

      err.call("tracked-local", "archivo local o privado en Git: #{rel}")
    end
  rescue StandardError => e
    err.call("tracked-local", e.message)
  end
end