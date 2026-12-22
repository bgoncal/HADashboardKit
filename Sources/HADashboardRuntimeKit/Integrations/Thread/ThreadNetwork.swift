import Foundation

/// A Thread network as the panel lists it: the credentials the server keeps of it, the border
/// routers found on it, or both (`ThreadNetwork`).
public struct ThreadNetwork: Equatable, Identifiable, Sendable {
    public var name: String
    public var dataset: ThreadDataset?
    public var routers: [ThreadRouter]
    /// The network's extended PAN id, which tells it apart.
    public var extendedPanId: String

    public var id: String {
        extendedPanId
    }

    public init(name: String, extendedPanId: String, dataset: ThreadDataset? = nil, routers: [ThreadRouter] = []) {
        self.name = name
        self.extendedPanId = extendedPanId
        self.dataset = dataset
        self.routers = routers
    }

    /// Whether the network's credentials can be deleted from here: they are kept, the network is
    /// not the preferred one, and no border router is found on it.
    public var canDeleteDataset: Bool {
        dataset.map { !$0.isPreferred } == true && routers.isEmpty
    }

    /// The preferred network and the others, sorted by name (`_groupRoutersByNetwork`): routers
    /// are grouped by their network, then each dataset joins its network or makes one of its own;
    /// a dataset without an extended PAN id is left out.
    public static func group(
        routers: [ThreadRouter],
        datasets: [ThreadDataset],
        locale: Locale = Locale(identifier: "en")
    ) -> (preferred: ThreadNetwork?, others: [ThreadNetwork]) {
        var preferred: ThreadNetwork?
        var order: [String] = []
        var networks: [String: ThreadNetwork] = [:]
        for router in routers {
            let id = router.extendedPanId
            if networks[id] != nil {
                networks[id]?.routers.append(router)
            } else {
                order.append(id)
                networks[id] = ThreadNetwork(name: router.networkName ?? "", extendedPanId: id, routers: [router])
            }
        }
        for dataset in datasets {
            let id = dataset.extendedPanId
            guard !id.isEmpty else {
                continue
            }
            if dataset.isPreferred {
                preferred = ThreadNetwork(
                    name: dataset.networkName ?? "",
                    extendedPanId: id,
                    dataset: dataset,
                    routers: networks[id]?.routers ?? []
                )
                networks[id] = nil
                continue
            }
            if networks[id] != nil {
                networks[id]?.dataset = dataset
            } else {
                order.append(id)
                networks[id] = ThreadNetwork(name: dataset.networkName ?? "", extendedPanId: id, dataset: dataset)
            }
        }
        // A stable sort over the order they were found in, as the frontend's is.
        let others = order.compactMap { networks[$0] }.enumerated().sorted { first, second in
            let comparison = first.element.name.compare(
                second.element.name,
                options: [.caseInsensitive],
                range: nil,
                locale: locale
            )
            return comparison == .orderedSame ? first.offset < second.offset : comparison == .orderedAscending
        }.map(\.element)
        return (preferred, others)
    }
}
