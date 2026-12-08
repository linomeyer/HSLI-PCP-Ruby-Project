# frozen_string_literal: true

# Wandelt Ruby-Bericht.md über Chrome/Edge Headless in ein druckfertiges A4-PDF um.
# Aufruf:
#   ruby export_bericht_pdf.rb

require "tmpdir"
require "pathname"

def escape_html(str)
  str.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;").gsub('"', "&quot;")
end

ROOT    = Pathname.new(__dir__)
MD_PATH = ROOT.join("Ruby-Bericht.md")
PDF_OUT = ARGV[0] ? Pathname.new(ARGV[0]).expand_path : ROOT.join("Ruby-Bericht.pdf")

KEYWORDS = %w[
  class module def end if unless else elsif case when in then
  do loop while until return super yield self nil true false
  require include prepend refine using attr_reader attr_accessor
].freeze

TOKEN_RE = %r{
  (\#.*$)                           |
  ("(?:[^"\\]|\\.)*")               |
  (/(?:[^/\\]|\\.)*/)               |
  (:\w+)                            |
  (@@?\w+|\$\w+)                    |
  (\b[A-Z]\w*\b)                    |
  (\b\d+\b)                         |
  (\b[a-z_]\w*[?!]?\b)              |
  ([^\s\w]+|\s+)
}x

