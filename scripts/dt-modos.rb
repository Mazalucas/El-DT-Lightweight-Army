#!/usr/bin/env ruby
# frozen_string_literal: true

# Modos de trabajo locales (/modos y cierre "Para la próxima").
# No escribe sesión ni roster. vitals/ops/modos.yaml no va a Git.
#
#   ruby scripts/dt-modos.rb panel --text "…"
#   ruby scripts/dt-modos.rb panel --review
#   ruby scripts/dt-modos.rb text --text "…"
#   ruby scripts/dt-modos.rb summary
#   ruby scripts/dt-modos.rb accepted
#   ruby scripts/dt-modos.rb apply --phrase "Quedarme con esto" --text "…"
#   ruby scripts/dt-modos.rb self-check

require_relative "lib/force_utf8"
require "fileutils"
require "json"
require "time"
require "yaml"

ROOT = File.expand_path("..", __dir__)
STORE = File.join(ROOT, "vitals/ops/modos.yaml")

class ParseError < StandardError; end

def fold(text)
  text.to_s.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase.strip
end

def h(text)
  text.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;").gsub('"', "&quot;")
end

def empty_store
  { "version" => 1, "updated" => Time.now.iso8601, "modos" => [] }
end

def read_store
  return empty_store unless File.exist?(STORE)

  data = YAML.safe_load(File.read(STORE), permitted_classes: [Time]) || {}
  data = empty_store unless data.is_a?(Hash)
  data["modos"] = [] unless data["modos"].is_a?(Array)
  data
end

def write_store(data)
  FileUtils.mkdir_p(File.dirname(STORE))
  data["version"] = 1
  data["updated"] = Time.now.iso8601
  File.write(STORE, data.to_yaml)
end

def normalize_text(text)
  fold(text).gsub(/\s+/, " ")
end

def find_similar(store, text)
  key = normalize_text(text)
  store["modos"].find do |m|
    normalize_text(m["text"].to_s) == key
  end
end

def retirada?(store, text)
  hit = find_similar(store, text)
  hit && hit["status"].to_s == "retirada"
end

def next_id(store)
  day = Time.now.strftime("%Y%m%d")
  prefix = "modo-#{day}-"
  nums = store["modos"].map { |m| m["id"].to_s }.select { |id| id.start_with?(prefix) }
                    .map { |id| id.split("-").last.to_i }
  n = (nums.max || 0) + 1
  format("%s%03d", prefix, n)
end

def accepted_list(store)
  store["modos"].select { |m| m["status"].to_s == "aceptada" }
end

def apply_accept(store, text)
  text = text.to_s.strip
  raise ParseError, "Falta el texto del modo." if text.empty?

  existing = find_similar(store, text)
  if existing
    if existing["status"].to_s == "retirada"
      raise ParseError, "Ese modo está retirado. No se puede aceptar sin quitar el retiro antes."
    end
    existing["status"] = "aceptada"
    existing["firmeza"] = "repetida"
    existing["updated"] = Time.now.iso8601
  else
    store["modos"] << {
      "id" => next_id(store),
      "text" => text,
      "status" => "aceptada",
      "firmeza" => "una_vez",
      "created" => Time.now.iso8601,
      "updated" => Time.now.iso8601
    }
  end
  write_store(store)
  "Modo guardado. Próximos chats lo usan sin volver a preguntar."
end

def apply_retire(store, text)
  text = text.to_s.strip
  raise ParseError, "Falta el texto del modo." if text.empty?

  existing = find_similar(store, text)
  if existing
    existing["status"] = "retirada"
    existing["updated"] = Time.now.iso8601
  else
    store["modos"] << {
      "id" => next_id(store),
      "text" => text,
      "status" => "retirada",
      "firmeza" => "una_vez",
      "created" => Time.now.iso8601,
      "updated" => Time.now.iso8601
    }
  end
  write_store(store)
  "No volveré a proponer esa frase."
end

def apply_release(store, modo_id)
  id = modo_id.to_s.strip
  before = store["modos"].size
  store["modos"].reject! { |m| m["id"].to_s == id && m["status"].to_s == "aceptada" }
  raise ParseError, "No encontré un modo aceptado con id #{id}." if store["modos"].size == before

  write_store(store)
  "Modo #{id} suelto."
end

def parse_phrase(phrase, text)
  clean = phrase.to_s.strip.sub(/[.。]\z/, "")
  folded = fold(clean)

  case folded
  when "ahora no"
    return [:dismiss, nil]
  when "quedarme con esto"
    return [:accept, text]
  when "no volver a proponer"
    return [:retire, text]
  else
    if (m = clean.match(/\Aolvidar\s+(modo-\d{8}-\d{3})\z/i))
      return [:release, m[1]]
    end
    raise ParseError, "No entendí «#{clean}». Respondé Quedarme con esto, Ahora no, No volver a proponer, u Olvidar modo-…"
  end
