import CryptoKit
import Foundation
import Security

/// URLSessionDelegate that enforces certificate pinning for configured hosts.
/// Pins are SHA-256 hashes of the server public key (base64-encoded).
final class SSLPinningDelegate: NSObject, URLSessionDelegate {
    private let pinnedKeys: Set<String>
    private let pinnedHosts: Set<String>

    init(pinnedKeys: Set<String>, pinnedHosts: Set<String>) {
        self.pinnedKeys = pinnedKeys
        self.pinnedHosts = pinnedHosts
        super.init()
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let trust = challenge.protectionSpace.serverTrust else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        let host = challenge.protectionSpace.host
        guard pinnedHosts.contains(host), !pinnedKeys.isEmpty else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        guard SecTrustEvaluateWithError(trust, nil) else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }

        let serverKeyHashes = Self.publicKeyHashes(for: trust)
        if serverKeyHashes.contains(where: { pinnedKeys.contains($0) }) {
            completionHandler(.useCredential, URLCredential(trust: trust))
            return
        }

        completionHandler(.cancelAuthenticationChallenge, nil)
    }

    private static func publicKeyHashes(for trust: SecTrust) -> [String] {
        var hashes: [String] = []
        let certificateCount = SecTrustGetCertificateCount(trust)
        hashes.reserveCapacity(certificateCount)

        for index in 0..<certificateCount {
            guard let certificate = SecTrustGetCertificateAtIndex(trust, index),
                  let key = SecCertificateCopyKey(certificate),
                  let keyData = SecKeyCopyExternalRepresentation(key, nil) as Data? else {
                continue
            }

            let digest = SHA256.hash(data: keyData)
            hashes.append(Data(digest).base64EncodedString())
        }

        return hashes
    }
}
