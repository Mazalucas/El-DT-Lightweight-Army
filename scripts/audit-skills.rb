#!/usr/bin/env ruby
# frozen_string_literal: true
# Contrato de skills: frontmatter y commands-meta.
# Exit 1 si hay errores. Los WARN no fallan.

require "yaml"

ROOT = File.expand_path("..", __dir__)
SRC = File.join(ROOT, ".cursor/skills")

errors = []
warns = []

def frontmatter(text)
  return nil unless text.start_with?("---")

  parts = text.split(/^---\s*$/, 3)
  return nil if parts.length < 3

  YAML.safe_load(parts[1])
rescue StandardError
  nil
end

meta_path = File.join(ROOT, "vitals/config/commands-meta.yaml")
meta = YAML.safe_load(File.read(meta_path), permitted_classes: [])
commands = meta.is_a?(Hash) ? meta["commands"] : nil
unless commands.is_a?(Hash)
  errors << "commands-meta.yaml sin commands"
  commands = {}
end

commands.each do |cmd, cfg|
  next unless cfg.is_a?(Hash)

  skill = cfg["skill"]
  next if skill.nil? || skill.to_s.strip.empty?

  path = File.join(SRC, skill, "SKILL.md")
  errors << "/#{cmd} apunta a skill '#{skill}' y no existe #{path.sub(ROOT + "/", "")}" unless File.exist?(path)
end

standard = File.join(ROOT, "vitals/specs/skill-standard.md")
errors << "falta vitals/specs/skill-standard.md" unless File.exist?(standard)

Dir.glob(File.join(SRC, "**", "SKILL.md")).sort.each do |path|
  rel = path.sub(ROOT + "/", "")
  folder = File.basename(File.dirname(path))
  text = File.read(path)
  data = frontmatter(text)
  unless data.is_a?(Hash) && data["name"].to_s != "" && data["description"].to_s != ""
    errors << "#{rel}: frontmatter sin name y description"
    next
  end
  errors << "#{rel}: name '#{data["name"]}' distinto de la carpeta '#{folder}'" if data["name"] != folder
  warns << "#{rel}: description sin 'Use when'" unless data["description"].include?("Use when")
end

warns.each { |w| warn "WARN #{w}" }
if errors.empty?
  puts "audit-skills: OK (#{Dir.glob(File.join(SRC, "**", "SKILL.md")).size} skills)"
  exit 0
end

errors.each { |e| warn "ERROR #{e}" }
exit 1
