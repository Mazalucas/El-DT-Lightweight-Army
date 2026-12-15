#!/usr/bin/env ruby
# frozen_string_literal: true

# Protecciones DT — on/off, G1–G5 (ver vitals/config/guardrails.yaml).
#   ruby scripts/dt-guardrails.rb status | panel | apply --phrase | hook shell|cursor-shell|claude | git pre-commit | install-pre-commit

require_relative "lib/force_utf8"
require_relative "lib/dt_guardrails_common"
require "yaml"
require "json"
require "fileutils"
require "open3"
require "shellwords"

ROOT = DtGuardrailsCommon.root_dir
CONFIG = File.join(ROOT, "vitals/config/guardrails.yaml")
LOCAL = File.join(ROOT, "vitals/ops/guardrails.local.yaml")
PUBLISH_MARKER = File.join(ROOT, "vitals/ops/canonical-checkout.yaml")
HOOK_MARKER = "dt-guardrails-pre-commit"

COMMIT_LONG_ARGS = %w[
  --message --file --author --date --fixup --squash
  --reuse-message --reedit-message --template
].freeze
COMMIT_ARG_LETTERS = %w[m F C c t].freeze
SUDO_ARG_FLAGS = %w[-u -g -h -p -C -U -r -t --user --group --host --prompt --role --type].freeze
SHELL_WORDS = %w[if then else elif fi do done while until for command].freeze
WRAP_PREFIXES = %w[exec nohup xargs builtin eval].freeze
GUARDRAILS_OFF_PHRASES = %w[no apagar off].freeze
WRAP_FLAG_TAKES_ARG = %w[-p -0 -n -r -t -l -e -E -I].freeze
SQL_BINARIES = %w[psql mysql mariadb sqlite3 cockroach sqlcmd].freeze

def load_yaml(path)
  return {} unless File.exist?(path)

  YAML.safe_load(File.read(path)) || {}
end

def normalize_profile(val)
  s = case val
      when false then "off"
      when true then "on"
      else val.to_s.strip.downcase
      end
  return "on" if %w[on standard].include?(s)
  return "off" if s == "off"

  "off"
end

def effective_state
  project = load_yaml(CONFIG)
  local = load_yaml(LOCAL)
  if File.exist?(LOCAL) && !local["profile"].to_s.strip.empty?
    return [normalize_profile(local["profile"]), "local"]
  end

  [normalize_profile(project["profile"]), "proyecto"]
end

def protections_on?
  effective_state[0] == "on"
end

def official_checkout?
  File.exist?(PUBLISH_MARKER)
end

def config_write_path
  return LOCAL if official_checkout?
  # Si ya hay override local, seguimos escribiendo ahí (coherente con effective_state).
  return LOCAL if File.exist?(LOCAL)

  CONFIG
end

def write_profile!(value)
  path = config_write_path
  data = load_yaml(path)
  data["version"] = 1
  data["profile"] = value
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, data.to_yaml)
end

def msg_block(title, why, action)
  "#{title}\nPor qué: #{why}\nQué hacer: #{action}"
end

def split_operators(str)
  parts = []
  buf = +""
  in_s = false
  in_d = false
  i = 0
  s = str.to_s
  while i < s.length
    c = s[i]
    if !in_s && !in_d
      if c == "'"
        in_s = true
        buf << c
        i += 1
        next
      elsif c == '"'
        in_d = true
        buf << c
        i += 1
        next
      elsif c == "&" && s[i + 1] == "&"
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 2
        next
      elsif c == "|" && s[i + 1] == "|"
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 2
        next
      elsif c == "\n"
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 1
        next
      elsif c == "&"
        if s[i + 1] == ">" || buf.end_with?(">") || buf.end_with?("2>")
          buf << c
          i += 1
          next
        end
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 1
        next
      elsif c == "|"
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 1
        next
      elsif c == ";"
        parts << buf unless buf.strip.empty?
        buf = +""
        i += 1
        next
      end
    elsif in_s
      in_s = false if c == "'"
    elsif in_d
      if c == "\\" && i + 1 < s.length
        buf << c << s[i + 1]
        i += 2
        next
      end
      in_d = false if c == '"'
    end
    buf << c
    i += 1
  end
  parts << buf unless buf.strip.empty?
  parts
