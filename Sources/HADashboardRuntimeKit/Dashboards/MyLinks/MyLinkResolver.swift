import Foundation

/// Where a My link leads on a server: the frontend's `ha-panel-my`, without the frontend. Pure:
/// the same link and the same loaded integrations always come to the same answer.
public enum MyLinkResolver {
    /// Resolves a public link (`https://my.home-assistant.io/redirect/<key>/?…`). `nil` when the
    /// address is not one.
    public static func resolve(url: URL, loadedComponents: Set<String>) -> MyLinkResolution? {
        MyLink(url: url).map { resolve($0, loadedComponents: loadedComponents) }
    }

    /// Resolves the address the site sends the frontend to (`/_my_redirect/<key>?…`). `nil` when
    /// the address is not one.
    public static func resolve(address: String, loadedComponents: Set<String>) -> MyLinkResolution? {
        MyLink(address: address).map { resolve($0, loadedComponents: loadedComponents) }
    }

    /// What the frontend does with a link, in its order (`connectedCallback`): the redirect has to
    /// exist, the integration it needs has to be loaded (`hass.config.components`), and its
    /// parameters have to be there and be what they should.
    public static func resolve(_ link: MyLink, loadedComponents: Set<String>) -> MyLinkResolution {
        guard let redirect = MyLinkRedirect.redirect(forKey: link.key) else {
            return .failure(MyLinkFailure(kind: .notSupported))
        }
        if redirect.redirect == MyLinkRedirect.appConfiguration {
            return .appConfiguration
        }
        if let component = redirect.component, !isLoaded(component, in: loadedComponents) {
            let isSupervisor = component == MyLinkRedirect.supervisorComponent
            let setup = MyLinkRedirect.protocolIntegrations.contains(component)
                ? MyLinkProtocolSetup(
                    integration: component,
                    domain: link.query["domain"],
                    brand: link.query["brand"]
                )
                : nil
            return .failure(MyLinkFailure(
                kind: isSupervisor ? .noSupervisor : .noComponent,
                component: component,
                protocolSetup: setup
            ))
        }
        guard let address = address(of: redirect, query: link.query) else {
            return .failure(MyLinkFailure(kind: .urlError))
        }
        return .destination(MyLinkDestination(
            key: redirect.key,
            address: address,
            leavesFrontend: redirect.leavesFrontend
        ))
    }

    /// `isComponentLoaded`: the integration itself is in the server's list.
    private static func isLoaded(_ component: String, in loadedComponents: Set<String>) -> Bool {
        loadedComponents.contains(component)
    }

    /// `_createRedirectUrl`. `nil` when a parameter is missing or refused.
    private static func address(of redirect: MyLinkRedirect, query: [String: String]) -> String? {
        // The Marketplace took over HACS: links to its integration page still say hacs.
        if redirect.redirect == "/config/integrations/integration", query["domain"] == "hacs" {
            guard let parameters = parameters(of: redirect, query: query) else {
                return nil
            }
            let renamed = parameters.map { (name: $0.name, value: $0.name == "domain" ? "marketplace" : $0.value) }
            return redirect.redirect + "?" + MyLinkQuery.string(renamed)
        }
        // An app's page is addressed by its slug, under the old name of the parameter or the new.
        if redirect.redirect == "/config/app" {
            let slug = [query["app"], query["addon"]].compactMap { $0 }.first { !$0.isEmpty }
            if let slug {
                var rest = query
                rest["app"] = nil
                rest["addon"] = nil
                guard let optional = read(redirect.optionalParams, from: rest, areAllOptional: true) else {
                    return nil
                }
                return "/config/app/\(slug)/info" + suffix(optional)
            }
        }
        guard let parameters = parameters(of: redirect, query: query) else {
            return nil
        }
        return redirect.redirect + suffix(parameters)
    }

    /// `_createRedirectParams`: the redirect's parameters in its order, then its optional ones.
    private static func parameters(of redirect: MyLinkRedirect, query: [String: String])
        -> [(name: String, value: String)]? {
        guard let required = read(redirect.params, from: query, areAllOptional: false),
              let optional = read(redirect.optionalParams, from: query, areAllOptional: true) else {
            return nil
        }
        // A name in both lists is written once, where it first stood, with the later value.
        var result = required
        for parameter in optional {
            if let index = result.firstIndex(where: { $0.name == parameter.name }) {
                result[index] = parameter
            } else {
                result.append(parameter)
            }
        }
        return result
    }

    private static func read(_ parameters: [MyLinkParameter], from query: [String: String], areAllOptional: Bool)
        -> [(name: String, value: String)]? {
        var result: [(name: String, value: String)] = []
        for parameter in parameters {
            // An empty value is no value, as in the frontend's `!value`.
            let value = query[parameter.name].flatMap { $0.isEmpty ? nil : $0 }
            guard let value else {
                if areAllOptional || parameter.type.isOptional {
                    continue
                }
                return nil
            }
            guard parameter.type.accepts(value) else {
                return nil
            }
            result.append((parameter.name, value))
        }
        return result
    }

    private static func suffix(_ parameters: [(name: String, value: String)]) -> String {
        parameters.isEmpty ? "" : "?" + MyLinkQuery.string(parameters)
    }
}
