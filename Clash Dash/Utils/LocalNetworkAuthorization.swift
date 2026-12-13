import Foundation
import Network

// 通过 Bonjour 检查本地网络权限。浏览和发布均在主线程启动并回调。
// https://stackoverflow.com/a/67758105/705761
@MainActor
final class LocalNetworkAuthorization: NSObject, @preconcurrency NetServiceDelegate {
    private var browser: NWBrowser?
    private var netService: NetService?
    private var continuation: CheckedContinuation<Bool, Never>?

    static func requestAuthorization() async -> Bool {
        let request = LocalNetworkAuthorization()
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                request.continuation = continuation
                if Task.isCancelled {
                    request.finish(false)
                } else {
                    request.start()
                }
            }
        } onCancel: {
            Task { @MainActor in request.finish(false) }
        }
    }

    private func start() {
        let parameters = NWParameters()
        parameters.includePeerToPeer = true
        let browser = NWBrowser(for: .bonjour(type: "_bonjour._tcp", domain: nil), using: parameters)
        self.browser = browser
        browser.stateUpdateHandler = { [weak self] state in
            switch state {
            case .waiting, .failed, .cancelled:
                Task { @MainActor in self?.finish(false) }
            default:
                break
            }
        }

        let service = NetService(domain: "local.", type: "_lnp._tcp.", name: "LocalNetworkPrivacy", port: 1100)
        netService = service
        service.delegate = self
        browser.start(queue: .main)
        service.publish()
    }

    func netServiceDidPublish(_ sender: NetService) {
        finish(true)
    }

    func netService(_ sender: NetService, didNotPublish errorDict: [String: NSNumber]) {
        finish(false)
    }

    private func finish(_ granted: Bool) {
        // 浏览、发布和取消可能先后回调，清理前先取走唯一的续体。
        guard let continuation else { return }
        self.continuation = nil
        browser?.stateUpdateHandler = nil
        browser?.cancel()
        browser = nil
        netService?.delegate = nil
        netService?.stop()
        netService = nil
        continuation.resume(returning: granted)
    }
}