end

def tokenize_shell_part(part)
  begin
    Shellwords.split(part)
  rescue ArgumentError
    part.split(/\s+/)
  end
end

def split_segment_tokens(tokens)
  segs = []
  cur = []
  tokens.each do |t|
    if %w[&& || ; |].include?(t) || t.end_with?(";")
      segs << cur unless cur.empty?
      cur = []
      next
    end
    cur << t
  end
  segs << cur unless cur.empty?
  segs
end

def join_continuations(str)
  s = str.to_s
  out = +""
  in_s = false
  in_d = false
  i = 0
  while i < s.length
    c = s[i]
    if in_s
      in_s = false if c == "'"
      out << c
      i += 1
      next
    end
    if in_d
      if c == "\\" && i + 1 < s.length
        out << c << s[i + 1]
        i += 2
        next
      end
      in_d = false if c == '"'
      out << c
      i += 1
      next
    end
    if c == "'"
      in_s = true
    elsif c == '"'
      in_d = true
    elsif c == "\\" && s[i + 1] == "\n"
      i += 2
      next
    end
    out << c
    i += 1
  end
  out
end

def unwrap_token(tok)
  t = tok.to_s.sub(/\A[({]+/, "").sub(/[)};]+\z/, "")
  t
end

def parse_env_assignment(tok)
  m = tok.match(/\A([A-Za-z_][A-Za-z0-9_]*)=(.*)\z/)
  return nil unless m

  [m[1], m[2]]
end

def env_hash_from_list(list)
  h = {}
  list.each do |item|
    kv = parse_env_assignment(item)
    h[kv[0]] = kv[1] if kv
  end
  h
end

def env_list_from_hash(h)
  h.map { |k, v| "#{k}=#{v}" }
end

def merge_env_hash!(base, additions)
  additions.each do |item|
    kv = parse_env_assignment(item)
    base[kv[0]] = kv[1] if kv
  end
end

def collect_redirection_targets(tokens)
  targets = []
  i = 0
  while i < tokens.length
    tok = tokens[i]
    if tok.match?(/\A\d*>>?[^=&]+\z/) && !tok.match?(/\A\d*>>?&/)
      targets << tok.sub(/\A\d*>>?/, "")
    elsif tok.match?(/\A(>>?|<)\z/) || tok.match?(/\A\d+>>?\z/)
      targets << tokens[i + 1].to_s if i + 1 < tokens.length
    end
    i += 1
  end
  targets
end

def strip_redirections!(tokens)
  i = 0
  while i < tokens.length
    tok = tokens[i]
    if tok.match?(/\A\d*>>?&\d+\z/) || tok.match?(/\A\d*>>&\d+\z/) || tok == "&>" ||
       tok.match?(/\A\d*>>?[^=]+\z/) || tok.match?(/\A\d*<[^=]+\z/)
      tokens.delete_at(i)
      next
    end
    if tok.match?(/\A(>>?|<)\z/) || tok.match?(/\A\d+>>?\z/)
      tokens.delete_at(i)
      tokens.delete_at(i) if i < tokens.length && !tokens[i].start_with?("-")
      next
    end
    i += 1
  end
end

def segments(cmd)
  out = []
  persistent = {}
  split_operators(join_continuations(cmd)).each do |part|
    tokens = tokenize_shell_part(part)
    next if tokens.empty?

    split_segment_tokens(tokens).each do |raw|
      env, seg, persist, redirs = trim_segment(raw)
      merge_env_hash!(persistent, persist)
      segment_env = env_hash_from_list(env)
      effective = persistent.dup
      segment_env.each { |k, v| effective[k] = v }
      out << [env_list_from_hash(effective), seg, redirs] unless seg.empty?
    end
  end
  out
end

def git_hooks_path?(path)
  norm = path.to_s.gsub(%r{\A(?:\./)+}, "")
  norm.include?(".git/hooks") || norm.start_with?("git/hooks/")
