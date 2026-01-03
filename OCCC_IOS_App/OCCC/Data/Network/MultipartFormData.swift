import Foundation

struct MultipartPart {
    let name: String
    let filename: String?
    let mimeType: String?
    let data: Data
}

struct MultipartFormData {
    let boundary: String
    let body: Data

    var contentType: String {
        "multipart/form-data; boundary=\(boundary)"
    }

    init(parts: [MultipartPart], boundary: String = UUID().uuidString) {
        self.boundary = boundary
        var data = Data()

        for part in parts {
            data.appendString("--\(boundary)\r\n")
            var disposition = "Content-Disposition: form-data; name=\"\(part.name)\""
            if let filename = part.filename {
                disposition += "; filename=\"\(filename)\""
            }
            data.appendString("\(disposition)\r\n")
            if let mimeType = part.mimeType {
                data.appendString("Content-Type: \(mimeType)\r\n")
            }
            data.appendString("\r\n")
            data.append(part.data)
            data.appendString("\r\n")
        }

        data.appendString("--\(boundary)--\r\n")
        self.body = data
    }
}

private extension Data {
    mutating func appendString(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
