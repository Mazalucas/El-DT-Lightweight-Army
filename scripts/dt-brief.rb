#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative "lib/dt_brief"

ROOT = DtBrief.root_dir
Dir.chdir(ROOT)

cmd = ARGV[0].to_s
case cmd
when "uso"
  u = DtBrief.resolve_uso
  if u.nil?
    puts ""
    exit 1
  end
  puts u
  exit 0
when "missing-uso"
  exit(DtBrief.uso_missing? ? 0 : 1)
when "set-uso"
  val = ARGV[1].to_s
  path = DtBrief.set_uso(val)
  puts path
  exit 0
when "write-path"
  val = ARGV[1].to_s
  puts DtBrief.write_path_for_uso(val)
  exit 0
else
  warn "uso: ruby scripts/dt-brief.rb uso|missing-uso|set-uso <valor>|write-path <valor>"
  exit 2
end