end

def trim_segment(tokens)
  env = []
  persist = []
  t = tokens.map { |tok| unwrap_token(tok) }.reject(&:empty?)
  redir_targets = collect_redirection_targets(t)
  strip_redirections!(t)
  loop do
    break if t.empty?

    if t[0] =~ /\A[A-Za-z_][A-Za-z0-9_]*=/
      env << t.shift
      next
    end
    if t[0] == "export"
      t.shift
      while !t.empty? && t[0] =~ /\A[A-Za-z_][A-Za-z0-9_]*=/
        persist << t.shift
      end
      next
    end
    if t[0] == "!"
      t.shift
      next
    end
    if WRAP_PREFIXES.include?(t[0])
      t.shift
      while !t.empty? && t[0].start_with?("-") && !t[0].start_with?("--")
        flag = t.shift
        name = flag.split("=", 2)[0]
        t.shift if !flag.include?("=") && WRAP_FLAG_TAKES_ARG.include?(name)
      end
      next
    end
    if t[0] == "time"
      t.shift
      while !t.empty? && t[0].start_with?("-") && !t[0].start_with?("--")
        t.shift
      end
      next
    end
    if SHELL_WORDS.include?(t[0])
      t.shift
      next
    end
    if t[0] == "sudo"
      t.shift
      while !t.empty? && t[0].start_with?("-")
        flag = t.shift
        name = flag.split("=", 2)[0]
        t.shift if !flag.include?("=") && SUDO_ARG_FLAGS.include?(name)
      end
      next
    end
    if t[0] == "env"
      t.shift
      while !t.empty? && t[0] =~ /\A[A-Za-z_][A-Za-z0-9_]*=/
        env << t.shift
      end
      next
    end
    break
  end
  if t.empty?
    persist.concat(env)
    env = []
  end
  [env, t, persist, redir_targets]
end

def husky_zero?(env_vars)
  h = env_hash_from_list(env_vars)
  key = h.keys.find { |k| k.casecmp("HUSKY").zero? }
  key && h[key] == "0"
end

def git_hooks_path_in_env?(env_vars)
  env_vars.any? { |item| item.downcase.include?("core.hookspath") }
end

def git_token?(tok)
  File.basename(tok.to_s) == "git"
end

def no_verify_long?(tok)
  return false unless tok.to_s.start_with?("--")

  name = tok.split("=", 2)[0]
  name.length >= "--no-v".length && "--no-verify".start_with?(name)
end

def skip_git_global_option(seg, i)
  tok = seg[i]
  return i + 1 unless tok

  if tok.start_with?("--")
    return i + 1 if tok.include?("=")

    return i + 2 if %w[--git-dir --work-tree --namespace].include?(tok)

    return i + 1
  end
  return i + 1 unless tok.start_with?("-")

  return i + 2 if tok == "-C" || tok == "-c"

  return i + 1 if tok.include?("=")

  i + 1
end

def git_subcommand(seg)
  return nil unless git_token?(seg[0])

  i = 1
  while i < seg.length
    tok = seg[i]
    if tok.start_with?("-")
      i = skip_git_global_option(seg, i)
      next
    end
    return tok
  end
  nil
end

def index_of_git_subcommand(seg)
  return nil unless git_token?(seg[0])

  i = 1
  while i < seg.length
    tok = seg[i]
    unless tok.start_with?("-")
      return i
    end

    i = skip_git_global_option(seg, i)
  end
  nil
end

def short_cluster_no_verify?(flag)
  body = flag.start_with?("-") ? flag[1..-1] : flag.to_s
  body.each_char do |ch|
    return true if ch == "n"
    return false if COMMIT_ARG_LETTERS.include?(ch)
  end
  false
end

