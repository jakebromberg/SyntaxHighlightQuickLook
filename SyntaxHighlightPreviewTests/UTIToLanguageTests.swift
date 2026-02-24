import UniformTypeIdentifiers
import XCTest

final class UTIToLanguageTests: XCTestCase {

    // MARK: - Extension-based lookup

    func testCommonFileExtensions() {
        let cases: [(String, String)] = [
            ("swift", "swift"),
            ("py", "python"),
            ("js", "javascript"),
            ("ts", "typescript"),
            ("rs", "rust"),
            ("go", "go"),
            ("rb", "ruby"),
            ("java", "java"),
            ("c", "c"),
            ("cpp", "cpp"),
            ("m", "objectivec"),
            ("kt", "kotlin"),
            ("lua", "lua"),
            ("sql", "sql"),
            ("sh", "bash"),
            ("css", "css"),
            ("json", "json"),
            ("yaml", "yaml"),
            ("md", "markdown"),
        ]
        for (ext, expected) in cases {
            XCTAssertEqual(
                UTIToLanguage.language(forExtension: ext), expected,
                "Expected \(ext) -> \(expected)"
            )
        }
    }

    func testAlternateExtensions() {
        // Multiple extensions mapping to the same language
        XCTAssertEqual(UTIToLanguage.language(forExtension: "cxx"), "cpp")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "cc"), "cpp")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "hpp"), "cpp")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "mjs"), "javascript")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "cjs"), "javascript")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "jsx"), "javascript")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "tsx"), "typescript")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "yml"), "yaml")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "bash"), "bash")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "zsh"), "bash")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "htm"), "xml")
    }

    func testExtensionLookupIsCaseInsensitive() {
        XCTAssertEqual(UTIToLanguage.language(forExtension: "Swift"), "swift")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "PY"), "python")
        XCTAssertEqual(UTIToLanguage.language(forExtension: "Js"), "javascript")
    }

    func testUnknownExtensionReturnsNil() {
        XCTAssertNil(UTIToLanguage.language(forExtension: "xyz"))
        XCTAssertNil(UTIToLanguage.language(forExtension: ""))
        XCTAssertNil(UTIToLanguage.language(forExtension: "docx"))
    }

    // MARK: - UTType-based lookup

    func testUTTypeLookupWithFileExtension() {
        // Extension takes priority when available
        let result = UTIToLanguage.language(for: .plainText, fileExtension: "swift")
        XCTAssertEqual(result, "swift")
    }

    func testUTTypeLookupFallsBackToConformance() {
        // When extension is nil or unknown, falls back to UTType conformance
        let result = UTIToLanguage.language(for: .swiftSource, fileExtension: nil)
        XCTAssertEqual(result, "swift")
    }

    func testUTTypeLookupForCommonTypes() {
        let cases: [(UTType, String)] = [
            (.swiftSource, "swift"),
            (.cSource, "c"),
            (.cHeader, "c"),
            (.cPlusPlusSource, "cpp"),
            (.cPlusPlusHeader, "cpp"),
            (.objectiveCSource, "objectivec"),
            (.javaScript, "javascript"),
            (.json, "json"),
            (.xml, "xml"),
            (.yaml, "yaml"),
            (.shellScript, "bash"),
            (.pythonScript, "python"),
            (.rubyScript, "ruby"),
        ]
        for (type, expected) in cases {
            XCTAssertEqual(
                UTIToLanguage.language(for: type, fileExtension: nil), expected,
                "Expected \(type.identifier) -> \(expected)"
            )
        }
    }

    func testUTTypeReturnsNilForUnsupportedType() {
        let result = UTIToLanguage.language(for: .pdf, fileExtension: nil)
        XCTAssertNil(result)
    }

    func testExtensionTakesPriorityOverUTType() {
        // If extension says "typescript" but UTType says "javascript", extension wins
        let result = UTIToLanguage.language(for: .javaScript, fileExtension: "ts")
        XCTAssertEqual(result, "typescript")
    }
}
