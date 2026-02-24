import UniformTypeIdentifiers

/// Maps file extensions and UTIs to highlight.js language identifiers.
enum UTIToLanguage {
    /// Returns the highlight.js language identifier for a given file extension,
    /// or `nil` to let highlight.js auto-detect.
    static func language(forExtension ext: String) -> String? {
        extensionMap[ext.lowercased()]
    }

    /// Returns the highlight.js language identifier for a given UTType,
    /// falling back to file extension lookup.
    static func language(for type: UTType, fileExtension ext: String?) -> String? {
        if let ext, let lang = language(forExtension: ext) {
            return lang
        }
        for (uti, lang) in utiMap {
            if type.conforms(to: uti) {
                return lang
            }
        }
        return nil
    }

    private static let extensionMap: [String: String] = [
        // C family
        "c": "c", "h": "c",
        "cpp": "cpp", "cxx": "cpp", "cc": "cpp", "hpp": "cpp", "hxx": "cpp",
        "m": "objectivec", "mm": "objectivec",

        // Swift / Apple
        "swift": "swift",

        // Web
        "js": "javascript", "mjs": "javascript", "cjs": "javascript",
        "ts": "typescript", "tsx": "typescript",
        "jsx": "javascript",
        "css": "css", "scss": "scss", "less": "less",
        "html": "xml", "htm": "xml", "xml": "xml", "svg": "xml",

        // JVM
        "java": "java",
        "kt": "kotlin", "kts": "kotlin",
        "scala": "scala",
        "groovy": "groovy",

        // Systems
        "rs": "rust",
        "go": "go",

        // Scripting
        "py": "python",
        "rb": "ruby",
        "pl": "perl", "pm": "perl",
        "php": "php",
        "lua": "lua",
        "r": "r",

        // Shell
        "sh": "bash", "bash": "bash", "zsh": "bash",
        "fish": "shell",

        // Data / config
        "json": "json",
        "yaml": "yaml", "yml": "yaml",
        "toml": "ini",
        "ini": "ini", "cfg": "ini",
        "plist": "xml",

        // Database
        "sql": "sql",

        // Misc
        "md": "markdown", "markdown": "markdown",
        "diff": "diff", "patch": "diff",
        "graphql": "graphql", "gql": "graphql",
        "cs": "csharp",
        "vb": "vbnet",
        "wasm": "wasm",
        "makefile": "makefile",
    ]

    // Ordered from most specific to most general. Types that conform to
    // broader types (e.g. pythonScript conforms to shellScript) must appear
    // first so conforms(to:) matches the specific type before the general one.
    private static let utiMap: [(UTType, String)] = [
        (.swiftSource, "swift"),
        (.cSource, "c"), (.cHeader, "c"),
        (.cPlusPlusSource, "cpp"), (.cPlusPlusHeader, "cpp"),
        (.objectiveCSource, "objectivec"), (.objectiveCPlusPlusSource, "objectivec"),
        (.javaScript, "javascript"),
        (.json, "json"),
        (.xml, "xml"),
        (.propertyList, "xml"),
        (.yaml, "yaml"),
        (.pythonScript, "python"),
        (.perlScript, "perl"),
        (.rubyScript, "ruby"),
        (.phpScript, "php"),
        (.shellScript, "bash"),
    ]
}