def commit_has_no_verify?(seg)
  sub_i = index_of_git_subcommand(seg)
  return false unless sub_i && seg[sub_i] == "commit"

  i = sub_i + 1
  while i < seg.length
    tok = seg[i]
    if tok == "--no-verify"
      return true
    end
    if tok.start_with?("--")
      name = tok.split("=", 2)[0]
      return true if name == "--no-verify"

      if COMMIT_LONG_ARGS.include?(name)
        i += tok.include?("=") ? 1 : 2
        next
      end
      i += 1
      next
    end
    if tok.start_with?("-")
      return true if short_cluster_no_verify?(tok)

      body = tok[1..-1]
      if body.chars.any? { |c| COMMIT_ARG_LETTERS.include?(c) } &&
         COMMIT_ARG_LETTERS.include?(body[-1])
        i += 2
        next
      end
    end
    i += 1
  end
  false
end

def g1_block(message_detail = nil)
  why = message_detail || "Sin esos controles pueden subir claves o archivos personales."
  [:block, msg_block(
    "Frené un commit que saltea los controles.",
    why,
    "Volvé a correr el comando sin saltear los controles (--no-verify, -n o HUSKY=0)."
  )]
end

def segment_path_targets(seg)
  cmd0 = File.basename(seg[0].to_s)
  return rm_targets(seg) if cmd0 == "rm"

  seg[1..-1].to_a.reject { |t| t.start_with?("-") }
end

def hook_tamper?(seg, redirs)
  cmd0 = File.basename(seg[0].to_s)
  if %w[rm mv chmod truncate].include?(cmd0)
    return true if segment_path_targets(seg).any? { |d| git_hooks_path?(d) }
  end
  (redirs || []).any? { |d| git_hooks_path?(d) }
end

def git_config_bypass?(seg)
  return false unless git_token?(seg[0]) && git_subcommand(seg) == "config"

  seg.join(" ").include?("--no-verify")
end

def check_g1(cmd)
  segments(cmd).each do |env, seg, redirs|
    next if seg.empty?

    if hook_tamper?(seg, redirs)
      return g1_block("Manipular .git/hooks evita los controles del repo.")
    end

    return g1_block("Un alias con --no-verify saltea los hooks.") if git_config_bypass?(seg)

    if husky_zero?(env) && git_token?(seg[0])
      return g1_block("HUSKY=0 desactiva los hooks de Git.")
    end
    next unless git_token?(seg[0])

    if git_hooks_path_in_env?(env)
      return g1_block("Cambiar core.hooksPath evita los hooks del repo.")
    end

    seg.each do |tok|
      if tok.downcase.include?("core.hookspath")
        return g1_block("Cambiar core.hooksPath evita los hooks del repo.")
      end
    end

    if seg.any? { |tok| no_verify_long?(tok) }
      return g1_block
    end

    return g1_block("git commit -n omite los hooks de pre-commit.") if commit_has_no_verify?(seg)
  end
  nil
end

def rm_flags_and_targets(tokens)
  flags = []
  targets = []
  rest = tokens[1..-1] || []
  cut = rest.index("--")
  head = cut ? rest[0...cut] : rest
  tail = cut ? rest[(cut + 1)..-1] : []
  head.each do |tok|
    if tok.start_with?("-") && tok != "-"
      flags << tok
    else
      targets << tok
    end
  end
  targets.concat(tail || [])
  [flags, targets]
end

def rm_destructive?(tokens)
  return false unless File.basename(tokens[0].to_s) == "rm"

  flags, = rm_flags_and_targets(tokens)
  long, short = flags.partition { |f| f.start_with?("--") }
  letters = short.map { |f| f.delete("-") }.join
  recursive = long.include?("--recursive") || letters.match?(/[rR]/)
  force = long.include?("--force") || letters.include?("f")
  recursive && force
end

def rm_targets(tokens)
  rm_flags_and_targets(tokens)[1]
end

def safe_rm_target?(dest)
  dest = dest.to_s.sub(/\A(?:\.\/)+/, "")
  return false if dest.nil? || dest.empty?
  return false if dest == "*" || dest == "."
  return false if dest.start_with?("/", "~", "$")
  return false if dest.include?("..")

  parts = dest.split("/")
  first = parts[0]
  last = parts[-1]
  return true if %w[output tmp].include?(first)
  return true if %w[node_modules dist build .next coverage .cache].include?(last)

  false
