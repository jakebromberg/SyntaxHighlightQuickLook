import Cocoa
import QuickLookUI
import UniformTypeIdentifiers

class PreviewProvider: NSViewController, QLPreviewingController {
    func providePreview(
        for request: QLFilePreviewRequest,
        completionHandler handler: @escaping (QLPreviewReply?, Error?) -> Void
    ) {
        let fileURL = request.fileURL
        let fileName = fileURL.lastPathComponent
        let fileExtension = fileURL.pathExtension
        let contentType = UTType(filenameExtension: fileExtension) ?? .plainText

        guard let sourceData = try? Data(contentsOf: fileURL),
              let source = String(data: sourceData, encoding: .utf8) else {
            handler(nil, PreviewError.unreadableFile)
            return
        }

        let language = UTIToLanguage.language(
            for: contentType,
            fileExtension: fileExtension
        )

        let html = HTMLRenderer.render(
            source: source,
            fileName: fileName,
            language: language
        )

        let bundle = Bundle(for: PreviewProvider.self)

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
            }

            if let cssURL = bundle.url(forResource: "atom-one-dark.min", withExtension: "css"),
               let cssData = try? Data(contentsOf: cssURL) {
                reply.attachments["theme.css"] = QLPreviewReplyAttachment(
                    data: cssData,
                    contentType: UTType(mimeType: "text/css") ?? .data
                )
            }

            guard let htmlData = html.data(using: .utf8) else {
                throw PreviewError.encodingFailed
            }
            return htmlData
        }

        handler(reply, nil)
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
