import Foundation

/// Builds an HTML document that syntax-highlights source code using highlight.js.
enum HTMLRenderer {
    /// Renders source code into a complete HTML document with syntax highlighting.
    /// - Parameters:
    ///   - source: The source code text.
    ///   - fileName: The file name shown in the header bar.
    ///   - language: The highlight.js language identifier, or `nil` for auto-detection.
    /// - Returns: A UTF-8 HTML string.
    static func render(source: String, fileName: String, language: String?) -> String {
        let escaped = escapeHTML(source)
        let langClass = language.map { "language-\($0)" } ?? ""

        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8">
        <link rel="stylesheet" href="cid:theme-dark.css" media="(prefers-color-scheme: dark)">
        <link rel="stylesheet" href="cid:theme-light.css" media="(prefers-color-scheme: light)">
        <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: ui-monospace, "SF Mono", Menlo, Consolas, monospace;
            font-size: 12px;
            line-height: 1.5;
        }
        .header {
            padding: 8px 16px;
            font-size: 11px;
            position: sticky;
            top: 0;
            z-index: 1;
        }
        pre {
            margin: 0;
            padding: 12px 0;
            overflow-x: auto;
        }
        code {
            counter-reset: line;
        }
        code .line {
            display: block;
            padding: 0 16px 0 60px;
            position: relative;
            min-height: 1.5em;
        }
        code .line::before {
            counter-increment: line;
            content: counter(line);
            position: absolute;
            left: 0;
            width: 44px;
            text-align: right;
            -webkit-user-select: none;
            user-select: none;
        }
        .hljs { background: transparent; }
        @media (prefers-color-scheme: dark) {
            body { background: #282c34; color: #abb2bf; }
            .header { background: #21252b; color: #636d83; border-bottom: 1px solid #181a1f; }
            code .line::before { color: #495162; }
        }
        @media (prefers-color-scheme: light) {
            body { background: #fafafa; color: #383a42; }
            .header { background: #eaeaeb; color: #696c77; border-bottom: 1px solid #d0d0d0; }
            code .line::before { color: #9d9d9f; }
        }
        </style>
        </head>
        <body>
        <div class="header">\(escapeHTML(fileName))</div>
        <pre><code class="\(langClass)">\(wrapLines(escaped))</code></pre>
        <script src="cid:hljs.js"></script>
        <script>hljs.highlightAll();</script>
        </body>
        </html>
        """
    }

    private static func escapeHTML(_ string: String) -> String {
        string
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    private static func wrapLines(_ escaped: String) -> String {
        escaped
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { "<span class=\"line\">\($0)</span>" }
            .joined(separator: "\n")
    }
}
