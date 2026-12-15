# frozen_string_literal: true

require "fileutils"

# Lectura/escritura de `uso` en vitals/charter (local primero).
module DtBrief
  USO_VALUES = %w[app asistente proyecto vida].freeze
  USO_UNSET = "a confirmar"

  def self.root_dir
    ENV["DT_ROOT"] || File.expand_path("../..", File.dirname(__FILE__))
  end

  def self.path_local
    File.join(root_dir, "vitals/charter/proyecto.local.md")
  end

  def self.path_versioned
    File.join(root_dir, "vitals/charter/proyecto.md")
  end

  def self.official_checkout?
    File.exist?(File.join(root_dir, "vitals/ops/canonical-checkout.yaml"))
  end

  def self.parse_uso(text)
    return nil if text.nil? || text.strip.empty?

    if text =~ /## Uso del checkout\s*\n\s*uso:\s*([^\n]+)/i
      val = Regexp.last_match(1).strip.downcase
      return normalize_uso(val)
    end
    nil
  end

  def self.normalize_uso(val)
    v = val.to_s.strip.downcase
    return USO_UNSET if v.empty? || v == "(a confirmar)"
    return v if USO_VALUES.include?(v) || v == USO_UNSET

    nil
  end

  def self.resolve_uso
    local = File.exist?(path_local) ? parse_uso(File.read(path_local)) : nil
    return local unless local.nil?

    return nil unless File.exist?(path_versioned)

    parse_uso(File.read(path_versioned))
  end

  def self.uso_missing?
    resolve_uso.nil?
  end

  def self.uso_needs_local_brief?(uso)
    u = normalize_uso(uso)
    return true if official_checkout?
    return true if %w[vida asistente].include?(u)

    false
  end

  def self.write_path_for_uso(uso)
    uso_needs_local_brief?(uso) ? path_local : path_versioned
  end

  def self.effective_brief_for_freshness
    return path_local if File.exist?(path_local)

    path_versioned if File.exist?(path_versioned)
  end

  USO_SECTION = "## Uso del checkout\n\nuso: %<uso>s\n"

  def self.ensure_brief_file(path)
    return if File.exist?(path)

    FileUtils.mkdir_p(File.dirname(path))
    File.write(
      path,
      <<~MD
        # Brief del proyecto

        _Última actualización: #{Time.now.strftime('%Y-%m-%d')}_

        ## Qué es

        (a confirmar)

        ## Para quién

        (a confirmar)

        ## Objetivo (30 / 90 días)

        (a confirmar)

        ## Fuera de alcance

        (a confirmar)

        ## Restricciones

        (a confirmar)
      MD
    )
  end

  def self.upsert_uso(path, uso)
    u = normalize_uso(uso) || USO_UNSET
    ensure_brief_file(path)
    text = File.read(path)
    block = format(USO_SECTION, uso: u)
    if text.match?(/## Uso del checkout/i)
      text = text.sub(/## Uso del checkout\s*\n(?:uso:\s*[^\n]+\n)?/i, block)
    else
      text = text.rstrip + "\n\n" + block
    end
    File.write(path, text)
  end

  def self.migrate_versioned_to_local_if_needed(new_uso)
    return unless uso_needs_local_brief?(new_uso)
    return unless File.exist?(path_versioned)
    return if File.exist?(path_local)

    FileUtils.mkdir_p(File.dirname(path_local))
    FileUtils.cp(path_versioned, path_local)
  end

  def self.set_uso(uso)
    u = normalize_uso(uso)
    u = USO_UNSET if u.nil?
    migrate_versioned_to_local_if_needed(u)
    path = write_path_for_uso(u)
    upsert_uso(path, u)
    path
  end
end