import XCTest

final class HTMLRendererTests: XCTestCase {

    // MARK: - Document structure

    func testRenderProducesValidHTMLDocument() {
        let html = HTMLRenderer.render(source: "hello", fileName: "test.txt", language: nil)

        XCTAssertTrue(html.contains("<!DOCTYPE html>"))
        XCTAssertTrue(html.contains("<html>"))
        XCTAssertTrue(html.contains("</html>"))
        XCTAssertTrue(html.contains("<head>"))
        XCTAssertTrue(html.contains("<body>"))
    }

    func testRenderIncludesHighlightJSViaCid() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"src="cid:hljs.js""#))
    }

    func testRenderReferencesBothThemeStylesheets() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"href="cid:theme-dark.css""#))
        XCTAssertTrue(html.contains(#"href="cid:theme-light.css""#))
        XCTAssertFalse(html.contains(#"href="cid:theme.css""#),
                       "Should use theme-dark.css/theme-light.css, not theme.css")
    }

    func testRenderUsesMediaQueriesForThemeStylesheets() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"media="(prefers-color-scheme: dark)""#))
        XCTAssertTrue(html.contains(#"media="(prefers-color-scheme: light)""#))
    }

    func testRenderIncludesColorSchemeMediaQueriesInInlineCSS() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains("prefers-color-scheme: dark"))
        XCTAssertTrue(html.contains("prefers-color-scheme: light"))
    }

    func testRenderDoesNotHardcodeDarkColors() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        // The old hardcoded dark background should not appear outside a media query
        // Instead, colors should be inside @media blocks
        XCTAssertFalse(html.contains("body {\n            background: #282c34;"),
                       "Dark colors should be inside a media query, not hardcoded")
    }

    func testRenderInvokesHighlightAll() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains("hljs.highlightAll()"))
    }

    // MARK: - File name header

    func testRenderShowsFileNameInHeader() {
        let html = HTMLRenderer.render(source: "code", fileName: "MyFile.swift", language: nil)

        XCTAssertTrue(html.contains(#"<div class="header">MyFile.swift</div>"#))
    }

    func testRenderEscapesFileNameInHeader() {
        let html = HTMLRenderer.render(source: "code", fileName: "file<script>.txt", language: nil)

        XCTAssertTrue(html.contains("file&lt;script&gt;.txt"))
        XCTAssertFalse(html.contains("file<script>.txt"))
    }

    // MARK: - Language class

    func testRenderSetsLanguageClassWhenProvided() {
        let html = HTMLRenderer.render(source: "let x = 1", fileName: "f.swift", language: "swift")

        XCTAssertTrue(html.contains(#"class="language-swift""#))
    }

    func testRenderUsesEmptyClassWhenLanguageIsNil() {
        let html = HTMLRenderer.render(source: "data", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"<code class="">"#))
    }

    // MARK: - HTML escaping

    func testRenderEscapesHTMLEntitiesInSource() {
        let source = #"if x < 10 && y > 5 { print("ok") }"#
        let html = HTMLRenderer.render(source: source, fileName: "f.swift", language: nil)

        XCTAssertTrue(html.contains("x &lt; 10 &amp;&amp; y &gt; 5"))
        XCTAssertTrue(html.contains("&quot;ok&quot;"))
        XCTAssertFalse(html.contains("x < 10"))
    }

    func testRenderEscapesAmpersandFirst() {
        // Ampersand must be escaped before other entities to avoid double-escaping
        let source = "a&b"
        let html = HTMLRenderer.render(source: source, fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains("a&amp;b"))
        XCTAssertFalse(html.contains("a&amp;amp;b"))
    }

    // MARK: - Line wrapping

    func testRenderWrapsEachLineInSpan() {
        let source = "line1\nline2\nline3"
        let html = HTMLRenderer.render(source: source, fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"<span class="line">line1</span>"#))
        XCTAssertTrue(html.contains(#"<span class="line">line2</span>"#))
        XCTAssertTrue(html.contains(#"<span class="line">line3</span>"#))
    }

    func testRenderPreservesEmptyLines() {
        let source = "a\n\nb"
        let html = HTMLRenderer.render(source: source, fileName: "f.txt", language: nil)

        // The empty line should produce an empty span
        XCTAssertTrue(html.contains(#"<span class="line">a</span>"#))
        XCTAssertTrue(html.contains(#"<span class="line"></span>"#))
        XCTAssertTrue(html.contains(#"<span class="line">b</span>"#))
    }

    func testRenderHandlesSingleLineSource() {
        let html = HTMLRenderer.render(source: "only one line", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains(#"<span class="line">only one line</span>"#))
    }

    // MARK: - CSS line numbers

    func testRenderIncludesLineNumberCSS() {
        let html = HTMLRenderer.render(source: "x", fileName: "f.txt", language: nil)

        XCTAssertTrue(html.contains("counter-reset: line"))
        XCTAssertTrue(html.contains("counter-increment: line"))
        XCTAssertTrue(html.contains("content: counter(line)"))
    }

    // MARK: - Edge cases

    func testRenderHandlesEmptySource() {
        let html = HTMLRenderer.render(source: "", fileName: "empty.txt", language: nil)

        XCTAssertTrue(html.contains("<!DOCTYPE html>"))
        XCTAssertTrue(html.contains(#"<span class="line"></span>"#))
    }
}