end

def push_forces?(seg)
  sub_i = index_of_git_subcommand(seg)
  return false unless sub_i

  seg[(sub_i + 1)..-1].any? do |tok|
    next true if tok == "--force" || tok.start_with?("--force=")
    next false if tok == "--force-with-lease" || tok.start_with?("--force-with-lease=")
    next true if tok.start_with?("+")
    next false unless tok.start_with?("-") && !tok.start_with?("--")

    tok[1..-1].include?("f")
  end
end

def clean_forces?(seg)
  sub_i = index_of_git_subcommand(seg)
  return false unless sub_i

  args = seg[(sub_i + 1)..-1] || []
  return false if args.include?("--dry-run")
  return false if args.any? do |tok|
    tok.start_with?("-") && !tok.start_with?("--") && tok[1..-1].include?("n")
  end

  i = sub_i + 1
  while i < seg.length
    tok = seg[i]
    if tok == "-e" || tok == "--exclude"
      i += 2
      next
    end
    if tok.start_with?("--exclude=")
      i += 1
      next
    end
    return true if tok == "--force" || tok.start_with?("--force=")
    if tok.start_with?("-") && !tok.start_with?("--") && tok[1..-1].include?("f")
      return true
    end

    i += 1
  end
  false
end

def branch_delete_force?(seg)
  return true if seg.include?("-D")

  sub_i = index_of_git_subcommand(seg)
  return false unless sub_i

  args = seg[(sub_i + 1)..-1]
  deleted = args.any? do |tok|
    tok == "--delete" || tok == "-d" ||
      (tok.start_with?("-") && !tok.start_with?("--") && tok[1..-1].include?("d"))
  end
  forced = args.any? do |tok|
    tok == "--force" || tok == "-f" ||
      (tok.start_with?("-") && !tok.start_with?("--") && tok[1..-1].include?("f"))
  end
  deleted && forced
end

def firebase_deploy_broad?(seg)
  tail = nil
  cmd0 = File.basename(seg[0].to_s)
  if cmd0 == "firebase" && seg[1] == "deploy"
    tail = seg[2..-1] || []
  elsif %w[npx bunx].include?(cmd0) && seg[1] == "firebase" && seg[2] == "deploy"
    tail = seg[3..-1] || []
  elsif cmd0 == "pnpm" && seg[1] == "dlx" && seg[2] == "firebase" && seg[3] == "deploy"
    tail = seg[4..-1] || []
  elsif cmd0 == "yarn" && seg[1] == "dlx" && seg[2] == "firebase" && seg[3] == "deploy"
    tail = seg[4..-1] || []
  else
    return false
  end
  !tail.any? { |tok| tok == "--only" || tok.start_with?("--only=") }
end

def sql_client_segment?(seg)
  return false if seg.empty?

  SQL_BINARIES.include?(File.basename(seg[0].to_s))
end

def push_delete_remote?(seg)
  return false unless git_token?(seg[0]) && git_subcommand(seg) == "push"

  return true if seg.include?("--delete") || seg.include?("--mirror")

  seg.any? { |t| t.start_with?(":") && t.length > 1 }
end

def checkout_discard_all?(seg)
  return false unless git_token?(seg[0]) && git_subcommand(seg) == "checkout"

  sub_i = index_of_git_subcommand(seg)
  args = seg[(sub_i + 1)..-1] || []
  return true if args == ["--", "."] || args == ["."]

  false
end

def restore_discard_all?(seg)
  return false unless git_token?(seg[0]) && git_subcommand(seg) == "restore"

  sub_i = index_of_git_subcommand(seg)
  args = seg[(sub_i + 1)..-1] || []
  return false if args.include?("--staged")

  args == ["."] || args == ["--", "."]
end

def stash_clear?(seg)
  git_token?(seg[0]) && git_subcommand(seg) == "stash" && seg.include?("clear")
end

def find_delete?(seg)
  File.basename(seg[0].to_s) == "find" &&
    seg.any? { |t| t == "-delete" || t.start_with?("--delete") }
end

