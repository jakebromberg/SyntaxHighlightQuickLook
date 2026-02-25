import Cocoa
import os.log
import QuickLookUI
import UniformTypeIdentifiers

private let log = Logger(subsystem: "com.funlandresearch.SyntaxHighlightQuickLook.SyntaxHighlightPreview", category: "PreviewProvider")

class PreviewProvider: NSViewController, QLPreviewingController {

    override func viewDidLoad() {
        super.viewDidLoad()
        log.info("PreviewProvider viewDidLoad")
    }

    func providePreview(
        for request: QLFilePreviewRequest,
        completionHandler handler: @escaping (QLPreviewReply?, Error?) -> Void
    ) {
        let fileURL = request.fileURL
        let fileName = fileURL.lastPathComponent
        let fileExtension = fileURL.pathExtension
        log.info("providePreview called for \(fileName, privacy: .public) (ext: \(fileExtension, privacy: .public))")

        let contentType = UTType(filenameExtension: fileExtension) ?? .plainText
        log.info("Content type: \(contentType.identifier, privacy: .public)")

        guard let sourceData = try? Data(contentsOf: fileURL),
              let source = String(data: sourceData, encoding: .utf8) else {
            log.error("Failed to read file at \(fileURL.path, privacy: .public)")
            handler(nil, PreviewError.unreadableFile)
            return
        }

        log.info("Read \(sourceData.count) bytes from file")

        let language = UTIToLanguage.language(
            for: contentType,
            fileExtension: fileExtension
        )
        log.info("Detected language: \(language ?? "auto-detect", privacy: .public)")

        let html = HTMLRenderer.render(
            source: source,
            fileName: fileName,
            language: language
        )

        let bundle = Bundle(for: PreviewProvider.self)
        log.info("Bundle path: \(bundle.bundlePath, privacy: .public)")

        let reply = QLPreviewReply(
            dataOfContentType: .html,
            contentSize: CGSize(width: 800, height: 600)
        ) { reply in
            // Attach highlight.js and theme CSS via cid: URLs
            if let jsURL = bundle.url(forResource: "highlight.min", withExtension: "js"),
               let jsData = try? Data(contentsOf: jsURL) {
                reply.attachments["hljs.js"] = QLPreviewReplyAttachment(
                    data: jsData,
                    contentType: UTType(mimeType: "text/javascript") ?? .data
                )
                log.info("Attached highlight.min.js (\(jsData.count) bytes)")
            } else {
                log.error("Failed to load highlight.min.js from bundle")
            }

            let cssContentType = UTType(mimeType: "text/css") ?? .data

            if let darkCSSURL = bundle.url(forResource: "atom-one-dark.min", withExtension: "css"),
               let darkCSSData = try? Data(contentsOf: darkCSSURL) {
                reply.attachments["theme-dark.css"] = QLPreviewReplyAttachment(
                    data: darkCSSData,
                    contentType: cssContentType
                )
                log.info("Attached atom-one-dark.min.css (\(darkCSSData.count) bytes)")
            } else {
                log.error("Failed to load atom-one-dark.min.css from bundle")
            }

            if let lightCSSURL = bundle.url(forResource: "atom-one-light.min", withExtension: "css"),
               let lightCSSData = try? Data(contentsOf: lightCSSURL) {
                reply.attachments["theme-light.css"] = QLPreviewReplyAttachment(
                    data: lightCSSData,
                    contentType: cssContentType
                )
                log.info("Attached atom-one-light.min.css (\(lightCSSData.count) bytes)")
            } else {
                log.error("Failed to load atom-one-light.min.css from bundle")
            }

            guard let htmlData = html.data(using: .utf8) else {
                log.error("Failed to encode HTML as UTF-8")
                throw PreviewError.encodingFailed
            }
            log.info("Returning HTML data (\(htmlData.count) bytes)")
            return htmlData
        }

        log.info("Calling handler with reply")
        handler(reply, nil)
    }

    /// View-based fallback for older macOS versions that don't call providePreview.
    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        log.info("preparePreviewOfFile called for \(url.lastPathComponent, privacy: .public)")
        handler(nil)
    }
}

private enum PreviewError: LocalizedError {
    case unreadableFile
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .unreadableFile: "Could not read source file."
        case .encodingFailed: "Could not encode HTML preview."
        }
    }
}