def highlight_ruby(code)
  code.lines.map do |line|
    chomp_line = line.chomp
    out = +""
    chomp_line.scan(TOKEN_RE) do |m|
      tok = Regexp.last_match(0)
      esc = escape_html(tok)
      out << if m[0]
               %(<span class="c-com">#{esc}</span>)
             elsif m[1]
               %(<span class="c-str">#{esc}</span>)
             elsif m[2] || m[3]
               %(<span class="c-sym">#{esc}</span>)
             elsif m[4]
               %(<span class="c-sig">#{esc}</span>)
             elsif m[5] || m[6]
               %(<span class="c-con">#{esc}</span>)
             elsif m[7] && KEYWORDS.include?(tok)
               %(<span class="c-kw">#{esc}</span>)
             else
               esc
             end
    end
    out
  end.join("\n")
end

def format_inline(text)
  # Inline-Code zuerst schützen, damit *, _, <, > darin unverändert bleiben
  codes = []
  step = text.gsub(/`([^`]+)`/) do
    codes << "<code>#{escape_html(Regexp.last_match(1))}</code>"
    "\x00CODE#{codes.size - 1}\x00"
  end

  escaped = escape_html(step)
  escaped.gsub!(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>")
  escaped.gsub!(/\*([^*]+)\*/, "<em>\\1</em>")
  escaped.gsub(/\x00CODE(\d+)\x00/) { codes[Regexp.last_match(1).to_i] }
end

def markdown_to_html(md)
  lines = md.gsub("\r\n", "\n").lines.map(&:chomp)
  html  = []
  i     = 0

  while i < lines.size
    line = lines[i]

    if line.strip.empty?
      i += 1
      next
    end

    # Fenced Code Block
    if line.start_with?("```")
      lang = line[3..].strip
      code_lines = []
      i += 1
      while i < lines.size && !lines[i].start_with?("```")
        code_lines << lines[i]
        i += 1
      end
      i += 1 # schliessendes ```
      raw_code = code_lines.join("\n")
      rendered = lang == "ruby" ? highlight_ruby(raw_code) : escape_html(raw_code)
      html << %(<pre><code>#{rendered}</code></pre>)
      next
    end

    # Horizontale Linie
    if line.strip == "---"
      html << "<hr>"
      i += 1
      next
    end

    # Überschriften
    if (m = line.match(/\A(\#{1,4})\s+(.+)\z/))
      level = m[1].length
      html << "<h#{level}>#{format_inline(m[2].strip)}</h#{level}>"
      i += 1
      next
    end

    # Markdown-Tabelle
    if line.start_with?("|") && i + 1 < lines.size && lines[i + 1].match?(/\A\|[\s\-:|]+\|\z/)
      headers = line.split("|")[1..-1].map(&:strip)
      i += 2 # Header + Trenner überspringen
      rows = []
      while i < lines.size && lines[i].start_with?("|")
        rows << lines[i].split("|")[1..-1].map(&:strip)
        i += 1
      end
      thead = "<thead><tr>" + headers.map { |h| "<th>#{format_inline(h)}</th>" }.join + "</tr></thead>"
      tbody = "<tbody>" + rows.map { |r| "<tr>" + r.map { |c| "<td>#{format_inline(c)}</td>" }.join + "</tr>" }.join + "</tbody>"
      html << "<table>#{thead}#{tbody}</table>"
      next
    end

    # Aufzählungsliste
    if line.start_with?("- ")
      items = []
      while i < lines.size && lines[i].start_with?("- ")
        items << "<li>#{format_inline(lines[i][2..].strip)}</li>"
        i += 1
      end
      html << "<ul>#{items.join}</ul>"
      next
    end

    # Normaler Absatz (mehrzeilige Absätze zusammenfassen)
    para = []
    while i < lines.size && !lines[i].strip.empty? &&
          !lines[i].start_with?("#", "```", "|", "- ") && lines[i].strip != "---"
      para << lines[i].strip
      i += 1
    end
    p_content = format_inline(para.join(" "))
    plain_first = para.first.gsub(/\A[*_]+/, "")
    cls = if para.size == 1 && plain_first.start_with?("PCP Team-Projekt")
            %( class="subtitle")
          elsif plain_first.start_with?("Quellen")
            %( class="sources")
          else
            ""
          end
    html << "<p#{cls}>#{p_content}</p>"
  end

  html.join("\n")
end

def find_browser
  candidates = [
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium"
  ]
  candidates.find { |p| File.exist?(p) }
end

browser = find_browser
abort "Kein Chrome oder Edge für den PDF-Export gefunden!" unless browser

body_html = markdown_to_html(MD_PATH.read(encoding: "UTF-8"))

full_html = <<~HTML
  <!DOCTYPE html>
  <html lang="de">
  <head>
    <meta charset="UTF-8">
    <title>Ruby – PCP Team-Projekt</title>
    <style>
      @page {
        size: A4;
        margin: 14mm 16mm 15mm 16mm;
      }
      * {
        box-sizing: border-box;
      }
      body {
        font-family: "Segoe UI", Calibri, -apple-system, Arial, sans-serif;
        font-size: 9.8pt;
        line-height: 1.42;
        color: #000000;
        background: #ffffff;
        margin: 0;
        padding: 0;
      }
      h1 {
        font-family: Cambria, Georgia, serif;
        font-size: 18pt;
        font-weight: 700;
        color: #000000;
        margin: 0 0 2pt 0;
        padding-bottom: 4pt;
        border-bottom: 2pt solid #B3122E;
      }
      p.subtitle {
        margin: 2pt 0 9pt 0;
        font-size: 9.2pt;
        color: #222222;
      }
      h2 {
        font-family: Cambria, Georgia, serif;
        font-size: 12.5pt;
        font-weight: 700;
        color: #B3122E;
        margin: 10pt 0 4pt 0;
        padding-bottom: 1.5pt;
        border-bottom: 0.75pt solid #E2D6DA;
        break-after: avoid;
        page-break-after: avoid;
      }
      h3 {
        font-family: Cambria, Georgia, serif;
        font-size: 10.6pt;
        font-weight: 700;
        color: #000000;
        margin: 8pt 0 3pt 0;
        break-after: avoid;
        page-break-after: avoid;
      }
      p {
        margin: 0 0 5.5pt 0;
        text-align: left;
        color: #000000;
      }
      ul {
        margin: 0 0 6pt 0;
        padding-left: 15pt;
      }
      li {
        margin-bottom: 3pt;
        color: #000000;
      }
      strong {
        color: #000000;
        font-weight: 650;
      }
      code {
        font-family: Consolas, "Courier New", monospace;
        font-size: 8.8pt;
        background: #F4F0F2;
        color: #000000;
        padding: 0.5pt 3pt;
        border-radius: 2.5pt;
      }
      pre {
        margin: 4.5pt 0 6.5pt 0;
        padding: 6pt 8.5pt;
        background: #F8F6F8;
        border: 0.6pt solid #DED8DF;
        border-left: 2.6pt solid #B3122E;
        border-radius: 3pt;
        overflow-x: hidden;
        break-inside: avoid;
        page-break-inside: avoid;
      }
      pre code {
        font-family: Consolas, "Courier New", monospace;
        font-size: 8.5pt;
        line-height: 1.32;
        background: transparent;
        padding: 0;
        color: #000000;
        white-space: pre-wrap;
      }
      /* Druckfreundliches Ruby-Syntax-Highlighting mit hohem Kontrast */
      .c-kw  { color: #A80F2A; font-weight: 700; }
      .c-sig { color: #A80F2A; font-weight: 700; }
      .c-con { color: #0B4F8A; font-weight: 600; }
      .c-str { color: #19662B; }
      .c-sym { color: #8A4B00; }
      .c-com { color: #55505C; font-style: italic; }

      table {
        width: 100%;
        border-collapse: collapse;
        margin: 4.5pt 0 6.5pt 0;
        font-size: 9.1pt;
        break-inside: avoid;
        page-break-inside: avoid;
      }
      th, td {
        border: 0.6pt solid #CFC8D0;
        padding: 3.5pt 6pt;
        text-align: left;
        vertical-align: top;
        color: #000000;
      }
      th {
        background: #F4F0F2;
        font-weight: 700;
        color: #000000;
      }
      p.sources {
        margin: 8pt 0 2pt 0;
        padding-top: 4pt;
        border-top: 0.6pt solid #DED8DF;
        font-size: 8.3pt;
        color: #333333;
        break-after: avoid;
        page-break-after: avoid;
      }
      p.sources ~ ul,
      p.sources ~ p {
        font-size: 8.3pt;
        line-height: 1.35;
        color: #333333;
        margin-top: 0;
        margin-bottom: 3pt;
      }
      p.sources ~ ul {
        padding-left: 13pt;
      }
      p.sources ~ ul li {
        font-size: 8.3pt;
        color: #333333;
        margin-bottom: 1.5pt;
      }
    </style>
  </head>
  <body>
  #{body_html}
  </body>
  </html>
HTML

require "fileutils"

Dir.mktmpdir("ruby_bericht_") do |dir|
  html_file = File.join(dir, "bericht.html")
  tmp_pdf   = File.join(dir, "bericht.pdf")
  File.write(html_file, full_html, encoding: "UTF-8")
  file_url = "file:///" + html_file.tr("\\", "/")

  ok = system(
    browser,
    "--headless",
    "--disable-gpu",
    "--no-pdf-header-footer",
    "--print-to-pdf=#{tmp_pdf}",
    file_url
  )
  abort "PDF-Export fehlgeschlagen!" unless ok && File.exist?(tmp_pdf)

  begin
    FileUtils.cp(tmp_pdf, PDF_OUT)
  rescue Errno::EACCES, Errno::EBUSY
    abort "HINWEIS: #{PDF_OUT.basename} ist gerade in einem PDF-Viewer geöffnet – bitte kurz schliessen und erneut starten!"
  end
end

pdf_bytes = PDF_OUT.binread
pages = pdf_bytes.scan(%r{/Type\s*/Page\b}).size
puts "Erstellt: #{PDF_OUT} (#{pages} Seiten)"
puts "ACHTUNG: Mehr als 5 Seiten (Limit laut Aufgabenstellung: max. 5)!" if pages > 5