def guardrails_apply_off?(seg)
  return false unless seg.join(" ").include?("dt-guardrails")

  apply_i = seg.index("apply")
  return false unless apply_i

  tail = seg[apply_i..-1]
  phrase_i = tail.index("--phrase")
  return false unless phrase_i && tail[phrase_i + 1]

  GUARDRAILS_OFF_PHRASES.include?(normalize_phrase(tail[phrase_i + 1]))
end

def sql_destructive_command?(cmd, seg_list)
  return false unless seg_list.any? { |_env, seg, _r| sql_client_segment?(seg) }

  text = cmd.to_s
  text.match?(/\bDROP\s+(TABLE|DATABASE|SCHEMA)\b/i) || text.match?(/\bTRUNCATE\s+TABLE\b/i)
end

def check_g5(cmd)
  seg_list = segments(cmd)
  if sql_destructive_command?(cmd, seg_list)
    return [:ask, msg_block(
      "Detecté un comando riesgoso.",
      "DROP/TRUNCATE puede borrar datos de la base.",
      "Confirmá con el usuario antes de ejecutarlo."
    )]
  end

  seg_list.each do |_env, seg, _redirs|
    next if seg.empty?

    risky = false
    reason = "Comando potencialmente destructivo."

    if guardrails_apply_off?(seg)
      risky = true
      reason = "Apagar las protecciones es decisión del usuario, no de la IA."
    end

    if File.basename(seg[0].to_s) == "rm" && rm_destructive?(seg)
      targets = rm_targets(seg)
      if targets.empty? || targets.any? { |d| !safe_rm_target?(d) }
        risky = true
        reason = "rm -rf puede borrar código o rutas fuera del proyecto."
      end
    end

    sub = git_subcommand(seg)
    if git_token?(seg[0]) && sub == "push" && (push_forces?(seg) || push_delete_remote?(seg))
      risky = true
      reason = "git push --force o --delete puede pisar historia remota."
    end

    risky = true if git_token?(seg[0]) && sub == "reset" && seg.include?("--hard")
    if checkout_discard_all?(seg)
      risky = true
      reason = "git checkout -- . descarta cambios sin commit."
    end
    if restore_discard_all?(seg)
      risky = true
      reason = "git restore . descarta cambios en el working tree."
    end
    if stash_clear?(seg)
      risky = true
      reason = "git stash clear borra todos los stashes."
    end
    if find_delete?(seg)
      risky = true
      reason = "find -delete borra archivos en masa."
    end
    if git_token?(seg[0]) && sub == "clean" && clean_forces?(seg)
      risky = true
      reason = "git clean -f borra archivos sin seguimiento."
    end
    if git_token?(seg[0]) && sub == "branch" && branch_delete_force?(seg)
      risky = true
      reason = "git branch -D borra una rama aunque no esté fusionada."
    end

    if firebase_deploy_broad?(seg)
      risky = true
      reason = "firebase deploy sin --only puede publicar más de lo previsto."
    end

    next unless risky

    return [:ask, msg_block(
      "Detecté un comando riesgoso.",
      reason,
      "Confirmá con el usuario antes de ejecutarlo."
    )]
  end
  nil
end

def result_severity(res)
  return 0 unless res

  res[0] == :block ? 2 : 1
end

def merge_shell_results(a, b)
  return b unless a
  return a unless b

  result_severity(a) >= result_severity(b) ? a : b
end