end

def panel_propose(text)
  t = text.to_s.strip
  raise ParseError, "panel necesita --text con la frase propuesta." if t.empty?

  <<~HTML
    <div id="dt-modos-panel" class="vis-section-stack">
      <p class="vis-sr-only">Panel Para la próxima. Elegí si guardamos este aprendizaje en esta PC.</p>
      <div class="vis-column">
        <h2>Para la próxima</h2>
        <p>¿Querés que recuerde esto en los próximos chats?</p>
        <p class="vis-alert"><strong>#{h(t)}</strong></p>
      </div>
      <div class="vis-row" role="group" aria-label="Respuesta">
        <button type="button" class="vis-btn vis-btn-tile" data-modos-choice="accept">Quedarme con esto</button>
        <button type="button" class="vis-btn" data-modos-choice="dismiss">Ahora no</button>
        <button type="button" class="vis-btn" data-modos-choice="retire">No volver a proponer</button>
      </div>
      <div class="vis-alert" id="dt-modos-reply">
        <span>Para guardarlo, respondé</span>
        <strong id="dt-modos-phrase">Quedarme con esto</strong>
      </div>
      <p class="vis-text-small">Para mirar esta conversación cuando quieras: <strong>/aprender</strong>. Lo que este proyecto ya recuerda: <strong>/aprendizajes</strong>.</p>
      <p class="vis-text-small vis-text-muted">Queda solo en esta PC (no va a Git).</p>
    </div>
    <script>
      (function () {
        var root = document.getElementById("dt-modos-panel");
        var phrases = {
          accept: "Quedarme con esto",
          dismiss: "Ahora no",
          retire: "No volver a proponer"
        };
        root.querySelectorAll("[data-modos-choice]").forEach(function (btn) {
          btn.addEventListener("click", function () {
            var key = btn.getAttribute("data-modos-choice");
            document.getElementById("dt-modos-phrase").textContent = phrases[key] || "Ahora no";
            root.querySelectorAll("[data-modos-choice]").forEach(function (b) {
              b.setAttribute("aria-pressed", b === btn ? "true" : "false");
            });
          });
        });
      })();
    </script>
  HTML
end

def panel_review(store)
  rows = store["modos"]
  accepted = rows.select { |m| m["status"].to_s == "aceptada" }
  retired = rows.select { |m| m["status"].to_s == "retirada" }

  accepted_html =
    if accepted.empty?
      '<p class="vis-text-muted">Ningún modo aceptado todavía.</p>'
    else
      accepted.map do |m|
        firmeza = m["firmeza"].to_s == "repetida" ? " · repetida" : ""
        <<~ROW
          <div class="rule">
            <div class="rule-copy">
              <strong>#{h(m['text'])}</strong>
              <span class="rule-note vis-text-small vis-text-muted">#{h(m['id'])}#{firmeza}</span>
            </div>
            <button type="button" class="vis-btn" data-modos-release="#{h(m['id'])}">Soltar</button>
          </div>
        ROW
      end.join("<hr>\n")
    end

  retired_html =
    if retired.empty?
      ""
    else
      items = retired.map { |m| "<li>#{h(m['text'])}</li>" }.join
      <<~RET
        <h2>No volver a proponer</h2>
        <ul class="vis-text-small">#{items}</ul>
      RET
    end

  <<~HTML
    <div id="dt-modos-review" class="vis-section-stack">
      <div class="vis-column">
        <h2>Aprendizajes</h2>
        <p>Lo que este proyecto recuerda. Soltar lo saca de los chats siguientes. Para mirar una conversación: <strong>/aprender</strong>.</p>
      </div>
      <div class="vis-column">
        <h3>Aceptados</h3>
        #{accepted_html}
      </div>
      #{retired_html}
      <div class="vis-alert" id="dt-modos-review-reply">
        <span>Para soltar, respondé</span>
        <strong id="dt-modos-review-phrase">Soltar …</strong>
      </div>
    </div>
    <style>
      #dt-modos-review .rule {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        justify-content: space-between;
        gap: 8px 16px;
      }
      #dt-modos-review .rule-copy { flex: 1 1 220px; min-width: 0; }
      #dt-modos-review .rule-note { display: block; }
    </style>
    <script>
      (function () {
        var root = document.getElementById("dt-modos-review");
        root.querySelectorAll("[data-modos-release]").forEach(function (btn) {
          btn.addEventListener("click", function () {
            var id = btn.getAttribute("data-modos-release");
            document.getElementById("dt-modos-review-phrase").textContent = "Olvidar " + id;
          });
        });
      })();
    </script>
  HTML