def extract_wrapped_commands(cmd)
  found = []
  s = cmd.to_s
  interp = /\b(?:\/usr\/bin\/)?(?:bash|sh|zsh|dash)\b/

  s.scan(/#{interp.source}(?:\s+[^\s|;&"]+)*\s+-c\s+'([^']*)'/m) { |m| found << m[0] }
  s.scan(/#{interp.source}(?:\s+[^\s|;&"]+)*\s+-c\s+"([^"]*)"/m) { |m| found << m[0] }
  s.scan(/\beval\s+'([^']*)'/) { |m| found << m[0] }
  s.scan(/\beval\s+"([^"]*)"/) { |m| found << m[0] }

  s.scan(/\$\(([^()]*)\)/) do |m|
    inner = m[0].to_s.strip
    found << inner unless inner.empty? || inner.start_with?("cat")
  end

  s.scan(/`([^`]*)`/) do |m|
    inner = m[0].to_s.strip
    found << inner unless inner.empty? || inner.start_with?("cat")
  end

  found.uniq
end

def evaluate_shell(cmd, depth = 0)
  return nil unless protections_on?

  res = check_g1(cmd) || check_g5(cmd)
  return res if depth >= 3

  extract_wrapped_commands(cmd).each do |inner|
    sub = evaluate_shell(inner, depth + 1)
    res = merge_shell_results(res, sub)
  end
  res
end

def staged_files
  out, st = Open3.capture2("git", "-C", ROOT, "diff", "--cached", "--name-only", "--diff-filter=ACMR")
  return [] unless st.success?

  out.split("\n").reject(&:empty?)
end

def check_g2
  return nil unless protections_on?

  staged_files.each do |rel|
    next unless DtGuardrailsCommon.staged_path_blocked?(rel)

    return [:block, msg_block(
      "G2: no podés commitear #{rel}",
      "Es archivo local o privado del DT.",
      "git reset HEAD -- #{rel} y volvé a intentar."
    )]
  end
  nil
end

def check_g3_warn
  return nil unless protections_on?

  warned = false
  staged_files.each do |rel|
    next unless DtGuardrailsCommon.quality_config?(rel)

    base = File.basename(rel)
    warn msg_block(
      "G3: tocás config de calidad (#{base}).",
      "No relajes reglas de lint o tipos sin OK del usuario.",
      "Si es intencional, seguí; si no, revertí el cambio."
    )
    warned = true
  end
  warned ? :warn : nil
end

def check_g4
  return nil unless protections_on?

  staged_files.each do |rel|
    diff, st = Open3.capture2("git", "-C", ROOT, "diff", "--cached", "-U0", "--", rel)
    next unless st.success?

    added = diff.each_line.select { |ln| ln.start_with?("+") && !ln.start_with?("+++") }.join
    DtGuardrailsCommon::SECRET_PATTERNS.each do |pat|
      next unless added.match?(pat)

      return [:block, msg_block(
        "G4: posible secreto en stage (#{rel})",
        "No subas claves al repo.",
        "Sacá el valor del stage y usá secretos del entorno."
      )]
    end
  end
  nil
end

def normalize_phrase(phrase)
  s = phrase.to_s.strip.downcase
  s = s.tr("í", "i")
  s = s.sub(/[.!?]+\z/, "")
  s.strip
end

def cmd_apply
  phrase = ""
  idx = ARGV.index("--phrase")
  phrase = ARGV[idx + 1].to_s if idx
  norm = normalize_phrase(phrase)

  if norm.start_with?("no entiendo")
    puts <<~EXP
      Son frenos automáticos: evitan commits con .env, saltear hooks con --no-verify, o subir claves por error.
      Ejemplo: si la IA hace git commit --no-verify, G1 lo frena.
      ¿Activás las protecciones? Sí (recomendado) / No / No entiendo, explicame qué es esto
    EXP
    return
  end

  on_phrases = %w[si yes y recomendado si (recomendado) activar]
  off_phrases = %w[no apagar off]

  if on_phrases.include?(norm)
    write_profile!("on")
    install_pre_commit!
    puts "Protecciones activadas (on)."
  elsif off_phrases.include?(norm)
    write_profile!("off")
    puts "Protecciones apagadas."
  else
    puts "Sin cambios."
  end
end

def cmd_status
  prof, scope = effective_state
  hook = DtGuardrailsCommon.pre_commit_has_dt?(ROOT) ? "instalado" : "falta"
  puts "guardrails: #{prof} (#{scope})"
  puts "pre-commit: #{hook}"
end

def cmd_panel
  puts <<~TXT
    ¿Activás las protecciones DT?
    · Sí (recomendado) — bloquea --no-verify, archivos locales y secretos en commit
    · No
    · No entiendo, explicame qué es esto
  TXT
end

def shell_exit_code(result)
  return 0 unless result

  result[0] == :block ? 1 : 3
end

def cmd_shell
  cmd = ""
  idx = ARGV.index("--command")
  cmd = ARGV[idx + 1].to_s if idx
  unless protections_on?
    exit 0
  end

  res = evaluate_shell(cmd)
  if res
    warn res[1]
    exit shell_exit_code(res)
  end
  exit 0
end

def read_stdin_json
  raw = STDIN.read
  return {} if raw.to_s.strip.empty?

  JSON.parse(raw)
rescue StandardError
  {}
end

def cursor_permission_json(result)
  return { "permission" => "allow" } unless result

  case result[0]
  when :block
    { "permission" => "deny", "user_message" => result[1].lines.first.to_s.strip,
      "agent_message" => result[1] }
  when :ask
    { "permission" => "ask", "user_message" => result[1].lines.first.to_s.strip,
      "agent_message" => result[1] }
  else
    { "permission" => "allow" }
  end
end

def cmd_cursor_shell
  unless protections_on?
    puts JSON.generate("permission" => "allow")
    exit 0
  end

  payload = read_stdin_json
  cmd = payload["command"].to_s
  res = evaluate_shell(cmd)
  puts JSON.generate(cursor_permission_json(res))
  exit 0
rescue StandardError
  puts JSON.generate("permission" => "allow")
  exit 0
end

def cmd_claude
  unless protections_on?
    exit 0
  end

  payload = read_stdin_json
  return exit 0 unless payload["tool_name"].to_s == "Bash"

  cmd = (payload["tool_input"] || {})["command"].to_s
  res = evaluate_shell(cmd)
  return exit 0 unless res

  decision = res[0] == :block ? "deny" : "ask"
  out = {
    "hookSpecificOutput" => {
      "hookEventName" => "PreToolUse",
      "permissionDecision" => decision,
      "permissionDecisionReason" => res[1]
    }
  }
  puts JSON.generate(out)
  exit 0
rescue StandardError
  exit 0
end

def cmd_git_pre_commit
  unless protections_on?
    exit 0
  end

  res = check_g2
  if res
    warn res[1]
    exit 1
  end
  check_g3_warn
  res = check_g4
  if res
    warn res[1]
    exit 1
  end
  exit 0
end

def pre_commit_hook_body
  <<~SH
    #!/usr/bin/env bash
    # #{HOOK_MARKER}
    root="$(git rev-parse --show-toplevel)"
    exec ruby "$root/scripts/dt-guardrails.rb" git pre-commit
  SH
end

def install_pre_commit!
  raw, = Open3.capture2("git", "-C", ROOT, "rev-parse", "--git-path", "hooks")
  dir = raw.strip
  dir = File.expand_path(dir, ROOT) unless dir.start_with?("/")
  FileUtils.mkdir_p(dir)
  dest = File.join(dir, "pre-commit")
  body = pre_commit_hook_body
  if File.exist?(dest) && !File.read(dest).include?(HOOK_MARKER)
    warn <<~WARN
      dt-guardrails: pre-commit existente y no es del DT; no lo pisé.
      Agregá al inicio del hook existente:
      ruby "$root/scripts/dt-guardrails.rb" git pre-commit || exit 1
    WARN
    return
  end
  File.write(dest, body)
  File.chmod(0o755, dest)
  warn "dt-guardrails: pre-commit instalado en #{dest}"
end

case ARGV[0]
when "status" then cmd_status
when "panel" then cmd_panel
when "apply" then cmd_apply
when "install-pre-commit" then install_pre_commit!
when "hook"
  case ARGV[1]
  when "shell" then cmd_shell
  when "cursor-shell" then cmd_cursor_shell
  when "claude" then cmd_claude
  else
    warn "hook: shell|cursor-shell|claude"
    exit 2
  end
when "git"
  cmd_git_pre_commit if ARGV[1] == "pre-commit"
else
  warn "Uso: status | panel | apply --phrase | hook shell|cursor-shell|claude | git pre-commit | install-pre-commit"
  exit 2
end