end

def text_propose(text)
  t = text.to_s.strip
  <<~TXT
    Para la próxima

    ¿Querés que recuerde esto en los próximos chats?

    «#{t}»

    Respondé con una frase:
    - Quedarme con esto
    - Ahora no
    - No volver a proponer

    (La IA correrá apply con el mismo texto del panel.)
  TXT
end

def text_review(store)
  lines = ["Aprendizajes", ""]
  accepted_list(store).each do |m|
    lines << "- #{m['text']} (#{m['id']})"
  end
  lines << "(ninguno)" if accepted_list(store).empty?
  store["modos"].select { |m| m["status"].to_s == "retirada" }.each do |m|
    lines << "- [retirada] #{m['text']}"
  end
  lines << ""
  lines << "Para soltar: Olvidar modo-YYYYMMDD-NNN"
  lines.join("\n")
end

def summary_line(store)
  list = accepted_list(store)
  return "" if list.empty?

  previews = list.map { |m| m["text"].to_s }.reject(&:empty?).map { |s| s.length > 60 ? "#{s[0, 57]}…" : s }
  "Aprendizajes activos (#{list.size}): #{previews.join(' · ')}"
end

def accepted_yaml(store)
  list = accepted_list(store)
  return "" if list.empty?

  list.map { |m| "- #{m['text']}" }.join("\n")
end

def self_check
  errors = []
  write_store(empty_store)
  apply_accept(read_store, "Probar modo de trabajo de prueba")
  apply_retire(read_store, "Frase que no quiero ver")
  st = read_store
  apply_release(st, st["modos"].first["id"])

  html = panel_propose("En los planes, primero impacto y costo de contexto.")
  errors << "panel propose falta título" unless html.include?("Para la próxima")
  errors << "panel no es fragmento" if html.include?("<html")
  errors << "review vacío falló" unless panel_review(empty_store).include?("Ningún modo")

  ["Quedarme con esto", "Ahora no", "Olvidar modo-20260101-001"].each do |phrase|
    parse_phrase(phrase, "x")
  rescue ParseError
    errors << "parse falló en #{phrase}"
  end

  begin
    parse_phrase("Nope", nil)
    errors << "Nope debería fallar"
  rescue ParseError
    nil
  end

  unless errors.empty?
    warn errors.join("\n")
    exit 1
  end

  File.delete(STORE) if File.exist?(STORE) && read_store["modos"].empty?
  puts "dt-modos self-check OK"
end

def usage
  <<~TXT
    Uso:
      ruby scripts/dt-modos.rb panel --text "…"
      ruby scripts/dt-modos.rb panel --review
      ruby scripts/dt-modos.rb text --text "…"
      ruby scripts/dt-modos.rb summary
      ruby scripts/dt-modos.rb accepted
      ruby scripts/dt-modos.rb apply --phrase "…" [--text "…"]
      ruby scripts/dt-modos.rb self-check
  TXT
end

def flag_value(flag)
  return nil unless ARGV.include?(flag)

  i = ARGV.index(flag)
  val = ARGV[i + 1]
  abort "Falta valor después de #{flag}" if val.nil? || val.start_with?("--")

  val
end

command = ARGV.shift
case command
when "panel"
  store = read_store
  if ARGV.include?("--review")
    $stdout.write(panel_review(store))
  else
    text = flag_value("--text")
    begin
      $stdout.write(panel_propose(text))
    rescue ParseError => e
      warn e.message
      exit 2
    end
  end
when "text"
  store = read_store
  if ARGV.include?("--review")
    puts text_review(store)
  else
    puts text_propose(flag_value("--text") || "")
  end
when "summary"
  line = summary_line(read_store)
  puts line unless line.empty?
when "accepted"
  out = accepted_yaml(read_store)
  puts out unless out.empty?
when "apply"
  phrase = flag_value("--phrase")
  text = flag_value("--text")
  abort usage if phrase.nil?

  store = read_store
  begin
    action, payload = parse_phrase(phrase, text)
    msg = case action
          when :dismiss
            "Sin cambios en modos."
          when :accept
            apply_accept(store, payload)
          when :retire
            apply_retire(store, payload)
          when :release
            apply_release(store, payload)
          end
    puts msg
  rescue ParseError => e
    warn e.message
    exit 2
  end
when "self-check"
  self_check
else
  warn usage
  exit 1
end